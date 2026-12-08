-- ============================================
-- FAMILY DATES (iOS app "RV Vastu: Pandit & Pooja", also usable by Android)
-- ============================================
--
-- Shraddh, birthdays and anniversaries kept by tithi, and samskaras. The
-- phone keeps them first; an email account also keeps them here so they
-- follow the family to a new phone. Each row is one date as JSON (person,
-- kind, lunar month and tithi, or a plain date). A deleted date stays as a
-- small "deleted" row so another phone removes its copy instead of
-- uploading it again. Rows go with the account (on delete cascade).

create table if not exists public.family_dates (
    user_id uuid not null default auth.uid()
        references auth.users (id) on delete cascade,
    id text not null check (char_length(id) between 1 and 64),
    data jsonb not null default '{}'::jsonb
        check (pg_column_size(data) < 4096),
    updated_at timestamptz not null default now(),
    deleted boolean not null default false,
    primary key (user_id, id)
);

alter table public.family_dates enable row level security;
revoke all on public.family_dates from anon;
grant select, insert, update, delete on public.family_dates to authenticated;

-- public.is_full_account() comes from 20261123000000_vastu_plan_sync.sql:
-- email accounts only, since a guest's rows could never be reached again.

drop policy if exists "Owners read their family dates" on public.family_dates;
create policy "Owners read their family dates"
    on public.family_dates for select to authenticated
    using ((select auth.uid()) = user_id);

drop policy if exists "Owners add family dates" on public.family_dates;
create policy "Owners add family dates"
    on public.family_dates for insert to authenticated
    with check ((select auth.uid()) = user_id and public.is_full_account());

drop policy if exists "Owners change family dates" on public.family_dates;
create policy "Owners change family dates"
    on public.family_dates for update to authenticated
    using ((select auth.uid()) = user_id)
    with check ((select auth.uid()) = user_id and public.is_full_account());

drop policy if exists "Owners remove family dates" on public.family_dates;
create policy "Owners remove family dates"
    on public.family_dates for delete to authenticated
    using ((select auth.uid()) = user_id);
