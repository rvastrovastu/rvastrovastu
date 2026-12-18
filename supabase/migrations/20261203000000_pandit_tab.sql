-- Book a Pandit tab: online (video) poojas, sankalp names with gotra,
-- prasad shipping, "from" prices per pooja and the top pandits near you.

-- ---------- Pandits who also perform online ----------
alter table public.pandits
    add column if not exists offers_online boolean not null default false;
-- The meeting link (Zoom, Google Meet…) used for online poojas unless the
-- pandit gives another one when accepting.
alter table public.pandits
    add column if not exists video_link text
    check (video_link is null
           or (video_link ~ '^https://[^\s]+$' and char_length(video_link) <= 300));
grant update (offers_online, video_link) on public.pandits to authenticated;

-- A pooja is offered online when the pandit does online poojas and has
-- set an online price for it.
alter table public.pandit_services
    add column if not exists online_price_cents integer
    check (online_price_cents is null or online_price_cents between 1000 and 1000000);

-- ---------- Bookings: at home or online, sankalp, prasad ----------
alter table public.pandit_bookings
    add column if not exists mode text not null default 'home'
    check (mode in ('home', 'online'));
alter table public.pandit_bookings
    add column if not exists video_link text
    check (video_link is null
           or (video_link ~ '^https://[^\s]+$' and char_length(video_link) <= 300));
alter table public.pandit_bookings
    add column if not exists ship_prasad boolean not null default false;
-- Names (and gotra) the pandit takes in the sankalp.
alter table public.pandit_bookings
    add column if not exists sankalp jsonb not null default '[]'::jsonb
    check (jsonb_typeof(sankalp) = 'array'
           and jsonb_array_length(sankalp) <= 12
           and octet_length(sankalp::text) <= 4000);
-- Online poojas need no address, unless prasad is shipped.
alter table public.pandit_bookings alter column address drop not null;
alter table public.pandit_bookings alter column zip drop not null;
alter table public.pandit_bookings drop constraint if exists pandit_bookings_where;
alter table public.pandit_bookings add constraint pandit_bookings_where
    check (mode = 'online' or (address is not null and zip is not null));
alter table public.pandit_bookings drop constraint if exists pandit_bookings_prasad;
alter table public.pandit_bookings add constraint pandit_bookings_prasad
    check (not ship_prasad or (mode = 'online' and address is not null));

-- ---------- Gotra on birth profiles (for the sankalp) ----------
alter table public.birth_profiles
    add column if not exists gotra text
    check (gotra is null or char_length(gotra) <= 60);

-- ---------- What is on offer, at home near a ZIP or online ----------
-- One row per listed pandit and active pooja, with the price for the mode.
-- Internal: the public functions below choose the columns shown.
create or replace function public.pandit_offers(p_zip text, p_mode text)
returns table (
    pandit_id uuid,
    service_id uuid,
    pooja text,
    price_cents integer,
    duration_minutes integer,
    distance_miles numeric
)
language sql stable security definer set search_path = ''
as $$
    select p.id, s.id, s.pooja,
           case when p_mode = 'online' then s.online_price_cents else s.price_cents end,
           s.duration_minutes,
           case when here.lat is not null
                then round(public.miles_between(here.lat, here.lng, pz.lat, pz.lng)::numeric, 1)
           end
    from public.pandits p
    join public.pandit_services s on s.pandit_id = p.id and s.active
    left join public.zip_codes pz on pz.zip = p.zip
    left join (select z.lat, z.lng from public.zip_codes z where z.zip = p_zip) here on true
    where p.status = 'approved' and p.payouts_enabled
      and case
            when p_mode = 'online' then p.offers_online and s.online_price_cents is not null
            else here.lat is not null and pz.lat is not null
                 and public.miles_between(here.lat, here.lng, pz.lat, pz.lng)
                     <= p.service_radius_miles
          end;
$$;
revoke all on function public.pandit_offers(text, text) from public, anon, authenticated;

-- Search, now at home (default, as before) or online.
drop function if exists public.search_pandits(text, text, text);
create function public.search_pandits(
    p_zip text,
    p_pooja text,
    p_language text default null,
    p_mode text default 'home'
)
returns table (
    id uuid,
    display_name text,
    bio text,
    languages text[],
    traditions text[],
    years_experience integer,
    rating_avg numeric,
    rating_count integer,
    time_zone text,
    city text,
    state text,
    distance_miles numeric,
    service_id uuid,
    price_cents integer,
    duration_minutes integer,
    photo_path text,
    qualification text,
    specialities text[]
)
language sql stable security definer set search_path = ''
as $$
    select p.id, p.display_name, p.bio, p.languages, p.traditions,
           p.years_experience, p.rating_avg, p.rating_count, p.time_zone,
           pz.city, pz.state, o.distance_miles,
           o.service_id, o.price_cents, o.duration_minutes,
           p.photo_path, p.qualification, p.specialities
    from public.pandit_offers(p_zip, coalesce(p_mode, 'home')) o
    join public.pandits p on p.id = o.pandit_id
    left join public.zip_codes pz on pz.zip = p.zip
    where o.pooja = p_pooja
      and (p_language is null or p_language = any (p.languages))
    order by case when coalesce(p_mode, 'home') = 'online' then null else o.distance_miles end
                 nulls first,
             p.rating_avg desc nulls last, p.rating_count desc
    limit 50;
$$;
revoke all on function public.search_pandits(text, text, text, text) from public;
grant execute on function public.search_pandits(text, text, text, text) to anon, authenticated;

-- "From $151" on each pooja tile: the lowest price and how many pandits.
create or replace function public.pandit_pooja_prices(p_zip text, p_mode text default 'home')
returns table (pooja text, min_price_cents integer, pandit_count integer)
language sql stable security definer set search_path = ''
as $$
    select o.pooja, min(o.price_cents)::int, count(distinct o.pandit_id)::int
    from public.pandit_offers(p_zip, coalesce(p_mode, 'home')) o
    group by o.pooja;
$$;
revoke all on function public.pandit_pooja_prices(text, text) from public;
grant execute on function public.pandit_pooja_prices(text, text) to anon, authenticated;

-- "Top pandits near you" (or online): best rated first.
create or replace function public.top_pandits(p_zip text, p_mode text default 'home')
returns table (
    id uuid,
    display_name text,
    languages text[],
    years_experience integer,
    rating_avg numeric,
    rating_count integer,
    city text,
    state text,
    distance_miles numeric,
    photo_path text,
    from_price_cents integer,
    time_zone text
)
language sql stable security definer set search_path = ''
as $$
    select p.id, p.display_name, p.languages, p.years_experience,
           p.rating_avg, p.rating_count, pz.city, pz.state,
           min(o.distance_miles), p.photo_path, min(o.price_cents)::int, p.time_zone
    from public.pandit_offers(p_zip, coalesce(p_mode, 'home')) o
    join public.pandits p on p.id = o.pandit_id
    left join public.zip_codes pz on pz.zip = p.zip
    group by p.id, pz.city, pz.state
    order by p.rating_avg desc nulls last, p.rating_count desc, min(o.distance_miles) nulls last
    limit 10;
$$;
revoke all on function public.top_pandits(text, text) from public;
grant execute on function public.top_pandits(text, text) to anon, authenticated;

-- ---------- Creating a booking (now with mode, sankalp, prasad) ----------
drop function if exists public.create_pandit_booking(
    uuid, timestamptz, text, text, text, text, text, text, text[], text);
create function public.create_pandit_booking(
    p_service uuid,
    p_slot_start timestamptz,
    p_name text,
    p_phone text,
    p_email text,
    p_address text,
    p_zip text,
    p_notes text,
    p_contact_pref text[],
    p_repeat text,
    p_mode text default 'home',
    p_sankalp jsonb default '[]'::jsonb,
    p_ship_prasad boolean default false
)
returns public.pandit_bookings
language plpgsql security definer set search_path = ''
as $$
declare
    s public.pandit_services;
    p public.pandits;
    cfg public.pandit_settings;
    v_mode text := coalesce(p_mode, 'home');
    v_price integer;
    v_address text := nullif(btrim(coalesce(p_address, '')), '');
    v_zip text := nullif(btrim(coalesce(p_zip, '')), '');
    v_sankalp jsonb;
    local_start timestamp;
    local_end timestamp;
    slot_end timestamptz;
    new_row public.pandit_bookings;
begin
    if (select auth.uid()) is null then
        raise exception 'sign_in_required' using errcode = '28000';
    end if;
    if v_mode not in ('home', 'online') then
        raise exception 'bad_mode' using errcode = '22023';
    end if;
    select * into cfg from public.pandit_settings where id;
    select * into s from public.pandit_services where id = p_service and active;
    if not found then raise exception 'service_not_found' using errcode = 'P0002'; end if;
    select * into p from public.pandits where id = s.pandit_id
        and status = 'approved' and payouts_enabled;
    if not found then raise exception 'pandit_unavailable' using errcode = 'P0002'; end if;
    if p.user_id = (select auth.uid()) then
        raise exception 'own_booking' using errcode = '22023';
    end if;

    if v_mode = 'online' then
        if not p.offers_online or s.online_price_cents is null then
            raise exception 'not_offered_online' using errcode = '22023';
        end if;
        v_price := s.online_price_cents;
        if coalesce(p_ship_prasad, false) and v_address is null then
            raise exception 'address_required' using errcode = '22023';
        end if;
        if not coalesce(p_ship_prasad, false) then v_address := null; end if;
    else
        v_price := s.price_cents;
        if v_address is null or v_zip is null then
            raise exception 'address_required' using errcode = '22023';
        end if;
    end if;

    -- Sankalp: up to 12 names, each with an optional gotra and relation.
    if p_sankalp is not null and jsonb_typeof(p_sankalp) = 'array'
       and jsonb_array_length(p_sankalp) > 12 then
        raise exception 'too_many_names' using errcode = '22023';
    end if;
    select coalesce(jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
               'name', left(btrim(e ->> 'name'), 80),
               'gotra', nullif(left(btrim(coalesce(e ->> 'gotra', '')), 60), ''),
               'relation', nullif(left(btrim(coalesce(e ->> 'relation', '')), 40), '')))),
           '[]'::jsonb)
      into v_sankalp
      from jsonb_array_elements(case when jsonb_typeof(p_sankalp) = 'array'
                                     then p_sankalp else '[]'::jsonb end) e
     where jsonb_typeof(e) = 'object' and btrim(coalesce(e ->> 'name', '')) <> '';

    slot_end := p_slot_start + make_interval(mins => s.duration_minutes);
    if p_slot_start < now() + make_interval(hours => cfg.min_notice_hours)
       or p_slot_start > now() + make_interval(days => cfg.booking_days) then
        raise exception 'slot_out_of_range' using errcode = '22023';
    end if;

    -- Inside the pandit's hours, in their time zone, on one day.
    local_start := p_slot_start at time zone p.time_zone;
    local_end := slot_end at time zone p.time_zone;
    if local_start::date <> (local_end - interval '1 second')::date
       or exists (select 1 from public.pandit_days_off d
                  where d.pandit_id = p.id and d.day = local_start::date)
       or not exists (
            select 1 from public.pandit_hours h
            where h.pandit_id = p.id
              and h.weekday = extract(isodow from local_start)::int
              and h.start_minute <= extract(hour from local_start)::int * 60
                                    + extract(minute from local_start)::int
              and h.end_minute >= extract(hour from local_end)::int * 60
                                  + extract(minute from local_end)::int
                                  + case when local_end::time = '00:00' then 1440 else 0 end
       ) then
        raise exception 'slot_not_offered' using errcode = '22023';
    end if;

    insert into public.pandit_bookings (
        user_id, pandit_id, pooja, slot_start, slot_end, name, phone, email,
        address, zip, notes, contact_pref, repeat, price_cents, fee_cents,
        mode, sankalp, ship_prasad)
    values (
        (select auth.uid()), p.id, s.pooja, p_slot_start, slot_end,
        p_name, p_phone, nullif(p_email, ''), v_address, v_zip,
        nullif(p_notes, ''), coalesce(p_contact_pref, '{email}'),
        coalesce(p_repeat, 'none'), v_price,
        round(v_price * cfg.commission_pct / 100.0)::int,
        v_mode, v_sankalp, v_mode = 'online' and coalesce(p_ship_prasad, false))
    returning * into new_row;
    return new_row;
end;
$$;
revoke all on function public.create_pandit_booking(
    uuid, timestamptz, text, text, text, text, text, text, text[], text, text, jsonb, boolean)
    from public, anon;
grant execute on function public.create_pandit_booking(
    uuid, timestamptz, text, text, text, text, text, text, text[], text, text, jsonb, boolean)
    to authenticated;

-- ---------- The pandit's inbox shows the mode, sankalp and link ----------
drop function if exists public.pandit_inbox();
create function public.pandit_inbox()
returns table (
    id uuid,
    created_at timestamptz,
    pooja text,
    slot_start timestamptz,
    slot_end timestamptz,
    status text,
    respond_by timestamptz,
    name text,
    phone text,
    email text,
    address text,
    zip text,
    city text,
    notes text,
    repeat text,
    price_cents integer,
    fee_cents integer,
    refunded_cents integer,
    vidhi_step integer,
    issue_status text,
    mode text,
    sankalp jsonb,
    ship_prasad boolean,
    video_link text
)
language sql stable security definer set search_path = ''
as $$
    select b.id, b.created_at, b.pooja, b.slot_start, b.slot_end, b.status,
           b.respond_by,
           b.name,
           case when shown then b.phone end,
           case when shown then b.email end,
           case when shown then b.address end,
           b.zip, z.city, b.notes, b.repeat, b.price_cents, b.fee_cents,
           b.refunded_cents, b.vidhi_step, b.issue_status,
           b.mode, b.sankalp, b.ship_prasad, b.video_link
    from public.pandit_bookings b
    left join public.zip_codes z on z.zip = b.zip
    cross join lateral (select b.status in ('accepted', 'on_the_way',
        'in_progress', 'completed') as shown) v
    where b.pandit_id = (select public.my_pandit_id())
      and b.status not in ('pending_payment', 'due')
    order by b.slot_start desc
    limit 300;
$$;
revoke all on function public.pandit_inbox() from public, anon;
grant execute on function public.pandit_inbox() to authenticated;

-- The pandit changes the meeting link of an online booking they accepted.
create or replace function public.pandit_set_video_link(p_booking uuid, p_link text)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
    if p_link is null or p_link !~ '^https://[^\s]+$' or char_length(p_link) > 300 then
        raise exception 'bad_link' using errcode = '22023';
    end if;
    update public.pandit_bookings b set video_link = p_link
     where b.id = p_booking
       and b.pandit_id = (select public.my_pandit_id())
       and b.mode = 'online'
       and b.status in ('accepted', 'on_the_way', 'in_progress');
end;
$$;
revoke all on function public.pandit_set_video_link(uuid, text) from public, anon;
grant execute on function public.pandit_set_video_link(uuid, text) to authenticated;

-- ---------- Repeats keep the mode, sankalp and prasad ----------
create or replace function public.pandit_spawn_repeats()
returns setof public.pandit_bookings
language plpgsql security definer set search_path = ''
as $$
declare
    b public.pandit_bookings;
    cfg public.pandit_settings;
    next_start timestamptz;
    p public.pandits;
    s public.pandit_services;
    v_price integer;
    new_row public.pandit_bookings;
begin
    select * into cfg from public.pandit_settings where id;
    for b in
        select * from public.pandit_bookings
        where repeat <> 'none' and not repeat_spawned
          and status in ('completed', 'accepted', 'on_the_way', 'in_progress')
          and slot_start < now()
        for update skip locked
    loop
        update public.pandit_bookings set repeat_spawned = true where id = b.id;
        next_start := b.slot_start
            + case b.repeat when 'monthly' then interval '1 month' else interval '1 year' end;
        select * into p from public.pandits where id = b.pandit_id
            and status = 'approved' and payouts_enabled;
        continue when not found;
        select * into s from public.pandit_services
            where pandit_id = p.id and pooja = b.pooja and active;
        continue when not found;
        v_price := case when b.mode = 'online'
                        then case when p.offers_online then s.online_price_cents end
                        else s.price_cents end;
        continue when v_price is null;
        begin
            insert into public.pandit_bookings (
                user_id, pandit_id, pooja, slot_start, slot_end, name, phone,
                email, address, zip, notes, contact_pref, repeat, series_id,
                price_cents, fee_cents, status, mode, sankalp, ship_prasad)
            values (
                b.user_id, b.pandit_id, b.pooja, next_start,
                next_start + make_interval(mins => s.duration_minutes),
                b.name, b.phone, b.email, b.address, b.zip, b.notes,
                b.contact_pref, b.repeat, b.series_id, v_price,
                round(v_price * cfg.commission_pct / 100.0)::int, 'due',
                b.mode, b.sankalp, b.ship_prasad)
            returning * into new_row;
            return next new_row;
        exception when exclusion_violation then
            -- The pandit is busy then; the family books another time.
            null;
        end;
    end loop;
end;
$$;
revoke all on function public.pandit_spawn_repeats() from public, anon, authenticated;
grant execute on function public.pandit_spawn_repeats() to service_role;
