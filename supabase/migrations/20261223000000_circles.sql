-- ============================================
-- CIRCLES: FAMILY AND FRIENDS (Dec 2026)
-- ============================================
--
-- A circle is a small group (a Parivaar, a Mandali or a Circle) that sees
-- each other's Tara Path times, weekly points and Tulsi Angan, sends
-- blessings and nudges, and can compare charts one to one.
--
-- What members see of each other: the name they chose for the circle,
-- their plant, Tara Path times and points, and their Tulsi Angan (without
-- the areas of life they picked). Never birth details. A chart comparison
-- shares only the Moon sign and nakshatra (two numbers), and only with the
-- one person it was shared with.
--
-- Everything goes through the functions below (security definer), which
-- check membership; members can read their circles' rows directly. Email
-- accounts only (public.is_full_account()), like plan sync.

create table if not exists public.circles (
    id uuid primary key default gen_random_uuid(),
    name text not null check (char_length(btrim(name)) between 1 and 40),
    kind text not null default 'circle'
        check (kind in ('parivaar', 'mandali', 'circle')),
    owner uuid not null references auth.users (id) on delete cascade,
    invite_code text not null unique
        check (invite_code ~ '^[A-Z2-9]{6}$'),
    created_at timestamptz not null default now()
);

create table if not exists public.circle_members (
    circle_id uuid not null references public.circles (id) on delete cascade,
    user_id uuid not null references auth.users (id) on delete cascade,
    display_name text not null
        check (char_length(btrim(display_name)) between 1 and 30),
    -- Kept off the leaderboards (still in the circle).
    hidden boolean not null default false,
    joined_at timestamptz not null default now(),
    primary key (circle_id, user_id)
);

create index if not exists circle_members_user on public.circle_members (user_id);

create table if not exists public.circle_blessings (
    from_user uuid not null references auth.users (id) on delete cascade,
    to_user uuid not null references auth.users (id) on delete cascade,
    day date not null,
    from_name text not null,
    created_at timestamptz not null default now(),
    primary key (from_user, to_user, day),
    check (from_user <> to_user)
);

create index if not exists circle_blessings_to on public.circle_blessings (to_user, day);

create table if not exists public.circle_nudges (
    from_user uuid not null references auth.users (id) on delete cascade,
    to_user uuid not null references auth.users (id) on delete cascade,
    day date not null,
    from_name text not null,
    created_at timestamptz not null default now(),
    primary key (from_user, to_user, day),
    check (from_user <> to_user)
);

create index if not exists circle_nudges_to on public.circle_nudges (to_user, day);

-- One person's Moon sign (0 = Aries … 11 = Pisces) and nakshatra
-- (0 = Ashwini … 26 = Revati), shared with one other person.
create table if not exists public.chart_shares (
    owner uuid not null references auth.users (id) on delete cascade,
    viewer uuid not null references auth.users (id) on delete cascade,
    owner_name text not null,
    moon_rashi smallint not null check (moon_rashi between 0 and 11),
    nakshatra smallint not null check (nakshatra between 0 and 26),
    created_at timestamptz not null default now(),
    primary key (owner, viewer),
    check (owner <> viewer)
);

create index if not exists chart_shares_viewer on public.chart_shares (viewer);

alter table public.circles enable row level security;
alter table public.circle_members enable row level security;
alter table public.circle_blessings enable row level security;
alter table public.circle_nudges enable row level security;
alter table public.chart_shares enable row level security;

revoke all on public.circles, public.circle_members, public.circle_blessings,
    public.circle_nudges, public.chart_shares from anon, authenticated;
grant select on public.circles, public.circle_members, public.circle_blessings,
    public.circle_nudges, public.chart_shares to authenticated;

-- Is the signed-in user in this circle? (security definer: no recursion
-- through circle_members' own policy.)
create or replace function public.in_circle(c uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.circle_members
        where circle_id = c and user_id = auth.uid()
    );
$$;

-- Do the signed-in user and [other] share a circle?
create or replace function public.shares_circle(other uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1
        from public.circle_members a
        join public.circle_members b on b.circle_id = a.circle_id
        where a.user_id = auth.uid() and b.user_id = other
    );
$$;

revoke all on function public.in_circle(uuid), public.shares_circle(uuid)
    from public, anon;
grant execute on function public.in_circle(uuid), public.shares_circle(uuid)
    to authenticated;

drop policy if exists "Members read their circles" on public.circles;
create policy "Members read their circles" on public.circles
    for select to authenticated
    using ((select public.in_circle(id)));

drop policy if exists "Members read their circles' members" on public.circle_members;
create policy "Members read their circles' members" on public.circle_members
    for select to authenticated
    using ((select public.in_circle(circle_id)));

drop policy if exists "People read their blessings" on public.circle_blessings;
create policy "People read their blessings" on public.circle_blessings
    for select to authenticated
    using ((select auth.uid()) in (from_user, to_user));

drop policy if exists "People read their nudges" on public.circle_nudges;
create policy "People read their nudges" on public.circle_nudges
    for select to authenticated
    using ((select auth.uid()) in (from_user, to_user));

drop policy if exists "People read shares with them" on public.chart_shares;
create policy "People read shares with them" on public.chart_shares
    for select to authenticated
    using ((select auth.uid()) in (owner, viewer));

-- ---------- Creating, joining and leaving ----------

create or replace function public.create_circle(
    circle_name text, circle_kind text, my_name text)
returns public.circles
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    me uuid := auth.uid();
    code text;
    made public.circles;
    alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
begin
    if me is null or not public.is_full_account() then
        raise exception 'account_needed' using errcode = '42501';
    end if;
    if (select count(*) from public.circle_members where user_id = me) >= 20 then
        raise exception 'too_many_circles' using errcode = '54000';
    end if;
    loop
        code := '';
        for i in 1..6 loop
            code := code || substr(alphabet, 1 + floor(random() * 32)::int, 1);
        end loop;
        exit when not exists (select 1 from public.circles where invite_code = code);
    end loop;
    insert into public.circles (name, kind, owner, invite_code)
        values (btrim(circle_name), circle_kind, me, code)
        returning * into made;
    insert into public.circle_members (circle_id, user_id, display_name)
        values (made.id, me, btrim(my_name));
    return made;
end;
$$;

create or replace function public.join_circle(code text, my_name text)
returns public.circles
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    me uuid := auth.uid();
    found public.circles;
begin
    if me is null or not public.is_full_account() then
        raise exception 'account_needed' using errcode = '42501';
    end if;
    select * into found from public.circles
        where invite_code = upper(btrim(code));
    if found.id is null then
        raise exception 'no_such_circle' using errcode = 'P0002';
    end if;
    if exists (select 1 from public.circle_members
               where circle_id = found.id and user_id = me) then
        return found;
    end if;
    if (select count(*) from public.circle_members where circle_id = found.id) >= 50 then
        raise exception 'circle_full' using errcode = '54000';
    end if;
    if (select count(*) from public.circle_members where user_id = me) >= 20 then
        raise exception 'too_many_circles' using errcode = '54000';
    end if;
    insert into public.circle_members (circle_id, user_id, display_name)
        values (found.id, me, btrim(my_name));
    return found;
end;
$$;

-- Leave a circle; the owner leaving closes it for everyone.
create or replace function public.leave_circle(c uuid)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
    if exists (select 1 from public.circles where id = c and owner = auth.uid()) then
        delete from public.circles where id = c;
    else
        delete from public.circle_members where circle_id = c and user_id = auth.uid();
    end if;
end;
$$;

-- The owner removes someone.
create or replace function public.remove_circle_member(c uuid, member uuid)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
    if not exists (select 1 from public.circles where id = c and owner = auth.uid()) then
        raise exception 'not_owner' using errcode = '42501';
    end if;
    if member = auth.uid() then
        raise exception 'owner_stays' using errcode = '22023';
    end if;
    delete from public.circle_members where circle_id = c and user_id = member;
end;
$$;

-- Keep me off (or put me back on) every leaderboard.
create or replace function public.set_circles_hidden(hide boolean)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
    update public.circle_members set hidden = hide where user_id = auth.uid();
$$;

-- ---------- Leaderboards ----------

-- One day's Tara Path in a circle: fastest first, 10 seconds per hint, a
-- tie to whoever finished first. Hidden members show only to themselves.
create or replace function public.circle_day_board(c uuid, on_day date)
returns table (
    user_id uuid, display_name text, seconds integer, hints integer,
    score integer, finished_at timestamptz, is_me boolean)
language sql
stable
security definer
set search_path = ''
as $$
    select m.user_id, m.display_name, p.seconds, p.hints,
           p.seconds + 10 * p.hints, p.created_at, m.user_id = auth.uid()
    from public.circle_members m
    join public.game_plays p
        on p.user_id = m.user_id and p.game = 'tara_path' and p.day = on_day
    where m.circle_id = c
      and public.in_circle(c)
      and (not m.hidden or m.user_id = auth.uid())
    order by p.seconds + 10 * p.hints, p.created_at;
$$;

-- A week's points (week_start and the 6 days after it):
--   +10 a finished Tara Path, +5 a Purna day in Tulsi Angan,
--   +5 / +3 / +2 fastest of the day (when 3 or more played),
--   +15 for all 7 days. Ties: more Purna days, then less total time.
create or replace function public.circle_week_board(c uuid, week_start date)
returns table (
    user_id uuid, display_name text, played_days integer, purna_days integer,
    podium_points integer, points integer, total_seconds integer, is_me boolean)
language sql
stable
security definer
set search_path = ''
as $$
    with members as (
        select m.user_id, m.display_name
        from public.circle_members m
        where m.circle_id = c
          and public.in_circle(c)
          and (not m.hidden or m.user_id = auth.uid())
    ),
    days as (
        select (week_start + g)::date as day from generate_series(0, 6) g
    ),
    plays as (
        select p.user_id, p.day, p.seconds + 10 * p.hints as score, p.created_at
        from public.game_plays p
        join members m on m.user_id = p.user_id
        where p.game = 'tara_path' and p.day between week_start and week_start + 6
    ),
    ranked as (
        select user_id, day,
               rank() over (partition by day order by score, created_at) as place,
               count(*) over (partition by day) as players
        from plays
    ),
    podium as (
        select user_id, sum(case
                   when players < 3 then 0
                   when place = 1 then 5
                   when place = 2 then 3
                   when place = 3 then 2
                   else 0 end)::int as pts
        from ranked group by user_id
    ),
    purna as (
        select m.user_id, count(*)::int as n
        from members m
        join public.angan_state a on a.user_id = m.user_id
        cross join days d
        where coalesce(
            (a.state -> 'days' ->> to_char(d.day, 'YYYY-MM-DD'))::int, 0) & 7 = 7
        group by m.user_id
    ),
    played as (
        select user_id, count(*)::int as n, sum(score)::int as secs
        from plays group by user_id
    )
    select m.user_id, m.display_name,
           coalesce(pl.n, 0), coalesce(pu.n, 0), coalesce(po.pts, 0),
           10 * coalesce(pl.n, 0) + 5 * coalesce(pu.n, 0) + coalesce(po.pts, 0)
               + case when coalesce(pl.n, 0) = 7 then 15 else 0 end,
           coalesce(pl.secs, 0),
           m.user_id = auth.uid()
    from members m
    left join played pl on pl.user_id = m.user_id
    left join purna pu on pu.user_id = m.user_id
    left join podium po on po.user_id = m.user_id
    order by 6 desc, 4 desc, 7 asc, 2;
$$;

-- ---------- Visiting, blessings and nudges ----------

-- A circle friend's Tulsi Angan, without the areas of life they picked.
create or replace function public.friend_angan(friend uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
    select a.state - 'focus'
    from public.angan_state a
    where a.user_id = friend and public.shares_circle(friend);
$$;

-- One blessing per friend per day. Returns false if already sent.
create or replace function public.bless_friend(friend uuid, on_day date)
returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    my_name text;
begin
    if not public.shares_circle(friend) or friend = auth.uid() then
        raise exception 'not_in_circle' using errcode = '42501';
    end if;
    if on_day not between current_date - 1 and current_date + 1 then
        raise exception 'bad_day' using errcode = '22023';
    end if;
    select display_name into my_name from public.circle_members
        where user_id = auth.uid() order by joined_at limit 1;
    insert into public.circle_blessings (from_user, to_user, day, from_name)
        values (auth.uid(), friend, on_day, my_name)
        on conflict do nothing;
    return found;
end;
$$;

-- One nudge per friend per day, only while they haven't played.
create or replace function public.nudge_friend(friend uuid, on_day date)
returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    my_name text;
begin
    if not public.shares_circle(friend) or friend = auth.uid() then
        raise exception 'not_in_circle' using errcode = '42501';
    end if;
    if on_day not between current_date - 1 and current_date + 1 then
        raise exception 'bad_day' using errcode = '22023';
    end if;
    if exists (select 1 from public.game_plays
               where user_id = friend and game = 'tara_path' and day = on_day) then
        return false;
    end if;
    select display_name into my_name from public.circle_members
        where user_id = auth.uid() order by joined_at limit 1;
    insert into public.circle_nudges (from_user, to_user, day, from_name)
        values (auth.uid(), friend, on_day, my_name)
        on conflict do nothing;
    return found;
end;
$$;

-- ---------- Comparing charts ----------

-- Share my Moon sign and nakshatra with one circle friend (asking to
-- compare, or saying yes). Sharing again updates it.
create or replace function public.share_chart(
    friend uuid, rashi integer, nak integer)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    my_name text;
begin
    if not public.shares_circle(friend) or friend = auth.uid() then
        raise exception 'not_in_circle' using errcode = '42501';
    end if;
    select display_name into my_name from public.circle_members
        where user_id = auth.uid() order by joined_at limit 1;
    insert into public.chart_shares (owner, viewer, owner_name, moon_rashi, nakshatra)
        values (auth.uid(), friend, my_name, rashi, nak)
        on conflict (owner, viewer) do update
            set moon_rashi = excluded.moon_rashi,
                nakshatra = excluded.nakshatra,
                owner_name = excluded.owner_name;
end;
$$;

-- Stop sharing my chart with someone.
create or replace function public.unshare_chart(friend uuid)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
    delete from public.chart_shares where owner = auth.uid() and viewer = friend;
$$;

revoke all on function
    public.create_circle(text, text, text),
    public.join_circle(text, text),
    public.leave_circle(uuid),
    public.remove_circle_member(uuid, uuid),
    public.set_circles_hidden(boolean),
    public.circle_day_board(uuid, date),
    public.circle_week_board(uuid, date),
    public.friend_angan(uuid),
    public.bless_friend(uuid, date),
    public.nudge_friend(uuid, date),
    public.share_chart(uuid, integer, integer),
    public.unshare_chart(uuid)
    from public, anon;
grant execute on function
    public.create_circle(text, text, text),
    public.join_circle(text, text),
    public.leave_circle(uuid),
    public.remove_circle_member(uuid, uuid),
    public.set_circles_hidden(boolean),
    public.circle_day_board(uuid, date),
    public.circle_week_board(uuid, date),
    public.friend_angan(uuid),
    public.bless_friend(uuid, date),
    public.nudge_friend(uuid, date),
    public.share_chart(uuid, integer, integer),
    public.unshare_chart(uuid)
    to authenticated;
