// Shared pieces of the pandit-* functions: clients, the booking and its
// pandit, and the messages sent at each step.

import { createClient, SupabaseClient } from "jsr:@supabase/supabase-js@2";
import Stripe from "npm:stripe@17.7.0";
import { notify } from "./notify.ts";

export const APP_URL = Deno.env.get("PANDIT_APP_URL") ?? "https://www.rvastrovastu.com/app/";

export const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

export function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

export function stripe(): Stripe | null {
  const key = Deno.env.get("STRIPE_SECRET_KEY");
  return key ? new Stripe(key, { httpClient: Stripe.createFetchHttpClient() }) : null;
}

export function admin(): SupabaseClient {
  return createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
}

/** The signed-in caller, or null. */
export async function caller(req: Request) {
  const client = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data } = await client.auth.getUser();
  return data?.user ?? null;
}

export const POOJAS: Record<string, string> = {
  satyanarayan: "Satyanarayan Puja",
  grihaPravesh: "Griha Pravesh",
  ganesh: "Ganesh Puja",
  lakshmi: "Lakshmi Puja",
  rudrabhishek: "Rudrabhishek",
  navgraha: "Navgraha Shanti",
  havan: "Havan",
  vastuShanti: "Vastu Shanti",
  sundarkand: "Sundarkand Path",
  mahamrityunjaya: "Mahamrityunjaya Jaap",
  namkaran: "Namkaran",
  mundan: "Mundan",
  annaprashan: "Annaprashan",
  upanayana: "Upanayana",
  vivah: "Vivah (wedding)",
  shraddh: "Shraddh",
  kaalSarp: "Kaal Sarp Dosh Puja",
  consultation: "Consultation",
};

export interface Booking {
  id: string;
  user_id: string;
  pandit_id: string;
  pooja: string;
  slot_start: string;
  slot_end: string;
  name: string;
  phone: string;
  email: string | null;
  address: string | null;
  zip: string | null;
  notes: string | null;
  mode?: "home" | "online";
  video_link?: string | null;
  ship_prasad?: boolean;
  sankalp?: { name: string; gotra?: string; relation?: string }[];
  contact_pref: string[];
  repeat: string;
  price_cents: number;
  fee_cents: number;
  status: string;
  respond_by: string | null;
  payment_intent_id: string | null;
  captured_at: string | null;
  refunded_cents: number;
  issue: string | null;
  issue_status: string | null;
}

export interface Pandit {
  id: string;
  user_id: string;
  display_name: string;
  phone: string;
  email: string | null;
  contact_pref: string[];
  time_zone: string;
  stripe_account_id: string | null;
  payouts_enabled: boolean;
  status: string;
  offers_online?: boolean;
  video_link?: string | null;
}

/** Stripe API version for the v2 endpoints (Accounts v2, account links). */
export const STRIPE_V2_VERSION = "2026-11-18.endive";

/** Stripe's reason for a failed v2 request. */
export class StripeV2Error extends Error {
  constructor(readonly status: number, readonly code: string, message: string) {
    super(message);
  }
}

/**
 * Calls a Stripe v2 endpoint (JSON in and out). New Connect platforms must
 * create connected accounts with Accounts v2; the v1 SDK has no helpers
 * for it, so this is a plain request.
 */
export async function stripeV2<T = Record<string, unknown>>(
  path: string,
  body?: Record<string, unknown>,
  method: "GET" | "POST" = body ? "POST" : "GET",
): Promise<T> {
  const key = Deno.env.get("STRIPE_SECRET_KEY") ?? "";
  const res = await fetch(`https://api.stripe.com${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${key}`,
      "Stripe-Version": STRIPE_V2_VERSION,
      ...(body ? { "Content-Type": "application/json" } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = (data as { error?: { code?: string; message?: string } }).error ?? {};
    throw new StripeV2Error(res.status, err.code ?? "unknown", err.message ?? `HTTP ${res.status}`);
  }
  return data as T;
}

/**
 * Whether a pandit's Stripe account can be paid: it receives transfers
 * from bookings (destination charges) and pays out to their bank. Works
 * for v2 recipient accounts and older v1 Express accounts alike.
 */
export function canReceivePayouts(account: {
  capabilities?: { transfers?: string } | null;
  payouts_enabled?: boolean | null;
}): boolean {
  return account.capabilities?.transfers === "active" && account.payouts_enabled !== false;
}

/** An https meeting link (Zoom, Google Meet…), as the database accepts. */
export function isMeetingLink(value: string): boolean {
  return /^https:\/\/\S+$/.test(value) && value.length <= 300;
}

const online = (b: Booking) => b.mode === "online";

/** Where the pooja happens, for messages. */
function where(b: Booking): string {
  if (online(b)) return "online (video)";
  return b.zip ? `near ZIP ${b.zip}` : "at the family's home";
}

/** The sankalp names, e.g. "Ritesh (Kashyap gotra), Priya". */
function sankalpLine(b: Booking): string {
  const names = (b.sankalp ?? []).map((s) => s.gotra ? `${s.name} (${s.gotra} gotra)` : s.name);
  return names.length ? ` Sankalp: ${names.join(", ")}.` : "";
}

export async function loadBooking(db: SupabaseClient, id: string) {
  const { data: booking } = await db.from("pandit_bookings").select("*").eq("id", id).maybeSingle();
  if (!booking) return null;
  const { data: pandit } = await db.from("pandits").select("*").eq("id", booking.pandit_id)
    .single();
  return { booking: booking as Booking, pandit: pandit as Pandit };
}

export function when(iso: string, timeZone: string): string {
  return new Date(iso).toLocaleString("en-US", {
    timeZone,
    weekday: "short",
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
    timeZoneName: "short",
  });
}

export const money = (cents: number) => `$${(cents / 100).toFixed(2)}`;

const pooja = (b: Booking) => POOJAS[b.pooja] ?? b.pooja;

const findLink = (b: Booking) =>
  `${APP_URL}#/pandit/find?pooja=${b.pooja}&mode=${b.mode ?? "home"}` +
  (b.zip ? `&zip=${b.zip}` : "");
const familyLink = (b: Booking) => `${APP_URL}#/pandit/bookings?id=${b.id}`;
const panditLink = (b: Booking) => `${APP_URL}#/partner?booking=${b.id}`;

function toFamily(b: Booking) {
  return { name: b.name, email: b.email, phone: b.phone, channels: b.contact_pref };
}
function toPandit(p: Pandit) {
  return { name: p.display_name, email: p.email, phone: p.phone, channels: p.contact_pref };
}

/** Messages for each step. Families see times in the pandit's zone (the pooja is local). */
export async function tell(
  event:
    | "requested" | "accepted" | "declined" | "expired" | "cancelled_by_family"
    | "cancelled_by_pandit" | "on_the_way" | "completed" | "reminder"
    | "due" | "issue",
  b: Booking,
  p: Pandit,
  extra: { refund?: number; hours?: number } = {},
) {
  const at = when(b.slot_start, p.time_zone);
  const what = pooja(b);
  switch (event) {
    case "requested":
      await notify(toPandit(p), {
        subject: `New booking request: ${what}, ${at}`,
        text: `New request from ${b.name}: ${what} on ${at} ${where(b)}, ` +
          `${money(b.price_cents)} (you receive ${money(b.price_cents - b.fee_cents)}). ` +
          `Please accept or decline by ${when(b.respond_by ?? b.slot_start, p.time_zone)}.` +
          (online(b) && !p.video_link ? " Add your meeting link when you accept." : "") +
          (b.ship_prasad ? " The family asked for prasad by post." : "") +
          sankalpLine(b),
        link: panditLink(b),
      });
      await notify(toFamily(b), {
        subject: `Request sent to ${p.display_name}`,
        text: `Your ${what} request for ${at} was sent to ${p.display_name}. ` +
          `Your card is only held; you are charged when the pandit accepts.`,
        link: familyLink(b),
      });
      break;
    case "accepted":
      await notify(toFamily(b), {
        subject: `Confirmed: ${what} with ${p.display_name}`,
        text: `${p.display_name} accepted your ${what} on ${at}. ` +
          `${money(b.price_cents)} was charged. Pandit's phone: ${p.phone}.` +
          (online(b) && b.video_link ? ` Join the pooja online: ${b.video_link}` : ""),
        link: familyLink(b),
      });
      break;
    case "declined":
    case "expired":
      await notify(toFamily(b), {
        subject: `${p.display_name} can't make it`,
        text: `${p.display_name} ${event === "declined" ? "is not available" : "did not answer in time"} ` +
          `for your ${what} on ${at}. The hold on your card was released. Please choose another pandit.`,
        link: findLink(b),
      });
      break;
    case "cancelled_by_family":
      await notify(toPandit(p), {
        subject: `Cancelled: ${what}, ${at}`,
        text: `${b.name} cancelled the ${what} on ${at}. The time is free again.`,
        link: panditLink(b),
      });
      await notify(toFamily(b), {
        subject: `Booking cancelled`,
        text: `Your ${what} on ${at} is cancelled. ` +
          (extra.refund ? `${money(extra.refund)} will be refunded in 5–10 days.` :
            b.captured_at ? "As it was within the free-cancellation window, no refund is due." :
            "The hold on your card was released."),
        link: familyLink(b),
      });
      break;
    case "cancelled_by_pandit":
      await notify(toFamily(b), {
        subject: `${p.display_name} cancelled your booking`,
        text: `${p.display_name} had to cancel your ${what} on ${at}. ` +
          `You get a full refund. Please choose another pandit.`,
        link: findLink(b),
      });
      break;
    case "on_the_way":
      await notify(toFamily(b), {
        subject: `${p.display_name} is on the way`,
        text: `${p.display_name} is on the way for your ${what}. Phone: ${p.phone}.`,
        link: familyLink(b),
      });
      break;
    case "completed":
      await notify(toFamily(b), {
        subject: `How was your ${what}?`,
        text: `Your ${what} with ${p.display_name} is complete. Please rate your pandit.`,
        link: familyLink(b),
      });
      break;
    case "reminder":
      await notify(toFamily(b), {
        subject: `Reminder: ${what} ${extra.hours === 2 ? "in 2 hours" : "tomorrow"}`,
        text: `Reminder: ${what} with ${p.display_name} on ${at}. Keep the samagri ready; ` +
          `the checklist is in the app.` +
          (online(b) && b.video_link ? ` Join online: ${b.video_link}` : ""),
        link: familyLink(b),
      });
      await notify(toPandit(p), {
        subject: `Reminder: ${what} ${extra.hours === 2 ? "in 2 hours" : "tomorrow"}`,
        text: online(b)
          ? `Reminder: online ${what} for ${b.name} on ${at}. Your link: ${b.video_link ?? "add it in the app"}.` +
            sankalpLine(b)
          : `Reminder: ${what} for ${b.name} on ${at} at ${b.address}.` + sankalpLine(b),
        link: panditLink(b),
      });
      break;
    case "due":
      await notify(toFamily(b), {
        subject: `Your ${b.repeat} ${what} on ${at}`,
        text: `Your ${b.repeat} ${what} with ${p.display_name} is next on ${at}. ` +
          `Confirm and pay to send the request.`,
        link: familyLink(b),
      });
      break;
    case "issue": {
      const to = (Deno.env.get("ADMIN_EMAIL") ?? "").trim();
      if (to) {
        await notify({ name: "Admin", email: to, channels: ["email"] }, {
          subject: `Problem reported: ${what} on ${at}`,
          text: `${b.name} reported a problem with ${p.display_name}: ${b.issue ?? ""}`,
          link: `${APP_URL}#/admin/pandits`,
        });
      }
      break;
    }
  }
}
