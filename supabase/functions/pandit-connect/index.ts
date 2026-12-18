// Pandit payouts through Stripe Connect. Each pandit gets an Accounts v2
// account with the Recipient configuration (receives transfers from
// bookings, which are destination charges) and the Express dashboard.
// Stripe does the identity and bank checks, pays out to the pandit's bank
// and sends their 1099 tax forms.
//
//   onboard   → { url }  Stripe's sign-up page (creates the account first time)
//   status    → { payouts_enabled }  re-reads the account after sign-up
//   dashboard → { url }  the pandit's Stripe Express dashboard (payouts, tax forms)
//
// Body: { action }. Secrets: STRIPE_SECRET_KEY; optional PANDIT_APP_URL.

import {
  admin,
  APP_URL,
  caller,
  canReceivePayouts,
  cors,
  json,
  stripe,
  StripeV2Error,
  stripeV2,
} from "../_shared/pandit.ts";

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
  // Pandits in India are paid by families directly (UPI), not through Stripe.
  if (pandit.country === "IN") return json({ error: "not_available_in_country" }, 409);

  // An account made with the test key does not exist for the live key
  // (and the other way round). Forget it so the pandit onboards again.
  function missing(e: unknown) {
    const err = e as { code?: string; statusCode?: number };
    return err?.code === "resource_missing" || err?.statusCode === 404;
  }
  async function forgetAccount() {
    await db.from("pandits")
      .update({ stripe_account_id: null, payouts_enabled: false })
      .eq("id", pandit.id);
  }

  async function refresh(accountId: string) {
    // v1 reads work for v2 accounts too.
    let account;
    try {
      account = await pay!.accounts.retrieve(accountId);
    } catch (e) {
      if (!missing(e)) throw e;
      await forgetAccount();
      return false;
    }
    const ready = canReceivePayouts(account);
    await db.from("pandits").update({ payouts_enabled: ready }).eq("id", pandit.id);
    return ready;
  }

  try {
    if (action === "onboard") {
      let accountId: string | null = pandit.stripe_account_id;
      if (accountId) {
        try {
          await pay!.accounts.retrieve(accountId);
        } catch (e) {
          if (!missing(e)) throw e;
          await forgetAccount();
          accountId = null;
        }
      }
      if (!accountId) {
        const account = await stripeV2<{ id: string }>("/v2/core/accounts", {
          contact_email: pandit.email ?? user.email ?? undefined,
          display_name: pandit.display_name ?? undefined,
          dashboard: "express",
          identity: { country: "us", entity_type: "individual" },
          configuration: {
            recipient: {
              capabilities: { stripe_balance: { stripe_transfers: { requested: true } } },
            },
          },
          // Express dashboard needs the platform to collect fees and carry
          // losses; with destination charges the platform does both anyway.
          defaults: {
            currency: "usd",
            responsibilities: { fees_collector: "application", losses_collector: "application" },
          },
          metadata: { pandit_id: pandit.id },
        });
        accountId = account.id;
        await db.from("pandits").update({ stripe_account_id: accountId }).eq("id", pandit.id);
      }
      const link = await stripeV2<{ url: string }>("/v2/core/account_links", {
        account: accountId,
        use_case: {
          type: "account_onboarding",
          // Stripe picks the account's configurations (recipient) itself.
          account_onboarding: {
            refresh_url: `${APP_URL}#/partner?payouts=retry`,
            return_url: `${APP_URL}#/partner?payouts=done`,
          },
        },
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
    // Stripe's code (e.g. connect_profile_not_submitted) helps find setup
    // problems in the Stripe dashboard.
    const code = error instanceof StripeV2Error
      ? error.code
      : (error as { code?: string; raw?: { code?: string } })?.code ?? undefined;
    return json({ error: "failed", stripe_code: code }, 500);
  }
});
