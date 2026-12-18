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
  /** Null while a pay-direct request waits for the pandit's price. */
  price_cents: number | null;
  fee_cents: number | null;
  /** "usd" (card, through Stripe) or "inr" (paid to the pandit directly). */
  currency?: string;
  /** India: the family pays the pandit (UPI or cash); no card is involved. */
  pay_direct?: boolean;
  price_confirmed_at?: string | null;
  /** The family's time zone, for messages about online poojas. */
  family_time_zone?: string | null;
  status: string;
  respond_by: string | null;
  payment_intent_id: string | null;
  captured_at: string | null;
  refunded_cents: number;
  /** Set once the pandit's share was sent (after the pooja). */
  paid_out_at?: string | null;
  transfer_id?: string | null;
  payout_cents?: number | null;
  payout_reversed_cents?: number;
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
  /** "US" or "IN". */
  country?: string;
  /** India: where families pay the pandit. */
  upi_id?: string | null;
}

/**
 * The pandit's share of what the family finally paid: the price less
 * refunds, less the platform's commission in the same proportion.
 */
export function panditShare(b: Pick<Booking, "price_cents" | "fee_cents" | "refunded_cents">): number {
  const price = b.price_cents ?? 0;
  if (price <= 0) return 0;
  const kept = Math.max(0, price - b.refunded_cents);
  return Math.max(0, Math.round(kept * (price - (b.fee_cents ?? 0)) / price));
}

/** How much of a refund comes back from the pandit once they were paid. */
export function reversalFor(
  b: Pick<Booking, "price_cents" | "fee_cents" | "payout_cents" | "payout_reversed_cents">,
  refund: number,
): number {
  const paid = (b.payout_cents ?? 0) - (b.payout_reversed_cents ?? 0);
  const price = b.price_cents ?? 0;
  if (paid <= 0 || price <= 0) return 0;
  return Math.min(paid, Math.round(refund * (price - (b.fee_cents ?? 0)) / price));
}

/**
 * Sends the pandit their share after the pooja (a separate transfer from
 * the family's charge). Safe to call twice: Stripe's idempotency key and
 * the paid_out_at check stop a second transfer. Bookings made before this
 * change were destination charges, already paid when captured.
 */
export async function payPandit(
  db: SupabaseClient,
  pay: Stripe,
  b: Booking,
  p: Pandit,
): Promise<Booking | null> {
  if (b.pay_direct || b.paid_out_at || !b.captured_at || !b.payment_intent_id ||
    !p.stripe_account_id) {
    return null;
  }
  const pi = await pay.paymentIntents.retrieve(b.payment_intent_id);
  let amount = 0;
  let transferId: string | null = null;
  if (pi.transfer_data?.destination) {
    transferId = "destination_charge";
    amount = panditShare(b);
  } else {
    amount = panditShare(b);
    if (amount > 0) {
      const charge = typeof pi.latest_charge === "string"
        ? pi.latest_charge
        : pi.latest_charge?.id;
      const transfer = await pay.transfers.create({
        amount,
        currency: "usd",
        destination: p.stripe_account_id,
        ...(charge ? { source_transaction: charge } : {}),
        transfer_group: `pandit_booking_${b.id}`,
        metadata: { booking_id: b.id },
      }, { idempotencyKey: `pandit-payout-${b.id}` });
      transferId = transfer.id;
    }
  }
  const { data } = await db.from("pandit_bookings").update({
    paid_out_at: new Date().toISOString(),
    transfer_id: transferId,
    payout_cents: amount,
  }).eq("id", b.id).is("paid_out_at", null).select("*");
  return (data?.[0] as Booking | undefined) ?? null;
}

/**
 * Refunds [amount] to the family. Before the pandit was paid it is a plain
 * refund; afterwards the pandit's part comes back from their transfer.
 * Returns the amount refunded.
 */
export async function refundBooking(
  db: SupabaseClient,
  pay: Stripe,
  b: Booking,
  amount: number,
): Promise<number> {
  if (b.pay_direct || !b.payment_intent_id || amount <= 0) return 0;
  const pi = await pay.paymentIntents.retrieve(b.payment_intent_id);
  if (pi.transfer_data?.destination) {
    // Older destination-charge booking.
    const r = await pay.refunds.create({
      payment_intent: b.payment_intent_id,
      amount,
      reverse_transfer: true,
      refund_application_fee: true,
      metadata: { booking_id: b.id },
    });
    return r.amount;
  }
  const r = await pay.refunds.create({
    payment_intent: b.payment_intent_id,
    amount,
    metadata: { booking_id: b.id },
  });
  const back = reversalFor(b, r.amount);
  if (back > 0 && b.transfer_id && b.transfer_id.startsWith("tr_")) {
    try {
      await pay.transfers.createReversal(b.transfer_id, {
        amount: back,
        metadata: { booking_id: b.id, refund_id: r.id },
      });
      await db.from("pandit_bookings")
        .update({ payout_reversed_cents: (b.payout_reversed_cents ?? 0) + back })
        .eq("id", b.id);
    } catch (error) {
      // The pandit's Stripe balance can't cover it; the admin follows up.
      console.error("[PANDIT] transfer reversal", b.id, (error as Error).message);
    }
  }
  return r.amount;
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
  if (!b.zip) return "at the family's home";
  return b.zip.length === 6 ? `near PIN ${b.zip}` : `near ZIP ${b.zip}`;
}

/** The pandit answers within respond_hours, and at least 2 hours before the pooja. */
export function respondBy(now: number, slotStart: string, respondHours: number): string {
  return new Date(Math.min(now + respondHours * 3600_000, Date.parse(slotStart) - 2 * 3600_000))
    .toISOString();
}

/** The lowest and highest price a pandit may confirm, in the smallest unit. */
export function priceRange(currency: string | undefined): [number, number] {
  return currency === "inr" ? [10000, 50000000] : [1000, 1000000];
}

/** The platform's commission on [price] at [pct] percent, rounded like the database. */
export function commissionFor(price: number, pct: number): number {
  return Math.round(price * pct / 100);
}

/** The sankalp names, e.g. "Ritesh (Kashyap gotra), Priya". */
function sankalpLine(b: Booking): string {
  const names = (b.sankalp ?? []).map((s) => s.gotra ? `${s.name} (${s.gotra} gotra)` : s.name);
  return names.length ? ` Sankalp: ${names.join(", ")}.` : "";
}

export async function loadBooking(db: SupabaseClient, id: string) {
  const { data: booking } = await db.from("pandit_bookings").select("*").eq("id", id).maybeSingle();
  if (!booking) return null;
  // The pandit's account may have been deleted since (past bookings stay).
  if (!booking.pandit_id) return null;
  const { data: pandit } = await db.from("pandits").select("*").eq("id", booking.pandit_id)
    .maybeSingle();
  if (!pandit) return null;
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

/** "$251.00" or "₹2,100" (rupees in the Indian grouping, no paise when whole). */
export function money(cents: number | null | undefined, currency = "usd"): string {
  if (cents == null) return currency === "inr" ? "price to be confirmed" : "$0.00";
  if (currency === "inr") {
    const rupees = cents / 100;
    return `₹${rupees.toLocaleString("en-IN", {
      minimumFractionDigits: Number.isInteger(rupees) ? 0 : 2,
      maximumFractionDigits: 2,
    })}`;
  }
  return `$${(cents / 100).toFixed(2)}`;
}

/** The booking's price, e.g. "₹2,100" or "price to be confirmed". */
const priceOf = (b: Booking) => money(b.price_cents, b.currency);
const direct = (b: Booking) => !!b.pay_direct;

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

/**
 * The zone a family's messages give times in: their own for an online
 * pooja or consultation (IST in India, their US zone in the US), the
 * pandit's for a pooja at a place (it happens there).
 */
export function familyZone(b: Pick<Booking, "mode" | "family_time_zone">, p: Pick<Pandit, "time_zone">): string {
  const own = b.family_time_zone;
  if (b.mode === "online" && own) {
    try {
      new Intl.DateTimeFormat("en-US", { timeZone: own });
      return own;
    } catch (_) {
      // Unknown zone: the pandit's.
    }
  }
  return p.time_zone;
}

/** Messages for each step: the pandit's local time for the pandit, the family's zone for the family (see familyZone). */
export async function tell(
  event:
    | "requested" | "accepted" | "declined" | "expired" | "cancelled_by_family"
    | "cancelled_by_pandit" | "on_the_way" | "completed" | "reminder"
    | "due" | "issue" | "paid_out",
  b: Booking,
  p: Pandit,
  extra: { refund?: number; hours?: number } = {},
) {
  // The pandit's own time for the pandit; the family's for the family.
  const at = when(b.slot_start, p.time_zone);
  const atFamily = when(b.slot_start, familyZone(b, p));
  const what = pooja(b);
  switch (event) {
    case "requested":
      await notify(toPandit(p), {
        subject: `New booking request: ${what}, ${at}`,
        text: `New request from ${b.name}: ${what} on ${at} ${where(b)}, ` +
          (direct(b)
            ? (b.price_cents == null
              ? "price on request: confirm your price when you accept. "
              : `${priceOf(b)} (you can confirm a different price when you accept). `) +
              "The family pays you directly after the pooja. "
            : `${priceOf(b)} (you receive ${money((b.price_cents ?? 0) - (b.fee_cents ?? 0))}). `) +
          `Please accept or decline by ${when(b.respond_by ?? b.slot_start, p.time_zone)}.` +
          (online(b) && !p.video_link ? " Add your meeting link when you accept." : "") +
          (b.ship_prasad ? " The family asked for prasad by post." : "") +
          sankalpLine(b),
        link: panditLink(b),
      });
      await notify(toFamily(b), {
        subject: `Request sent to ${p.display_name}`,
        text: `Your ${what} request for ${atFamily} was sent to ${p.display_name}. ` +
          (direct(b)
            ? "Nothing to pay now: the pandit confirms the price when accepting, " +
              "and you pay them directly (UPI or cash) after the pooja."
            : `Your card is only held; you are charged when the pandit accepts.`),
        link: familyLink(b),
      });
      break;
    case "accepted":
      await notify(toFamily(b), {
        subject: `Confirmed: ${what} with ${p.display_name}`,
        text: `${p.display_name} accepted your ${what} on ${atFamily}. ` +
          (direct(b)
            ? `Price: ${priceOf(b)}, paid to the pandit after the pooja` +
              (p.upi_id ? ` (UPI: ${p.upi_id})` : "") + "."
            : `${priceOf(b)} was charged.`) +
          ` Pandit's phone: ${p.phone}.` +
          (online(b) && b.video_link ? ` Join the pooja online: ${b.video_link}` : ""),
        link: familyLink(b),
      });
      break;
    case "declined":
    case "expired":
      await notify(toFamily(b), {
        subject: `${p.display_name} can't make it`,
        text: `${p.display_name} ${event === "declined" ? "is not available" : "did not answer in time"} ` +
          `for your ${what} on ${atFamily}. ` +
          (direct(b) ? "" : "The hold on your card was released. ") +
          `Please choose another pandit.`,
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
        text: `Your ${what} on ${atFamily} is cancelled. ` +
          (direct(b) ? "Nothing was paid through the app." :
            extra.refund ? `${money(extra.refund, b.currency)} will be refunded in 5–10 days.` :
            b.captured_at ? "As it was within the free-cancellation window, no refund is due." :
            "The hold on your card was released."),
        link: familyLink(b),
      });
      break;
    case "cancelled_by_pandit":
      await notify(toFamily(b), {
        subject: `${p.display_name} cancelled your booking`,
        text: `${p.display_name} had to cancel your ${what} on ${atFamily}. ` +
          (direct(b) ? "" : `You get a full refund. `) +
          `Please choose another pandit.`,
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
    case "paid_out":
      if (!b.payout_cents) break;
      await notify(toPandit(p), {
        subject: `Payment sent: ${what}, ${at}`,
        text: `${money(b.payout_cents)} for the ${what} on ${at} is on its way to your bank ` +
          `through Stripe (usually 2 business days).`,
        link: panditLink(b),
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
        text: `Reminder: ${what} with ${p.display_name} on ${atFamily}. Keep the samagri ready; ` +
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
        subject: `Your ${b.repeat} ${what} on ${atFamily}`,
        text: `Your ${b.repeat} ${what} with ${p.display_name} is next on ${atFamily}. ` +
          (direct(b) ? `Confirm to send the request.` : `Confirm and pay to send the request.`),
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
