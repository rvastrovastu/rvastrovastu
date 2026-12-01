// deno test --allow-env supabase/tests/notify_test.ts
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
