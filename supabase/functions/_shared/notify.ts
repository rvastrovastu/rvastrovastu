// Email, text (SMS) and WhatsApp messages for pandit bookings.
//
// Each channel is used only when its secrets are set, so you can start
// with email alone and add the others later:
//   Email     RESEND_API_KEY, NOTIFY_FROM_EMAIL (e.g. "RV Astro Vastu <bookings@rvastrovastu.com>")
//   Text      TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM (+1… number or Messaging Service SID MG…)
//   WhatsApp  WA_ACCESS_TOKEN, WA_PHONE_NUMBER_ID (already set for consultations),
//             WA_PANDIT_TEMPLATE (default pandit_update): a Utility template
//             with two body parameters: {{1}} name, {{2}} message.
//
// A failed channel is logged and never stops the booking change.

export type Channel = "email" | "sms" | "whatsapp";

export interface Recipient {
  name: string;
  email?: string | null;
  phone?: string | null;
  channels: string[];
}

export interface Message {
  subject: string;
  /** One or two plain sentences; used as the text and WhatsApp body. */
  text: string;
  /** Optional link shown under the text (email) or appended (SMS). */
  link?: string;
}

const RESEND_KEY = Deno.env.get("RESEND_API_KEY") ?? "";
const FROM_EMAIL =
  Deno.env.get("NOTIFY_FROM_EMAIL") ?? "RV Astro Vastu <bookings@rvastrovastu.com>";
const TWILIO_SID = Deno.env.get("TWILIO_ACCOUNT_SID") ?? "";
const TWILIO_TOKEN = Deno.env.get("TWILIO_AUTH_TOKEN") ?? "";
const TWILIO_FROM = Deno.env.get("TWILIO_FROM") ?? "";
const WA_TOKEN = Deno.env.get("WA_ACCESS_TOKEN") ?? "";
const WA_PHONE_ID = Deno.env.get("WA_PHONE_NUMBER_ID") ?? "";
const WA_TEMPLATE = Deno.env.get("WA_PANDIT_TEMPLATE") ?? "pandit_update";
const WA_API_VERSION = Deno.env.get("WA_API_VERSION") ?? "v21.0";

/** US numbers without a country code get +1. Returns digits with country code. */
export function e164Digits(raw: unknown): string | null {
  let digits = String(raw ?? "").replace(/\D/g, "");
  if (digits.length === 10) digits = `1${digits}`;
  return digits.length >= 11 && digits.length <= 15 ? digits : null;
}

function clean(value: unknown, max: number): string {
  const text = String(value ?? "").replace(/[\r\n\t]+/g, " ").replace(/ {2,}/g, " ").trim();
  return (text || "-").slice(0, max);
}

function escapeHtml(s: string): string {
  return s.replace(/[&<>"']/g, (c) =>
    ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!
  );
}

async function sendEmail(to: Recipient, msg: Message): Promise<boolean> {
  if (!RESEND_KEY || !to.email) return false;
  const link = msg.link
    ? `<p><a href="${escapeHtml(msg.link)}" style="color:#b45309">Open in RV Astro Vastu</a></p>`
    : "";
  const res = await fetch("https://api.resend.com/emails", {
    method: "POST",
    signal: AbortSignal.timeout(10_000),
    headers: { Authorization: `Bearer ${RESEND_KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      from: FROM_EMAIL,
      to: [to.email],
      subject: msg.subject,
      text: `Namaste ${to.name},\n\n${msg.text}${msg.link ? `\n\n${msg.link}` : ""}\n\n— RV Astro Vastu`,
      html:
        `<p>Namaste ${escapeHtml(to.name)},</p><p>${escapeHtml(msg.text)}</p>${link}` +
        `<p style="color:#666">— RV Astro Vastu</p>`,
    }),
  });
  if (!res.ok) console.error("[NOTIFY] email failed", res.status, await res.text());
  return res.ok;
}

async function sendSms(to: Recipient, msg: Message): Promise<boolean> {
  const number = e164Digits(to.phone);
  if (!TWILIO_SID || !TWILIO_TOKEN || !TWILIO_FROM || !number) return false;
  const body = new URLSearchParams({
    To: `+${number}`,
    Body: clean(`RV Astro Vastu: ${msg.text}${msg.link ? ` ${msg.link}` : ""}`, 600),
  });
  body.set(TWILIO_FROM.startsWith("MG") ? "MessagingServiceSid" : "From", TWILIO_FROM);
  const res = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${TWILIO_SID}/Messages.json`,
    {
      method: "POST",
      signal: AbortSignal.timeout(10_000),
      headers: {
        Authorization: `Basic ${btoa(`${TWILIO_SID}:${TWILIO_TOKEN}`)}`,
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body,
    },
  );
  if (!res.ok) console.error("[NOTIFY] sms failed", res.status, await res.text());
  return res.ok;
}

async function sendWhatsApp(to: Recipient, msg: Message): Promise<boolean> {
  const number = e164Digits(to.phone);
  if (!WA_TOKEN || !WA_PHONE_ID || !number) return false;
  const res = await fetch(`https://graph.facebook.com/${WA_API_VERSION}/${WA_PHONE_ID}/messages`, {
    method: "POST",
    signal: AbortSignal.timeout(10_000),
    headers: { Authorization: `Bearer ${WA_TOKEN}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      messaging_product: "whatsapp",
      to: number,
      type: "template",
      template: {
        name: WA_TEMPLATE,
        language: { code: "en" },
        components: [{
          type: "body",
          parameters: [
            { type: "text", text: clean(to.name, 60) },
            { type: "text", text: clean(`${msg.text}${msg.link ? ` ${msg.link}` : ""}`, 900) },
          ],
        }],
      },
    }),
  });
  if (!res.ok) console.error("[NOTIFY] whatsapp failed", res.status, await res.text());
  return res.ok;
}

/** Sends on every channel the recipient chose. Never throws. */
export async function notify(to: Recipient, msg: Message): Promise<Channel[]> {
  const sent: Channel[] = [];
  const tasks: Promise<void>[] = [];
  const run = (channel: Channel, send: () => Promise<boolean>) =>
    tasks.push(
      send().then((ok) => {
        if (ok) sent.push(channel);
      }).catch((error) => console.error(`[NOTIFY] ${channel} error`, error)),
    );
  if (to.channels.includes("email")) run("email", () => sendEmail(to, msg));
  if (to.channels.includes("sms")) run("sms", () => sendSms(to, msg));
  if (to.channels.includes("whatsapp")) run("whatsapp", () => sendWhatsApp(to, msg));
  await Promise.all(tasks);
  return sent;
}
