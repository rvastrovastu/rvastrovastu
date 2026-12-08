-- The family's own time zone on each booking, so messages about an online
-- pooja or consultation give the time where the family is (IST in India,
-- their US zone in the US). Poojas at a place keep the pandit's local time.

alter table public.pandit_bookings
    add column if not exists family_time_zone text
        check (family_time_zone is null or char_length(family_time_zone) <= 64);

drop function if exists public.create_pandit_booking(
    uuid, timestamptz, text, text, text, text, text, text, text[], text, text, jsonb, boolean);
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
    p_ship_prasad boolean default false,
    p_family_zone text default null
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
    v_direct boolean;
    v_address text := nullif(btrim(coalesce(p_address, '')), '');
    v_zip text := nullif(btrim(coalesce(p_zip, '')), '');
    v_sankalp jsonb;
    -- Only a real time zone name is kept (messages are written in it).
    v_family_zone text := (select z.name from pg_catalog.pg_timezone_names z
                           where z.name = btrim(coalesce(p_family_zone, ''))
                           limit 1);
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
    select * into p from public.pandits where id = s.pandit_id;
    if not found or not public.pandit_bookable(p.id) then
        raise exception 'pandit_unavailable' using errcode = 'P0002';
    end if;
    if p.user_id = (select auth.uid()) then
        raise exception 'own_booking' using errcode = '22023';
    end if;
    v_direct := p.country = 'IN';

    if v_mode = 'online' then
        if not p.offers_online
           or (s.online_price_cents is null and not s.price_on_request) then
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
        if (p.country = 'IN' and v_zip !~ '^[1-9][0-9]{5}$')
           or (p.country = 'US' and v_zip !~ '^[0-9]{5}$') then
            raise exception 'bad_postal_code' using errcode = '22023';
        end if;
    end if;
    if v_zip is not null and v_zip !~ '^[0-9]{5}$' and v_zip !~ '^[1-9][0-9]{5}$' then
        raise exception 'bad_postal_code' using errcode = '22023';
    end if;
    if v_price is null and not v_direct then
        raise exception 'price_required' using errcode = '22023';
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
        mode, sankalp, ship_prasad, currency, pay_direct, family_time_zone)
    values (
        (select auth.uid()), p.id, s.pooja, p_slot_start, slot_end,
        p_name, p_phone, nullif(p_email, ''), v_address, v_zip,
        nullif(p_notes, ''), coalesce(p_contact_pref, '{email}'),
        coalesce(p_repeat, 'none'), v_price,
        case when v_price is not null
             then round(v_price * cfg.commission_pct / 100.0)::int end,
        v_mode, v_sankalp, v_mode = 'online' and coalesce(p_ship_prasad, false),
        case when v_direct then 'inr' else 'usd' end, v_direct, v_family_zone)
    returning * into new_row;
    return new_row;
end;
$$;

revoke all on function public.create_pandit_booking(
    uuid, timestamptz, text, text, text, text, text, text, text[], text, text, jsonb, boolean, text)
    from public, anon;
grant execute on function public.create_pandit_booking(
    uuid, timestamptz, text, text, text, text, text, text, text[], text, text, jsonb, boolean, text)
    to authenticated;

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
        select * into p from public.pandits where id = b.pandit_id;
        continue when not found or not public.pandit_bookable(p.id);
        select * into s from public.pandit_services
            where pandit_id = p.id and pooja = b.pooja and active;
        continue when not found;
        if b.mode = 'online' then
            continue when not p.offers_online
                or (s.online_price_cents is null and not s.price_on_request);
            v_price := s.online_price_cents;
        else
            v_price := s.price_cents;
        end if;
        -- An Indian pandit quotes again when the price is on request.
        continue when v_price is null and p.country <> 'IN';
        begin
            insert into public.pandit_bookings (
                user_id, pandit_id, pooja, slot_start, slot_end, name, phone,
                email, address, zip, notes, contact_pref, repeat, series_id,
                price_cents, fee_cents, status, mode, sankalp, ship_prasad,
                currency, pay_direct, family_time_zone)
            values (
                b.user_id, b.pandit_id, b.pooja, next_start,
                next_start + make_interval(mins => s.duration_minutes),
                b.name, b.phone, b.email, b.address, b.zip, b.notes,
                b.contact_pref, b.repeat, b.series_id, v_price,
                case when v_price is not null
                     then round(v_price * cfg.commission_pct / 100.0)::int end,
                'due', b.mode, b.sankalp, b.ship_prasad,
                case when p.country = 'IN' then 'inr' else 'usd' end, p.country = 'IN',
                b.family_time_zone)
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

