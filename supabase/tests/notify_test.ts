// deno test --allow-env supabase/tests/notify_test.ts (notifications and identity checks)
function assertEquals(a: unknown, b: unknown) {
  if (JSON.stringify(a) !== JSON.stringify(b)) throw new Error(`${JSON.stringify(a)} != ${JSON.stringify(b)}`);
}

Deno.env.set("RESEND_API_KEY", "re_test");
Deno.env.set("TWILIO_ACCOUNT_SID", "AC1");
Deno.env.set("TWILIO_AUTH_TOKEN", "t");
Deno.env.set("TWILIO_FROM", "+15550000000");
Deno.env.set("WA_ACCESS_TOKEN", "w");
Deno.env.set("WA_PHONE_NUMBER_ID", "1");
const { notify, e164Digits } = await import("../functions/_shared/notify.ts");

Deno.test("US numbers get +1; bad numbers are rejected", () => {
  assertEquals(e164Digits("(214) 555-0101"), "12145550101");
  assertEquals(e164Digits("+91 98765 43210"), "919876543210");
  assertEquals(e164Digits("555"), null);
});

Deno.test("sends only on the chosen channels", async () => {
  const hosts: string[] = [];
  const real = globalThis.fetch;
  globalThis.fetch = (input: string | URL | Request) => {
    hosts.push(new URL(String(input)).host);
    return Promise.resolve(new Response("{}", { status: 200 }));
  };
  try {
    const sent = await notify(
      { name: "Ritesh", email: "r@example.com", phone: "2145550101", channels: ["email", "whatsapp"] },
      { subject: "Hi", text: "Test" },
    );
    assertEquals(sent.sort(), ["email", "whatsapp"]);
    assertEquals(hosts.sort(), ["api.resend.com", "graph.facebook.com"]);
  } finally {
    globalThis.fetch = real;
  }
});

Deno.test("a failing channel doesn't throw", async () => {
  const real = globalThis.fetch;
  globalThis.fetch = () => Promise.reject(new Error("offline"));
  try {
    const sent = await notify(
      { name: "A", email: "a@example.com", phone: "2145550101", channels: ["email", "sms", "whatsapp"] },
      { subject: "Hi", text: "Test" },
    );
    assertEquals(sent, []);
  } finally {
    globalThis.fetch = real;
  }
});

const { namesMatch, addressMatches, ageFrom } = await import("../functions/_shared/identity.ts");

Deno.test("ID names match the legal name entered", () => {
  assertEquals(namesMatch("Ramesh Kumar Sharma", "RAMESH", "SHARMA"), true);
  assertEquals(namesMatch("Ramesh Kumar Sharma", "Ramesh Kumar", "Sharma"), true);
  assertEquals(namesMatch("Venkatesh Iyer", "Venkatesh", "Iyer-Subramanian"), false);
  assertEquals(namesMatch("José Pérez", "JOSE", "PEREZ"), true);
  assertEquals(namesMatch("Ramesh Sharma", "Suresh", "Sharma"), false);
  assertEquals(namesMatch(null, "A", "B"), false);
});

Deno.test("the ID's address matches by ZIP and house number", () => {
  assertEquals(addressMatches("1820 W Northgate Dr, Apt 214", "75062", { line1: "1820 WEST NORTHGATE DRIVE", postal_code: "75062-1234" }), true);
  assertEquals(addressMatches("1820 W Northgate Dr", "75062", { line1: "1821 W Northgate Dr", postal_code: "75062" }), false);
  assertEquals(addressMatches("1820 W Northgate Dr", "75062", { line1: "1820 W Northgate Dr", postal_code: "75038" }), false);
  assertEquals(addressMatches("1820 W Northgate Dr", "75062", null), false);
});

Deno.test("age from the date of birth on the ID", () => {
  const today = new Date(Date.UTC(2026, 11, 1));
  assertEquals(ageFrom({ year: 1979, month: 3, day: 14 }, today), 47);
  assertEquals(ageFrom({ year: 2008, month: 12, day: 2 }, today), 17);
  assertEquals(ageFrom({ year: 2008, month: 12, day: 1 }, today), 18);
  assertEquals(ageFrom(null, today), null);
});
