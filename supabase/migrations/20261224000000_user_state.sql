-- Small per-account records that used to live only on the phone: the
-- daily remedy days and night check-ins, and the Today ritual log (japa,
-- diya, vidhi). Kept here so they survive a new phone, a reinstall and
-- signing out and back in. One row per account and kind; the app merges
-- the phone's copy with this one day by day.

create table if not exists public.user_state (
    user_id uuid not null default auth.uid()
        references auth.users (id) on delete cascade,
    kind text not null check (kind in ('daily_loop', 'sadhana')),
    state jsonb not null check (
        jsonb_typeof(state) = 'object' and pg_column_size(state) < 65536
    ),
    updated_at timestamptz not null default now(),
    primary key (user_id, kind)
);

alter table public.user_state enable row level security;
revoke all on public.user_state from anon;
grant select, insert, update, delete on public.user_state to authenticated;

drop policy if exists "Users read their own state" on public.user_state;
create policy "Users read their own state"
    on public.user_state for select to authenticated
    using ((select auth.uid()) = user_id);

-- Email accounts only, like the angan and daily games.
drop policy if exists "Users save their own state" on public.user_state;
create policy "Users save their own state"
    on public.user_state for insert to authenticated
    with check (
        (select auth.uid()) = user_id and (select public.is_full_account())
    );

drop policy if exists "Users update their own state" on public.user_state;
create policy "Users update their own state"
    on public.user_state for update to authenticated
    using ((select auth.uid()) = user_id)
    with check (
        (select auth.uid()) = user_id and (select public.is_full_account())
    );

drop policy if exists "Users delete their own state" on public.user_state;
create policy "Users delete their own state"
    on public.user_state for delete to authenticated
    using ((select auth.uid()) = user_id);
