// deno test supabase/functions/notify-pandit-admin/events_test.ts
import { events } from "./events.ts";

function assertEquals(a: unknown, b: unknown) {
  if (JSON.stringify(a) !== JSON.stringify(b)) {
    throw new Error(`${JSON.stringify(a)} != ${JSON.stringify(b)}`);
  }
}

Deno.test("a new pandit row is a sign-up", () => {
  assertEquals(events({ type: "INSERT", record: { status: "pending" } }), ["signed_up"]);
});

Deno.test("setting submitted_at is a submitted application", () => {
  assertEquals(
    events({
      type: "UPDATE",
      record: { status: "pending", submitted_at: "2026-12-18T10:00:00Z" },
      old_record: { status: "pending", submitted_at: null },
    }),
    ["submitted"],
  );
});

Deno.test("pending to approved is an approval", () => {
  assertEquals(
    events({
      type: "UPDATE",
      record: { status: "approved", submitted_at: "x" },
      old_record: { status: "pending", submitted_at: "x" },
    }),
    ["approved"],
  );
});

Deno.test("other edits send nothing", () => {
  assertEquals(
    events({
      type: "UPDATE",
      record: { status: "approved", submitted_at: "x", bio: "new" },
      old_record: { status: "approved", submitted_at: "x", bio: "old" },
    }),
    [],
  );
});
