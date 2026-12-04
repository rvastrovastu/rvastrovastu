// Opens the Stripe page for a pandit booking. The card is only HELD
// (capture_method: manual); it is charged when the pandit accepts, and the
// hold is released if they decline or don't answer. The pandit's share
// (price minus the commission, fee_cents) is transferred to their Stripe
// account 24 hours after the pooja unless a problem is reported.
//
// Body: { booking_id }  →  { url }
// Secrets: STRIPE_SECRET_KEY; optional PANDIT_APP_URL.

import { admin, APP_URL, caller, cors, json, POOJAS, stripe, when } from "../_shared/pandit.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  const pay = stripe();
  if (!pay) return json({ error: "payments_not_configured" }, 503);

  const user = await caller(req);
  if (!user) return json({ error: "unauthorized" }, 401);

  let bookingId: unknown;
  try {
    bookingId = (await req.json())?.booking_id;
  } catch (_) {
    return json({ error: "bad_request" }, 400);
  }
  if (typeof bookingId !== "string") return json({ error: "bad_request" }, 400);

  const db = admin();
  const { data: booking } = await db.from("pandit_bookings").select("*")
    .eq("id", bookingId).eq("user_id", user.id).maybeSingle();
  // Not 404: the app reads 404 as "function not deployed".
  if (!booking) return json({ error: "not_found" }, 403);
  if (booking.status !== "pending_payment" && booking.status !== "due") {
    return json({ error: "not_payable", status: booking.status }, 409);
  }
  const { data: pandit } = await db.from("pandits").select("*")
    .eq("id", booking.pandit_id).single();
  if (!pandit || pandit.status !== "approved" || !pandit.payouts_enabled || !pandit.stripe_account_id) {
    return json({ error: "pandit_unavailable" }, 409);
  }

  const what = POOJAS[booking.pooja] ?? booking.pooja;
  const session = await pay.checkout.sessions.create({
    mode: "payment",
    line_items: [{
      quantity: 1,
      price_data: {
        currency: "usd",
        unit_amount: booking.price_cents,
        product_data: {
          name: `${what} with ${pandit.display_name}`,
          description: when(booking.slot_start, pandit.time_zone),
        },
      },
    }],
    customer_email: booking.email ?? undefined,
    client_reference_id: booking.id,
    metadata: { kind: "pandit", booking_id: booking.id, user_id: user.id },
    payment_intent_data: {
      capture_method: "manual",
      // The pandit's share is transferred after the pooja (pandit-cron),
      // not at capture, so a no-show never leaves with the money.
      transfer_group: `pandit_booking_${booking.id}`,
      metadata: { kind: "pandit", booking_id: booking.id },
      description: `${what} · ${booking.id}`,
    },
    expires_at: Math.floor(Date.now() / 1000) + 31 * 60,
    custom_text: {
      submit: {
        message:
          "Your card is only held now. You're charged when the pandit accepts; " +
          "if they decline or don't answer within 12 hours, the hold is released. " +
          "Full refund if you cancel 24 hours or more before the pooja, or if the " +
          "pandit cancels. Terms: https://www.rvastrovastu.com/legal/terms.html#pandit-bookings",
      },
    },
    success_url: `${APP_URL}?paid=1#/pandit/bookings?id=${booking.id}`,
    cancel_url: `${APP_URL}?paid=0#/pandit/bookings?id=${booking.id}`,
  });

  await db.from("pandit_bookings").update({ stripe_session_id: session.id }).eq("id", booking.id);
  return json({ url: session.url });
});
