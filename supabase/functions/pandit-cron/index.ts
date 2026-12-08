// Runs every 10 minutes (Supabase Cron → this function, with the header
// x-cron-secret: PANDIT_CRON_SECRET):
//   1. Requests the pandit didn't answer in time: release the card hold.
//   2. Reminders 24 hours and 2 hours before the pooja.
//   3. Monthly / yearly bookings: create the next date and ask the family
//      to confirm and pay.
//   4. Payouts: 24 hours after a pooja with no open problem, the pandit's
//      share is transferred (and a pooja the pandit didn't mark done is
//      marked complete).
//   5. Pandits paid directly (India): 24 hours after a pooja with no open
//      problem, it is marked complete, so its commission becomes due.
//
// Deploy without JWT checks: supabase functions deploy pandit-cron --no-verify-jwt

import { admin, Booking, json, loadBooking, payPandit, stripe, tell } from "../_shared/pandit.ts";

const SECRET = Deno.env.get("PANDIT_CRON_SECRET") ?? "";
const HOUR = 3600_000;

Deno.serve(async (req) => {
  if (!SECRET || req.headers.get("x-cron-secret") !== SECRET) {
    return new Response("unauthorized", { status: 401 });
  }
  const db = admin();
  const pay = stripe();
  const now = new Date();
  const report = { expired: 0, reminded: 0, repeats: 0, paid: 0, completed: 0 };

  // 1. Unanswered requests.
  const { data: late } = await db.from("pandit_bookings").select("id")
    .eq("status", "requested").lt("respond_by", now.toISOString()).limit(100);
  for (const { id } of late ?? []) {
    const { data } = await db.from("pandit_bookings")
      .update({ status: "expired", cancelled_by: "system" })
      .eq("id", id).eq("status", "requested").select("*");
    const b = data?.[0] as Booking | undefined;
    if (!b) continue;
    if (b.payment_intent_id && pay) {
      await pay.paymentIntents.cancel(b.payment_intent_id).catch((e) =>
        console.error("[CRON] release hold", id, e.message)
      );
    }
    const loaded = await loadBooking(db, id);
    if (loaded) await tell("expired", loaded.booking, loaded.pandit);
    report.expired++;
  }

  // 2. Reminders.
  for (const [flag, hours] of [["reminded_24h", 24], ["reminded_2h", 2]] as const) {
    const { data: soon } = await db.from("pandit_bookings").select("id")
      .in("status", ["accepted", "on_the_way"])
      .eq(flag, false)
      .gt("slot_start", now.toISOString())
      .lte("slot_start", new Date(now.getTime() + hours * HOUR).toISOString())
      .limit(200);
    for (const { id } of soon ?? []) {
      const { data } = await db.from("pandit_bookings").update({ [flag]: true })
        .eq("id", id).eq(flag, false).select("id");
      if (!data?.length) continue;
      // The 24h reminder is skipped when the 2h one is about to go.
      const loaded = await loadBooking(db, id);
      if (!loaded) continue;
      if (hours === 24 && Date.parse(loaded.booking.slot_start) - now.getTime() < 3 * HOUR) continue;
      await tell("reminder", loaded.booking, loaded.pandit, { hours });
      report.reminded++;
    }
  }

  // 3. Next date of repeating bookings.
  const { data: spawned, error } = await db.rpc("pandit_spawn_repeats");
  if (error) console.error("[CRON] repeats", error);
  for (const row of (spawned ?? []) as Booking[]) {
    const loaded = await loadBooking(db, row.id);
    if (loaded) await tell("due", loaded.booking, loaded.pandit);
    report.repeats++;
  }

  // 4. Payouts, 24 hours after the pooja unless a problem is open.
  if (pay) {
    const { data: done } = await db.from("pandit_bookings").select("id")
      .is("paid_out_at", null)
      .not("captured_at", "is", null)
      .lt("slot_end", new Date(now.getTime() - 24 * HOUR).toISOString())
      .in("status", ["accepted", "on_the_way", "in_progress", "completed", "cancelled"])
      .or("issue_status.is.null,issue_status.neq.open")
      .limit(50);
    for (const { id } of done ?? []) {
      try {
        const loaded = await loadBooking(db, id);
        if (!loaded) continue;
        let b = loaded.booking;
        if (["accepted", "on_the_way", "in_progress"].includes(b.status)) {
          const { data } = await db.from("pandit_bookings").update({ status: "completed" })
            .eq("id", id).eq("status", b.status).select("*");
          if (!data?.length) continue;
          b = data[0] as Booking;
        }
        const paid = await payPandit(db, pay, b, loaded.pandit);
        if (paid) {
          await tell("paid_out", paid, loaded.pandit);
          report.paid++;
        }
      } catch (error) {
        console.error("[CRON] payout", id, (error as Error).message);
      }
    }
  }

  // 5. Pay-direct poojas the pandit didn't mark done.
  const { data: past } = await db.from("pandit_bookings").select("id, status")
    .eq("pay_direct", true)
    .lt("slot_end", new Date(now.getTime() - 24 * HOUR).toISOString())
    .in("status", ["accepted", "on_the_way", "in_progress"])
    .or("issue_status.is.null,issue_status.neq.open")
    .limit(100);
  for (const { id, status } of past ?? []) {
    const { data } = await db.from("pandit_bookings").update({ status: "completed" })
      .eq("id", id).eq("status", status).select("id");
    if (!data?.length) continue;
    const loaded = await loadBooking(db, id);
    if (loaded) await tell("completed", loaded.booking, loaded.pandit);
    report.completed++;
  }

  return json(report);
});
