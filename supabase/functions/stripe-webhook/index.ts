// Stripe webhook: marks a consultation booking 'paid' when its Checkout
// session completes. Pandit bookings (metadata.kind = "pandit"): when the
// card hold is placed, the request goes to the pandit. account.updated
// (Connect) records when a pandit can be paid. identity.verification_session.*
// records a pandit's ID check (Stripe Identity).
//
// Deploy without JWT checks (Stripe signs the request instead):
//   supabase functions deploy stripe-webhook --no-verify-jwt
// Secrets: STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET (whsec_…, from the
// webhook endpoint in the Stripe dashboard). Optional
// STRIPE_CONNECT_WEBHOOK_SECRET: the secret of a second endpoint that
// listens to connected accounts (event account.updated).

import { createClient } from "jsr:@supabase/supabase-js@2";
import Stripe from "npm:stripe@17.7.0";
import { Booking, loadBooking, tell } from "../_shared/pandit.ts";
import { applyIdentity } from "../_shared/identity.ts";

const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY") ?? "", {
  httpClient: Stripe.createFetchHttpClient(),
});
const crypto = Stripe.createSubtleCryptoProvider();
const WEBHOOK_SECRET = Deno.env.get("STRIPE_WEBHOOK_SECRET") ?? "";
const CONNECT_SECRET = Deno.env.get("STRIPE_CONNECT_WEBHOOK_SECRET") ?? "";

function admin() {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
}

// The card hold for a pandit booking is in place: send the request.
async function panditHoldPlaced(session: Stripe.Checkout.Session): Promise<Response | null> {
  const bookingId = session.metadata?.booking_id;
  const piId = typeof session.payment_intent === "string"
    ? session.payment_intent
    : session.payment_intent?.id;
  if (!bookingId || !piId) return null;
  const intent = await stripe.paymentIntents.retrieve(piId);
  if (intent.status !== "requires_capture") {
    console.error("[STRIPE] pandit hold not placed", bookingId, intent.status);
    return null;
  }
  const db = admin();
  const { data: cfg } = await db.from("pandit_settings").select("respond_hours").eq("id", true)
    .single();
  const { data: current } = await db.from("pandit_bookings").select("slot_start")
    .eq("id", bookingId).maybeSingle();
  if (!current) return null;
  // Answer within respond_hours, and at least 2 hours before the pooja.
  const respondBy = Math.min(
    Date.now() + Number(cfg?.respond_hours ?? 12) * 3600_000,
    Date.parse(current.slot_start) - 2 * 3600_000,
  );
  const { data, error } = await db.from("pandit_bookings").update({
    status: "requested",
    payment_intent_id: piId,
    stripe_session_id: session.id,
    respond_by: new Date(respondBy).toISOString(),
  }).eq("id", bookingId).in("status", ["pending_payment", "due"]).select("id");
  if (error) return new Response("update failed", { status: 500 });
  if (!data?.length) {
    // Cancelled or expired meanwhile: let the hold go.
    await stripe.paymentIntents.cancel(piId).catch(() => {});
    return null;
  }
  const loaded = await loadBooking(db, bookingId);
  if (loaded) await tell("requested", loaded.booking as Booking, loaded.pandit);
  return null;
}

Deno.serve(async (req) => {
  const signature = req.headers.get("Stripe-Signature");
  if (!signature || !WEBHOOK_SECRET) {
    return new Response("missing signature", { status: 400 });
  }

  const body = await req.text();
  let event: Stripe.Event | null = null;
  for (const secret of [WEBHOOK_SECRET, CONNECT_SECRET].filter(Boolean)) {
    try {
      event = await stripe.webhooks.constructEventAsync(
        body,
        signature,
        secret,
        undefined,
        crypto,
      );
      break;
    } catch (_) {
      // Try the next endpoint's secret.
    }
  }
  if (!event) {
    console.error("[STRIPE] bad signature");
    return new Response("bad signature", { status: 400 });
  }

  if (event.type.startsWith("identity.verification_session.")) {
    const session = event.data.object as Stripe.Identity.VerificationSession;
    try {
      await applyIdentity(stripe, admin(), session.id);
    } catch (error) {
      console.error("[STRIPE] identity", session.id, error);
      return new Response("identity update failed", { status: 500 });
    }
    return new Response(JSON.stringify({ received: true }), {
      headers: { "Content-Type": "application/json" },
    });
  }

  if (event.type === "account.updated") {
    const account = event.data.object as Stripe.Account;
    await admin().from("pandits")
      .update({ payouts_enabled: !!account.charges_enabled && !!account.payouts_enabled })
      .eq("stripe_account_id", account.id);
    return new Response(JSON.stringify({ received: true }), {
      headers: { "Content-Type": "application/json" },
    });
  }

  if (event.type === "checkout.session.completed") {
    const session = event.data.object as Stripe.Checkout.Session;
    if (session.metadata?.kind === "pandit") {
      const failed = await panditHoldPlaced(session);
      return failed ?? new Response(JSON.stringify({ received: true }), {
        headers: { "Content-Type": "application/json" },
      });
    }
  }

  if (
    event.type === "checkout.session.completed" ||
    event.type === "checkout.session.async_payment_succeeded"
  ) {
    const session = event.data.object as Stripe.Checkout.Session;
    const requestId = session.metadata?.request_id;
    if (requestId && session.payment_status === "paid") {
      const { data, error } = await admin()
        .from("consultation_requests")
        .update({
          status: "paid",
          paid_at: new Date().toISOString(),
          amount_paid: session.amount_total,
          stripe_session_id: session.id,
        })
        .eq("id", requestId)
        .in("status", ["confirmed", "requested"])
        .select("id");
      if (error) return new Response("update failed", { status: 500 });
      if (!data?.length) {
        // Paid, but the booking was already cancelled or paid (e.g. the
        // slot expired first). Refund or rebook this payment in Stripe.
        console.error(
          "[STRIPE] payment not applied: refund or rebook",
          session.id,
          requestId,
        );
      }
    }
  }

  return new Response(JSON.stringify({ received: true }), {
    headers: { "Content-Type": "application/json" },
  });
});
