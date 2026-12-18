// Every change to a pandit booking after payment, Uber-style:
//
//   pandit:  accept | decline | cancel | on_the_way | start | complete
//   family:  cancel | report
//   admin:   refund | resolve
//
// Body: { booking_id, action, note?, amount_cents?, video_link?, price_cents? }
//   →  { status }
// Secrets: STRIPE_SECRET_KEY; optional ADMIN_EMAIL (problem reports).
//
// Refund rules (same as consultations): the family gets everything back if
// they cancel at least free_cancel_hours before (default 24), or if the
// pandit declines, doesn't answer or cancels. Later family cancellations
// are not refunded.
//
// Pandits in India are paid by the family directly (pay_direct): no card is
// held, so nothing is captured or refunded here. On accept the pandit
// confirms the final price (price_cents, in paise), which sets the
// platform's commission.

import Stripe from "npm:stripe@17.7.0";
import {
  admin,
  Booking,
  caller,
  commissionFor,
  cors,
  isMeetingLink,
  json,
  loadBooking,
  priceRange,
  refundBooking,
  stripe,
  tell,
} from "../_shared/pandit.ts";

const HOUR = 3600_000;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  const pay = stripe();
  const user = await caller(req);
  if (!user) return json({ error: "unauthorized" }, 401);

  let body: {
    booking_id?: unknown;
    action?: unknown;
    note?: unknown;
    amount_cents?: unknown;
    video_link?: unknown;
    price_cents?: unknown;
  };
  try {
    body = await req.json();
  } catch (_) {
    return json({ error: "bad_request" }, 400);
  }
  const { booking_id, action } = body;
  if (typeof booking_id !== "string" || typeof action !== "string") {
    return json({ error: "bad_request" }, 400);
  }
  const note = typeof body.note === "string" ? body.note.trim().slice(0, 500) : null;

  const db = admin();
  const loaded = await loadBooking(db, booking_id);
  if (!loaded) return json({ error: "not_found" }, 403);
  const { booking: b, pandit: p } = loaded;
  // Card bookings need Stripe; pay-direct ones never touch it.
  if (!b.pay_direct && !pay) return json({ error: "payments_not_configured" }, 503);
  const { data: adminRow } = await db.from("app_admins").select("user_id")
    .eq("user_id", user.id).maybeSingle();
  const isAdmin = !!adminRow;
  const isPandit = p.user_id === user.id;
  const isFamily = b.user_id === user.id;
  const { data: cfg } = await db.from("pandit_settings").select("*").eq("id", true).single();
  const now = Date.now();
  const start = Date.parse(b.slot_start);

  // Moves the booking only if it is still in one of [from] (no double
  // taps or races with the cron job).
  async function move(from: string[], fields: Record<string, unknown>) {
    const { data, error } = await db.from("pandit_bookings").update(fields)
      .eq("id", b.id).in("status", from).select("*");
    if (error) throw error;
    return (data?.[0] as Booking | undefined) ?? null;
  }

  async function releaseHold() {
    if (b.pay_direct || !b.payment_intent_id) return;
    try {
      await pay!.paymentIntents.cancel(b.payment_intent_id);
    } catch (error) {
      // Already cancelled or expired: nothing is held any more.
      console.error("[PANDIT] cancel hold", b.id, (error as Error).message);
    }
  }

  async function refund(amount: number) {
    if (b.pay_direct || !pay) return 0;
    return await refundBooking(db, pay, b, amount);
  }
  /** What is left to refund of a card booking. */
  const refundable = () => Math.max(0, (b.price_cents ?? 0) - b.refunded_cents);

  const denied = () => json({ error: "not_allowed" }, 403);
  const stale = () => json({ error: "wrong_status", status: b.status }, 409);

  try {
    switch (action) {
      // ---------------- pandit ----------------
      case "accept": {
        if (!isPandit) return denied();
        if (b.status !== "requested") return stale();
        // Online poojas need the meeting link the family will join.
        let videoLink: string | null = null;
        if (b.mode === "online") {
          const given = typeof body.video_link === "string" ? body.video_link.trim() : "";
          videoLink = given || p.video_link || null;
          if (!videoLink || !isMeetingLink(videoLink)) {
            return json({ error: "video_link_required" }, 400);
          }
        }
        if (b.pay_direct) {
          // The pandit confirms their price (required when it was on request).
          const [lo, hi] = priceRange(b.currency);
          const given = typeof body.price_cents === "number" ? Math.round(body.price_cents) : null;
          const price = given ?? b.price_cents;
          if (price == null) return json({ error: "price_required" }, 400);
          if (price < lo || price > hi) return json({ error: "price_out_of_range" }, 400);
          const moved = await move(["requested"], {
            status: "accepted",
            price_cents: price,
            fee_cents: commissionFor(price, Number(cfg?.commission_pct ?? 15)),
            price_confirmed_at: new Date().toISOString(),
            pandit_note: note,
            ...(videoLink ? { video_link: videoLink } : {}),
          });
          if (!moved) return stale();
          await tell("accepted", moved, p);
          return json({ status: moved.status });
        }
        try {
          await pay!.paymentIntents.capture(b.payment_intent_id!);
        } catch (error) {
          const moved = await move(["requested"], { status: "expired", cancelled_by: "system" });
          if (moved) await tell("expired", moved, p);
          console.error("[PANDIT] capture failed", b.id, (error as Stripe.errors.StripeError).message);
          return json({ error: "payment_expired" }, 409);
        }
        const moved = await move(["requested"], {
          status: "accepted",
          captured_at: new Date().toISOString(),
          pandit_note: note,
          ...(videoLink ? { video_link: videoLink } : {}),
        });
        if (!moved) return stale();
        await tell("accepted", moved, p);
        return json({ status: moved.status });
      }
      case "decline": {
        if (!isPandit) return denied();
        const moved = await move(["requested"], { status: "declined", pandit_note: note });
        if (!moved) return stale();
        await releaseHold();
        await tell("declined", moved, p);
        return json({ status: moved.status });
      }
      case "on_the_way": {
        if (!isPandit) return denied();
        if (b.mode === "online") return stale();
        if (now < start - 6 * HOUR) return json({ error: "too_early" }, 409);
        const moved = await move(["accepted"], { status: "on_the_way" });
        if (!moved) return stale();
        await tell("on_the_way", moved, p);
        return json({ status: moved.status });
      }
      case "start": {
        if (!isPandit) return denied();
        if (now < start - 1 * HOUR) return json({ error: "too_early" }, 409);
        const moved = await move(["accepted", "on_the_way"], { status: "in_progress" });
        if (!moved) return stale();
        return json({ status: moved.status });
      }
      case "complete": {
        if (!isPandit) return denied();
        if (now < start) return json({ error: "too_early" }, 409);
        const moved = await move(["accepted", "on_the_way", "in_progress"], { status: "completed" });
        if (!moved) return stale();
        await tell("completed", moved, p);
        return json({ status: moved.status });
      }

      // ---------------- either side ----------------
      case "cancel": {
        if (isPandit && !isFamily) {
          const moved = await move(["accepted", "on_the_way"], {
            status: "cancelled", cancelled_by: "pandit", cancel_reason: note,
          });
          if (!moved) return stale();
          const back = await refund(refundable());
          if (back) {
            await db.from("pandit_bookings").update({ refunded_cents: b.refunded_cents + back })
              .eq("id", b.id);
          }
          await tell("cancelled_by_pandit", moved, p);
          return json({ status: moved.status });
        }
        if (!isFamily) return denied();
        if (["pending_payment", "due", "requested"].includes(b.status)) {
          const moved = await move(["pending_payment", "due", "requested"], {
            status: "cancelled", cancelled_by: "family", cancel_reason: note,
          });
          if (!moved) return stale();
          await releaseHold();
          if (b.status === "requested") await tell("cancelled_by_family", moved, p);
          return json({ status: moved.status });
        }
        if (b.status !== "accepted") return stale();
        const freeUntil = start - Number(cfg?.free_cancel_hours ?? 24) * HOUR;
        const moved = await move(["accepted"], {
          status: "cancelled", cancelled_by: "family", cancel_reason: note,
        });
        if (!moved) return stale();
        const back = now <= freeUntil ? await refund(refundable()) : 0;
        if (back) {
          await db.from("pandit_bookings").update({ refunded_cents: b.refunded_cents + back })
            .eq("id", b.id);
        }
        await tell("cancelled_by_family", moved, p, { refund: back });
        return json({ status: moved.status, refunded_cents: back });
      }
      case "report": {
        if (!isFamily) return denied();
        if (!note || note.length < 5) return json({ error: "note_required" }, 400);
        if (["pending_payment", "due"].includes(b.status)) return stale();
        const { data } = await db.from("pandit_bookings")
          .update({ issue: note, issue_status: "open" }).eq("id", b.id).select("*");
        await tell("issue", (data?.[0] ?? b) as Booking, p);
        return json({ status: b.status });
      }

      // ---------------- admin ----------------
      case "refund": {
        if (!isAdmin) return denied();
        if (b.pay_direct || !b.captured_at) return json({ error: "nothing_charged" }, 409);
        const left = refundable();
        const asked = typeof body.amount_cents === "number" ? Math.floor(body.amount_cents) : left;
        const amount = Math.max(0, Math.min(asked, left));
        const back = await refund(amount);
        await db.from("pandit_bookings").update({
          refunded_cents: b.refunded_cents + back,
          issue_status: b.issue ? "resolved" : null,
        }).eq("id", b.id);
        return json({ status: b.status, refunded_cents: back });
      }
      case "resolve": {
        if (!isAdmin) return denied();
        await db.from("pandit_bookings").update({ issue_status: "resolved" }).eq("id", b.id);
        return json({ status: b.status });
      }
    }
    return json({ error: "unknown_action" }, 400);
  } catch (error) {
    console.error("[PANDIT] action failed", action, b.id, error);
    return json({ error: "failed" }, 500);
  }
});
