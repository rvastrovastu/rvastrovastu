// Which admin emails a change to a pandits row calls for.

type Row = Record<string, unknown> | null | undefined;

export interface Payload {
  type?: string;
  table?: string;
  record?: Row;
  old_record?: Row;
}

/** Which notices this change calls for (a row can submit and be approved at once). */
export function events(p: Payload): Array<"signed_up" | "submitted" | "approved"> {
  const now = p.record ?? {};
  const before = p.old_record ?? {};
  const out: Array<"signed_up" | "submitted" | "approved"> = [];
  if (p.type === "INSERT") out.push("signed_up");
  if (now.submitted_at && !before.submitted_at && p.type !== "INSERT") out.push("submitted");
  if (now.status === "approved" && before.status !== "approved") out.push("approved");
  return out;
}
