// deno test --allow-env supabase/functions/_shared/payouts_test.ts
// (with the repo's import map for jsr:/npm: specifiers)
import {
  Booking,
  commissionFor,
  familyZone,
  money,
  Pandit,
  panditShare,
  payPandit,
  priceRange,
  refundBooking,
  respondBy,
  reversalFor,
} from "./pandit.ts";

function assertEquals(actual: unknown, expected: unknown, msg = "") {
  const a = JSON.stringify(actual), e = JSON.stringify(expected);
  if (a !== e) throw new Error(`${msg} expected ${e}, got ${a}`);
}

const base = {
  id: "b1",
  price_cents: 25100,
  fee_cents: 3765, // 15%
  refunded_cents: 0,
  payment_intent_id: "pi_1",
  captured_at: "2026-12-01T00:00:00Z",
  paid_out_at: null,
  transfer_id: null,
  payout_cents: null,
  payout_reversed_cents: 0,
} as unknown as Booking;
const pandit = { id: "p1", stripe_account_id: "acct_1" } as unknown as Pandit;

/** A Stripe stand-in that records calls. */
function fakeStripe(destination?: string) {
  const calls: { op: string; args: unknown[] }[] = [];
  const pay = {
    paymentIntents: {
      retrieve: (...args: unknown[]) => {
        calls.push({ op: "retrieve", args });
        return Promise.resolve({
          id: "pi_1",
          latest_charge: "ch_1",
          transfer_data: destination ? { destination } : null,
        });
      },
    },
    transfers: {
      create: (...args: unknown[]) => {
        calls.push({ op: "transfer", args });
        return Promise.resolve({ id: "tr_1" });
      },
      createReversal: (...args: unknown[]) => {
        calls.push({ op: "reversal", args });
        return Promise.resolve({ id: "trr_1" });
      },
    },
    refunds: {
      create: (...args: unknown[]) => {
        calls.push({ op: "refund", args });
        return Promise.resolve({ id: "re_1", amount: (args[0] as { amount: number }).amount });
      },
    },
  };
  return { pay, calls };
}

/** A database stand-in for the update chains used. */
function fakeDb(row: Record<string, unknown>) {
  const updates: Record<string, unknown>[] = [];
  const chain = (fields: Record<string, unknown>) => {
    updates.push(fields);
    const result = { data: [{ ...row, ...fields }], error: null };
    const c: Record<string, unknown> = {
      eq: () => c,
      is: () => c,
      select: () => Promise.resolve(result),
      then: (r: (v: unknown) => unknown) => Promise.resolve(result).then(r),
    };
    return c;
  };
  return { db: { from: () => ({ update: chain }) }, updates };
}

Deno.test("share: price less commission, and less refunds in proportion", () => {
  assertEquals(panditShare(base), 21335);
  assertEquals(panditShare({ ...base, refunded_cents: 25100 }), 0);
  assertEquals(panditShare({ ...base, refunded_cents: 12550 }), 10668);
});

Deno.test("reversal: the pandit's part of a refund, never more than paid", () => {
  const paid = { ...base, payout_cents: 21335 };
  assertEquals(reversalFor(paid, 25100), 21335);
  assertEquals(reversalFor(paid, 10000), 8500);
  assertEquals(reversalFor({ ...paid, payout_reversed_cents: 21000 }, 10000), 335);
  assertEquals(reversalFor(base, 10000), 0);
});

Deno.test("payout: one transfer of the share, tied to the charge, once", async () => {
  const { pay, calls } = fakeStripe();
  const { db, updates } = fakeDb(base as unknown as Record<string, unknown>);
  // deno-lint-ignore no-explicit-any
  const paid = await payPandit(db as any, pay as any, base, pandit);
  const t = calls.find((c) => c.op === "transfer")!;
  const [params, opts] = t.args as [Record<string, unknown>, Record<string, unknown>];
  assertEquals(
    [params.amount, params.destination, params.source_transaction, opts.idempotencyKey],
    [21335, "acct_1", "ch_1", "pandit-payout-b1"],
  );
  assertEquals([updates[0].transfer_id, updates[0].payout_cents], ["tr_1", 21335]);
  assertEquals(!!paid, true);

  // Already paid, not captured, or no Stripe account: nothing happens.
  const again = fakeStripe();
  for (const b of [{ ...base, paid_out_at: "x" }, { ...base, captured_at: null }]) {
    // deno-lint-ignore no-explicit-any
    assertEquals(await payPandit(db as any, again.pay as any, b as Booking, pandit), null);
  }
  // deno-lint-ignore no-explicit-any
  await payPandit(db as any, again.pay as any, base, { ...pandit, stripe_account_id: null } as any);
  assertEquals(again.calls.length, 0);
});

Deno.test("payout: older destination-charge bookings aren't paid twice", async () => {
  const { pay, calls } = fakeStripe("acct_1");
  const { db, updates } = fakeDb(base as unknown as Record<string, unknown>);
  // deno-lint-ignore no-explicit-any
  await payPandit(db as any, pay as any, base, pandit);
  assertEquals(calls.some((c) => c.op === "transfer"), false);
  assertEquals(updates[0].transfer_id, "destination_charge");
});

Deno.test("refund before payout: plain refund, nothing reversed", async () => {
  const { pay, calls } = fakeStripe();
  const { db } = fakeDb({});
  // deno-lint-ignore no-explicit-any
  const back = await refundBooking(db as any, pay as any, base, 25100);
  assertEquals(back, 25100);
  const r = calls.find((c) => c.op === "refund")!.args[0] as Record<string, unknown>;
  assertEquals([r.amount, r.reverse_transfer], [25100, undefined]);
  assertEquals(calls.some((c) => c.op === "reversal"), false);
});

Deno.test("refund after payout: the pandit's part comes back", async () => {
  const { pay, calls } = fakeStripe();
  const { db, updates } = fakeDb({});
  const paid = { ...base, transfer_id: "tr_1", payout_cents: 21335, paid_out_at: "x" } as Booking;
  // deno-lint-ignore no-explicit-any
  await refundBooking(db as any, pay as any, paid, 10000);
  const rev = calls.find((c) => c.op === "reversal")!;
  assertEquals([rev.args[0], (rev.args[1] as { amount: number }).amount], ["tr_1", 8500]);
  assertEquals(updates[0].payout_reversed_cents, 8500);
});

// ---------- India: rupees, paid directly ----------

Deno.test("money shows rupees in the Indian grouping", () => {
  assertEquals(money(210000, "inr"), "₹2,100");
  assertEquals(money(12345678, "inr"), "₹1,23,456.78");
  assertEquals(money(null, "inr"), "price to be confirmed");
  assertEquals(money(25100), "$251.00");
});

Deno.test("commission and price ranges follow the currency", () => {
  assertEquals(commissionFor(210000, 15), 31500);
  assertEquals(commissionFor(25100, 15), 3765);
  assertEquals(priceRange("inr"), [10000, 50000000]);
  assertEquals(priceRange("usd"), [1000, 1000000]);
});

Deno.test("the pandit answers within the hours, and 2 hours before the pooja", () => {
  const now = Date.parse("2026-12-08T00:00:00Z");
  assertEquals(respondBy(now, "2026-12-10T00:00:00Z", 12), "2026-12-08T12:00:00.000Z");
  assertEquals(respondBy(now, "2026-12-08T06:00:00Z", 12), "2026-12-08T04:00:00.000Z");
});

Deno.test("pay-direct bookings are never paid out or refunded through Stripe", async () => {
  const b = { ...base, pay_direct: true, price_cents: null, fee_cents: null } as unknown as Booking;
  assertEquals(panditShare(b), 0);
  const { db } = fakeDb({});
  const { pay, calls } = fakeStripe();
  // deno-lint-ignore no-explicit-any
  assertEquals(await payPandit(db as any, pay as any, b, pandit), null);
  // deno-lint-ignore no-explicit-any
  assertEquals(await refundBooking(db as any, pay as any, b, 5000), 0);
  assertEquals(calls.length, 0);
});

Deno.test("families get online times in their own zone, place poojas in the pandit's", () => {
  const p = { time_zone: "America/Chicago" };
  assertEquals(familyZone({ mode: "online", family_time_zone: "Asia/Kolkata" }, p), "Asia/Kolkata");
  assertEquals(familyZone({ mode: "home", family_time_zone: "Asia/Kolkata" }, p), "America/Chicago");
  assertEquals(familyZone({ mode: "online", family_time_zone: null }, p), "America/Chicago");
  assertEquals(familyZone({ mode: "online", family_time_zone: "Mars/Base" }, p), "America/Chicago");
});
