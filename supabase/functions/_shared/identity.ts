// Stripe Identity results for pandit registration. Used by the
// pandit-identity function (when the pandit comes back from Stripe) and by
// the Stripe webhook (identity.verification_session.* events).
//
// We keep only what approval needs: the status, the name on the ID, when
// it was verified, and whether the ID's address matches the home address
// the pandit entered. ID images, the date of birth and document numbers
// stay with Stripe.

import type { SupabaseClient } from "jsr:@supabase/supabase-js@2";
import type Stripe from "npm:stripe@17.7.0";

const words = (s: string | null | undefined) =>
  (s ?? "")
    .normalize("NFKD")
    .replace(/[̀-ͯ]/g, "")
    .toLowerCase()
    .replace(/[^a-z\s-]/g, " ")
    .split(/[\s-]+/)
    .filter(Boolean);

/** The ID's first and last names both appear in the legal name entered. */
export function namesMatch(
  legalName: string | null | undefined,
  first: string | null | undefined,
  last: string | null | undefined,
): boolean {
  const legal = new Set(words(legalName));
  const firstWords = words(first);
  const lastWords = words(last);
  if (!legal.size || !firstWords.length || !lastWords.length) return false;
  return legal.has(firstWords[0]) && lastWords.every((w) => legal.has(w));
}

/** Same 5-digit ZIP and the same house number. */
export function addressMatches(
  street: string | null | undefined,
  zip: string | null | undefined,
  idAddress: { line1?: string | null; postal_code?: string | null } | null | undefined,
): boolean {
  if (!street || !zip || !idAddress?.line1 || !idAddress.postal_code) return false;
  const zip5 = (z: string) => z.replace(/\D/g, "").slice(0, 5);
  const number = (s: string) => s.trim().match(/^\d+[a-z]?/i)?.[0]?.toLowerCase() ?? null;
  const a = number(street);
  return zip5(idAddress.postal_code) === zip5(zip) && a !== null && a === number(idAddress.line1);
}

/** Whole years from [dob] to today. */
export function ageFrom(dob: { year?: number | null; month?: number | null; day?: number | null } | null | undefined, today = new Date()): number | null {
  if (!dob?.year || !dob.month || !dob.day) return null;
  let age = today.getUTCFullYear() - dob.year;
  const beforeBirthday = today.getUTCMonth() + 1 < dob.month ||
    (today.getUTCMonth() + 1 === dob.month && today.getUTCDate() < dob.day);
  if (beforeBirthday) age--;
  return age;
}

/**
 * Reads [sessionId] from Stripe (with the verified name, address and
 * date of birth) and records the outcome on the pandit. Returns the new
 * id_status.
 */
export async function applyIdentity(
  stripe: Stripe,
  db: SupabaseClient,
  sessionId: string,
): Promise<string | null> {
  const session = await stripe.identity.verificationSessions.retrieve(sessionId, {
    expand: ["verified_outputs", "verified_outputs.dob"],
  });
  const { data: pandit } = await db.from("pandits").select("*")
    .eq("id_session_id", session.id).maybeSingle();
  if (!pandit) {
    console.error("[IDENTITY] no pandit for session", session.id);
    return null;
  }

  const fields: Record<string, unknown> = {};
  switch (session.status) {
    case "processing":
      fields.id_status = "processing";
      break;
    case "requires_input":
      fields.id_status = "requires_input";
      fields.id_note = session.last_error?.code ?? null;
      break;
    case "canceled":
      fields.id_status = "not_started";
      break;
    case "verified": {
      const out = session.verified_outputs;
      const name = [out?.first_name, out?.last_name].filter(Boolean).join(" ");
      const age = ageFrom(out?.dob ?? null);
      const nameOk = namesMatch(pandit.legal_name, out?.first_name, out?.last_name);
      const adult = age === null || age >= 18;
      fields.id_verified_name = name || null;
      fields.id_verified_at = new Date().toISOString();
      if (nameOk && adult) {
        fields.id_status = "verified";
        fields.id_note = null;
      } else {
        // Stripe verified the document, but it doesn't fit the application:
        // an admin decides.
        fields.id_status = "review";
        fields.id_note = !adult ? "under_18" : "name_mismatch";
      }
      if (
        ["not_started", "submitted", "rejected"].includes(pandit.address_status) &&
        addressMatches(pandit.street, pandit.zip, out?.address ?? null)
      ) {
        fields.address_status = "id_match";
      }
      break;
    }
  }
  if (Object.keys(fields).length) {
    const { error } = await db.from("pandits").update(fields).eq("id", pandit.id);
    if (error) throw error;
  }
  return (fields.id_status as string | undefined) ?? pandit.id_status;
}
