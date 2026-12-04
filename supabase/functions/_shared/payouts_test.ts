// deno test --allow-env supabase/functions/_shared/payouts_test.ts
// (with the repo's import map for jsr:/npm: specifiers)
import { Booking, Pandit, panditShare, payPandit, refundBooking, reversalFor } from "./pandit.ts";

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
