// Identity check for pandit registration, with Stripe Identity: a
// government ID (driver's license, state ID, passport) and a selfie
// matched to it. $1.50 per completed check; the first 50 are free.
//
//   start  → { url }     Stripe's verification page (or { status } when done)
//   status → { id_status, address_status }   re-reads the latest result
//
// Body: { action }. Secrets: STRIPE_SECRET_KEY; optional PANDIT_APP_URL.
// Stripe Dashboard: activate Identity, and add the events
// identity.verification_session.verified / requires_input / processing to
// the webhook endpoint, so results arrive even if the app is closed.

import { admin, APP_URL, caller, cors, json, stripe } from "../_shared/pandit.ts";
import { applyIdentity } from "../_shared/identity.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  const pay = stripe();
  if (!pay) return json({ error: "payments_not_configured" }, 503);
  const user = await caller(req);
  if (!user || user.is_anonymous) return json({ error: "unauthorized" }, 401);

  let action: unknown;
  try {
    action = (await req.json())?.action;
  } catch (_) {
    return json({ error: "bad_request" }, 400);
  }

  const db = admin();
  const { data: pandit } = await db.from("pandits").select("*").eq("user_id", user.id).maybeSingle();
  if (!pandit) return json({ error: "not_a_pandit" }, 403);
  // Pandits in India upload an ID for an admin to check instead.
  if (pandit.country === "IN") return json({ error: "not_available_in_country" }, 409);

  try {
    if (action === "start") {
      if (pandit.id_status === "verified") return json({ status: "verified" });
      if (!pandit.legal_name) return json({ error: "legal_name_required" }, 409);
      // Reuse an unfinished session rather than paying for two.
      if (pandit.id_session_id && ["pending", "requires_input"].includes(pandit.id_status)) {
        const existing = await pay.identity.verificationSessions.retrieve(pandit.id_session_id);
        if (existing.status === "requires_input" && existing.url) {
          return json({ url: existing.url });
        }
      }
      const session = await pay.identity.verificationSessions.create({
        type: "document",
        options: {
          document: {
            allowed_types: ["driving_license", "id_card", "passport"],
            require_live_capture: true,
            require_matching_selfie: true,
          },
        },
        provided_details: pandit.email ? { email: pandit.email } : undefined,
        metadata: { pandit_id: pandit.id, user_id: user.id },
        return_url: `${APP_URL}#/partner/join?identity=done`,
      });
      await db.from("pandits")
        .update({ id_status: "pending", id_session_id: session.id, id_note: null })
        .eq("id", pandit.id);
      return json({ url: session.url });
    }
    if (action === "status") {
      if (!pandit.id_session_id) {
        return json({ id_status: pandit.id_status, address_status: pandit.address_status });
      }
      await applyIdentity(pay, db, pandit.id_session_id);
      const { data: fresh } = await db.from("pandits").select("id_status, address_status")
        .eq("id", pandit.id).single();
      return json(fresh);
    }
    return json({ error: "unknown_action" }, 400);
  } catch (error) {
    console.error("[IDENTITY]", action, error);
    return json({ error: "failed" }, 500);
  }
});
