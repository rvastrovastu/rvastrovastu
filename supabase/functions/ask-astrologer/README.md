# AI astrologer: one-time setup

The app never holds an AI key. It calls this Supabase edge function, which
holds the keys, checks the allowance and asks Claude (Anthropic) first.
Any other provider with a key set (OpenAI, Groq, Gemini, OpenRouter) is
tried next if Claude does not answer.

1. **Claude key:** sign in at https://console.anthropic.com, add a payment
   method under Billing, then API Keys > Create Key. Copy it (starts with
   `sk-ant-`). Claude Haiku costs well under a tenth of a cent per answer.
2. **RevenueCat secret key** (so Premium users get their daily questions):
   RevenueCat > Project settings > API keys > Secret API keys > + New.
3. Install the Supabase CLI (`brew install supabase/tap/supabase`), then
   from the project folder:

   ```
   supabase login
   supabase link --project-ref niajpfaxjtgtuqdkekzn
   supabase db push
   supabase secrets set ANTHROPIC_API_KEY=sk-ant-... REVENUECAT_SECRET_KEY=sk_...
   supabase functions deploy ask-astrologer
   ```

   `db push` creates the `ai_questions` usage table. Anonymous sign-ins must
   be on (Supabase > Authentication > Sign In / Providers > Allow anonymous
   sign-ins), since guests ask as anonymous users.
4. Check it: Supabase > Edge Functions > ask-astrologer > Logs. A line
   starting `claude` shows Claude's own error, such as a wrong key (401) or
   no credit (400).

Optional settings (also with `supabase secrets set`):

| Secret | Default | Meaning |
| --- | --- | --- |
| `AI_FREE_PER_DAY` | 1 | Free questions per day (UTC) |
| `AI_FREE_FOLLOW_UPS` | 2 | Free follow-ups on each answer |
| `AI_FOLLOW_UP_MINUTES` | 60 | How long follow-ups stay free |
| `AI_PREMIUM_PER_DAY` | 30 | Fair-use cap for Premium per day |
| `AI_PACK_PRODUCT` | rv_ai_questions_10 | RevenueCat consumable for question packs |
| `AI_PACK_SIZE` | 10 | Questions in one pack |
| `ANTHROPIC_MODEL` | claude-haiku-5-5 | Claude model; `claude-sonnet-5-5` for richer answers |
| `AI_ORDER` | claude,openai,groq,gemini,openrouter | Order the providers are tried in |
| `GROQ_MODEL` | llama-3.3-70b-versatile | Groq model |
| `GEMINI_MODEL` | gemini-2.5-flash | Gemini model |

Question packs: create a consumable in App Store Connect and Google Play
with the id `rv_ai_questions_10` and add it to RevenueCat (no entitlement
needed). Free users see a "Get 10 questions" button once today's free
question is used.

Guides: the app sends `guide` (`disha`, `shagun` or `aashiyana`); each
gets its own focus and manner in the instructions. Follow-ups carry the
`threadId` of the answer they follow and are free (up to
`AI_FREE_FOLLOW_UPS`, within `AI_FOLLOW_UP_MINUTES`). An answer the guide
can't give (off-topic, missing data) isn't counted, up to 3 a day. The function counts packs from RevenueCat's purchase
history, so the app needs nothing else; refunded packs are not counted.

What is sent to the AI: the chart summary the app computes (Lagna,
planets, dasha, current transits) and the question, never the user's
name, birthplace or birth time. The usage table stores only the time,
the model, the question's length and a random thread id that links a
follow-up to its question.
