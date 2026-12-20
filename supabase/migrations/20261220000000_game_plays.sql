-- Daily games (Dec 2026): Tara Path results, so an email account's streak
-- follows it to a new phone. One row per account, game and day.
-- Practice puzzles are never saved. Later: family, city and mandir
-- leaderboards read from here.

create table if not exists public.game_plays (
    user_id uuid not null default auth.uid()
        references auth.users (id) on delete cascade,
    game text not null check (game in ('tara_path')),
    day date not null,
    seconds integer not null check (seconds between 1 and 86400),
    hints integer not null default 0 check (hints between 0 and 100),
    created_at timestamptz not null default now(),
    primary key (user_id, game, day)
);

alter table public.game_plays enable row level security;
revoke all on public.game_plays from anon;
grant select, insert on public.game_plays to authenticated;
-- A saved time can't be changed or removed by the player.
revoke update, delete, truncate on public.game_plays from authenticated;

drop policy if exists "Players read their own plays" on public.game_plays;
create policy "Players read their own plays"
    on public.game_plays for select to authenticated
    using ((select auth.uid()) = user_id);

-- Only today's puzzle (a day either side for time zones), so a streak
-- can't be filled in afterwards. Email accounts only, like plan sync.
drop policy if exists "Players save today's play" on public.game_plays;
create policy "Players save today's play"
    on public.game_plays for insert to authenticated
    with check (
        (select auth.uid()) = user_id
        and day between current_date - 1 and current_date + 1
        and (select public.is_full_account())
    );
