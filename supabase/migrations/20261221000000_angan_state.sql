-- Tulsi Angan (Dec 2026): the plant, its days of sadhana, cards, decorations
-- and visitors, so an email account's angan follows it to a new phone.
-- One row per account; the app merges it with the phone's copy.

create table if not exists public.angan_state (
    user_id uuid primary key default auth.uid()
        references auth.users (id) on delete cascade,
    state jsonb not null check (
        jsonb_typeof(state) = 'object' and pg_column_size(state) < 65536
    ),
    updated_at timestamptz not null default now()
);

alter table public.angan_state enable row level security;
revoke all on public.angan_state from anon;
grant select, insert, update, delete on public.angan_state to authenticated;

drop policy if exists "Users read their own angan" on public.angan_state;
create policy "Users read their own angan"
    on public.angan_state for select to authenticated
    using ((select auth.uid()) = user_id);

-- Email accounts only, like plan sync and daily games.
drop policy if exists "Users save their own angan" on public.angan_state;
create policy "Users save their own angan"
    on public.angan_state for insert to authenticated
    with check (
        (select auth.uid()) = user_id and (select public.is_full_account())
    );

drop policy if exists "Users update their own angan" on public.angan_state;
create policy "Users update their own angan"
    on public.angan_state for update to authenticated
    using ((select auth.uid()) = user_id)
    with check (
        (select auth.uid()) = user_id and (select public.is_full_account())
    );

drop policy if exists "Users delete their own angan" on public.angan_state;
create policy "Users delete their own angan"
    on public.angan_state for delete to authenticated
    using ((select auth.uid()) = user_id);
