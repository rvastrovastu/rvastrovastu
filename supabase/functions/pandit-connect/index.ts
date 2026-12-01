// Pandit payouts through Stripe Connect (Express accounts). Stripe does
// the identity and bank checks, pays out to the pandit's bank and sends
// their 1099 tax forms.
//
//   onboard   → { url }  Stripe's sign-up page (creates the account first time)
//   status    → { payouts_enabled }  re-reads the account after sign-up
//   dashboard → { url }  the pandit's Stripe Express dashboard (payouts, tax forms)
//
// Body: { action }. Secrets: STRIPE_SECRET_KEY; optional PANDIT_APP_URL.

import { admin, APP_URL, caller, cors, json, stripe } from "../_shared/pandit.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  const pay = stripe();
  if (!pay) return json({ error: "payments_not_configured" }, 503);
  const user = await caller(req);
  if (!user) return json({ error: "unauthorized" }, 401);

  let action: unknown;
  try {
    action = (await req.json())?.action;
  } catch (_) {
    return json({ error: "bad_request" }, 400);
  }

  const db = admin();
  const { data: pandit } = await db.from("pandits").select("*").eq("user_id", user.id).maybeSingle();
  if (!pandit) return json({ error: "not_a_pandit" }, 403);

  async function refresh(accountId: string) {
    const account = await pay!.accounts.retrieve(accountId);
    const ready = !!account.charges_enabled && !!account.payouts_enabled;
    await db.from("pandits").update({ payouts_enabled: ready }).eq("id", pandit.id);
    return ready;
  }

  try {
    if (action === "onboard") {
      let accountId: string = pandit.stripe_account_id;
      if (!accountId) {
        const account = await pay.accounts.create({
          type: "express",
          country: "US",
          email: pandit.email ?? user.email ?? undefined,
          business_type: "individual",
          capabilities: { card_payments: { requested: true }, transfers: { requested: true } },
          business_profile: {
            mcc: "8661", // religious organizations
            product_description: "Hindu pooja and ceremony services booked through RV Astro Vastu",
          },
          metadata: { pandit_id: pandit.id },
        });
        accountId = account.id;
        await db.from("pandits").update({ stripe_account_id: accountId }).eq("id", pandit.id);
      }
      const link = await pay.accountLinks.create({
        account: accountId,
        type: "account_onboarding",
        refresh_url: `${APP_URL}#/partner?payouts=retry`,
        return_url: `${APP_URL}#/partner?payouts=done`,
      });
      return json({ url: link.url });
    }
    if (action === "status") {
      if (!pandit.stripe_account_id) return json({ payouts_enabled: false });
      return json({ payouts_enabled: await refresh(pandit.stripe_account_id) });
    }
    if (action === "dashboard") {
      if (!pandit.stripe_account_id) return json({ error: "not_onboarded" }, 409);
      const link = await pay.accounts.createLoginLink(pandit.stripe_account_id);
      return json({ url: link.url });
    }
    return json({ error: "unknown_action" }, 400);
  } catch (error) {
    console.error("[CONNECT]", action, error);
    return json({ error: "failed" }, 500);
  }
});
