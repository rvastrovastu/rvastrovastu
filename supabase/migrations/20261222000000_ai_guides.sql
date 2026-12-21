-- ============================================
-- AI GUIDES: FREE FOLLOW-UPS
-- ============================================
--
-- The AI astrologer now speaks as three guides (Disha, Shagun, Aashiyana)
-- and gives one free question a day. Follow-ups on the same answer are
-- free for a short while: rows with follow_up = true are never counted
-- against the allowance. thread_id ties a follow-up to the question it
-- follows; it is a random id the app makes, not linked to anything else.

alter table public.ai_questions
    add column if not exists thread_id uuid,
    add column if not exists follow_up boolean not null default false;

create index if not exists ai_questions_thread
    on public.ai_questions (user_id, thread_id)
    where thread_id is not null;
