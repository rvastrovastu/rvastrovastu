// Emails the app owner when a pandit signs up, submits their application,
// or is approved.
//
// Called by a Supabase Database Webhook on INSERT and UPDATE of
// public.pandits (Dashboard → Database → Webhooks), which sends the shared
// secret in the x-notify-secret header.
//
// Deploy without JWT checks; the webhook proves itself with the secret:
//   supabase functions deploy notify-pandit-admin --no-verify-jwt
// Secrets (supabase secrets set …):
//   NOTIFY_SECRET       same random string the webhook sends (already set
//                       for notify-consultation-paid)
//   RESEND_API_KEY      email sending (shared with booking emails)
//   NOTIFY_FROM_EMAIL   optional sender, e.g. "RV Astro Vastu <bookings@rvastrovastu.com>"
//   ADMIN_EMAIL         optional; default rvastrovastu@gmail.com

import { notify } from "../_shared/notify.ts";
import { events, type Payload } from "./events.ts";

const SECRET = Deno.env.get("NOTIFY_SECRET") ?? "";
const ADMIN_EMAIL = (Deno.env.get("ADMIN_EMAIL") ?? "").trim() || "rvastrovastu@gmail.com";
const APP_URL = Deno.env.get("PANDIT_APP_URL") ?? "https://www.rvastrovastu.com/app/";

type Row = Record<string, unknown> | null | undefined;

function text(value: unknown): string {
  return String(value ?? "").replace(/[\r\n\t]+/g, " ").trim();
}

function details(r: Row): string {
  const row = r ?? {};
  const where = [text(row.city), text(row.state), text(row.pin ?? row.zip)]
    .filter(Boolean).join(", ");
  const country = text(row.country) === "IN" ? "India" : "United States";
  return [
    `Name: ${text(row.legal_name) || text(row.display_name)}`,
    `Shown as: ${text(row.display_name)}`,
    `Country: ${country}`,
    where ? `Area: ${where}` : "",
    row.email ? `Email: ${text(row.email)}` : "",
    row.phone ? `Phone: ${text(row.phone)}` : "",
  ].filter(Boolean).join(" · ");
}

const SUBJECTS = {
  signed_up: (n: string) => `New pandit sign-up: ${n}`,
  submitted: (n: string) => `Pandit application ready to review: ${n}`,
  approved: (n: string) => `Pandit approved: ${n}`,
};
const LEADS = {
  signed_up: "A new pandit has created a partner account. They still need to finish and submit their application.",
  submitted: "A pandit has submitted their application. Review their ID, address and references, then approve them.",
  approved: "A pandit has been approved and can now be listed for families.",
};

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("method_not_allowed", { status: 405 });
  if (!SECRET || req.headers.get("x-notify-secret") !== SECRET) {
    return new Response("unauthorized", { status: 401 });
  }
  let payload: Payload;
  try {
    payload = await req.json();
  } catch (_) {
    return new Response("bad_request", { status: 400 });
  }
  if (payload.table && payload.table !== "pandits") return Response.json({ sent: [] });

  const name = text(payload.record?.display_name) || "a pandit";
  const sent: string[] = [];
  for (const event of events(payload)) {
    const channels = await notify(
      { name: "Admin", email: ADMIN_EMAIL, channels: ["email"] },
      {
        subject: SUBJECTS[event](name),
        text: `${LEADS[event]} ${details(payload.record)}`,
        link: `${APP_URL}#/admin/pandits`,
      },
    );
    if (channels.length) sent.push(event);
  }
  return Response.json({ sent });
});
