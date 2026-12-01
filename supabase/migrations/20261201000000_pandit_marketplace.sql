-- ============================================
-- BOOK A PANDIT (marketplace)
-- ============================================
--
-- Families find a verified pandit near their ZIP code, pick a pooja (or a
-- consultation) and a free slot, and send a request. Like a ride request:
--
--   pending_payment  family is on the Stripe page (card is only held)
--   requested        card hold placed; pandit has respond_hours to answer
--   accepted         pandit accepted; the hold is captured (charged)
--   on_the_way       pandit tapped "On my way"
--   in_progress      pooja started (live vidhi running)
--   completed        pandit finished; family can rate
--   declined/expired pandit said no / didn't answer: the hold is released
--   cancelled        cancelled by the family, the pandit or an admin
--   due              next date of a monthly / yearly booking, waiting for
--                    the family to pay so the request is sent
--
-- Money: Stripe Connect destination charges. The pandit's own Stripe
-- Express account receives the price minus the platform commission
-- (pandit_settings.commission_pct). All status changes that touch money
-- run in the pandit-* edge functions (service role); the app can't set
-- them itself.

create extension if not exists btree_gist with schema extensions;

-- ---------- Settings (one row) ----------
create table if not exists public.pandit_settings (
    id boolean primary key default true check (id),
    commission_pct numeric(5, 2) not null default 15
        check (commission_pct between 0 and 50),
    respond_hours integer not null default 12 check (respond_hours between 1 and 72),
    min_notice_hours integer not null default 24 check (min_notice_hours between 1 and 168),
    booking_days integer not null default 60 check (booking_days between 7 and 400),
    free_cancel_hours integer not null default 24 check (free_cancel_hours between 0 and 168)
);
insert into public.pandit_settings (id) values (true) on conflict do nothing;
alter table public.pandit_settings enable row level security;
drop policy if exists "Anyone reads pandit settings" on public.pandit_settings;
create policy "Anyone reads pandit settings" on public.pandit_settings
    for select to anon, authenticated using (true);
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.pandit_settings from anon, authenticated;
grant select on public.pandit_settings to anon, authenticated;
grant all on public.pandit_settings to service_role;

-- ---------- Admins ----------
create table if not exists public.app_admins (
    user_id uuid primary key references auth.users (id) on delete cascade,
    created_at timestamptz not null default now()
);
alter table public.app_admins enable row level security;
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.app_admins from anon, authenticated;
grant all on public.app_admins to service_role;

create or replace function public.is_app_admin()
returns boolean
language sql stable security definer set search_path = ''
as $$
    select exists (
        select 1 from public.app_admins a where a.user_id = (select auth.uid())
    );
$$;
revoke all on function public.is_app_admin() from public, anon;
grant execute on function public.is_app_admin() to authenticated;

-- ---------- Pandits ----------
create table if not exists public.pandits (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null unique default auth.uid()
        references auth.users (id) on delete cascade,
    created_at timestamptz not null default now(),
    display_name text not null check (char_length(display_name) between 2 and 80),
    bio text check (bio is null or char_length(bio) <= 1000),
    phone text not null check (char_length(phone) between 6 and 32),
    email text check (email is null or char_length(email) <= 254),
    contact_pref text[] not null default '{email,sms,whatsapp}'
        check (contact_pref <@ array['email', 'sms', 'whatsapp']),
    languages text[] not null default '{}' check (cardinality(languages) <= 12),
    traditions text[] not null default '{}' check (cardinality(traditions) <= 12),
    years_experience integer check (years_experience between 0 and 80),
    zip text not null check (zip ~ '^[0-9]{5}$'),
    service_radius_miles integer not null default 25
        check (service_radius_miles between 1 and 200),
    time_zone text not null default 'America/Chicago'
        check (char_length(time_zone) between 3 and 64),
    status text not null default 'pending'
        check (status in ('pending', 'approved', 'suspended')),
    admin_note text,
    stripe_account_id text,
    payouts_enabled boolean not null default false,
    rating_avg numeric(3, 2),
    rating_count integer not null default 0
);
alter table public.pandits enable row level security;

drop policy if exists "Pandits sign up" on public.pandits;
create policy "Pandits sign up" on public.pandits for insert to authenticated
    with check (
        (select auth.uid()) = user_id
        and status = 'pending'
        and stripe_account_id is null
        and payouts_enabled = false
        and rating_count = 0
        and rating_avg is null
        and admin_note is null
        -- Real accounts only, not guest sessions.
        and (select public.is_full_account())
    );
drop policy if exists "Pandits read their own profile" on public.pandits;
create policy "Pandits read their own profile" on public.pandits for select
    to authenticated using ((select auth.uid()) = user_id or (select public.is_app_admin()));
drop policy if exists "Pandits edit their own profile" on public.pandits;
create policy "Pandits edit their own profile" on public.pandits for update
    to authenticated using ((select auth.uid()) = user_id)
    with check ((select auth.uid()) = user_id);

-- Drop Supabase's default grants; only what follows applies.
revoke all on public.pandits from anon, authenticated;
grant select, insert on public.pandits to authenticated;
-- Only these columns; status, payouts and ratings are set by the server.
grant update (display_name, bio, phone, email, contact_pref, languages,
    traditions, years_experience, zip, service_radius_miles, time_zone)
    on public.pandits to authenticated;
grant all on public.pandits to service_role;

-- The signed-in user's pandit id, if they are a pandit.
create or replace function public.my_pandit_id()
returns uuid
language sql stable security definer set search_path = ''
as $$
    select p.id from public.pandits p where p.user_id = (select auth.uid());
$$;
revoke all on function public.my_pandit_id() from public, anon;
grant execute on function public.my_pandit_id() to authenticated;

-- Whether a pandit is approved, readable by anyone (their profile row
-- itself stays private).
create or replace function public.pandit_is_listed(p_pandit uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select exists (select 1 from public.pandits p
                   where p.id = p_pandit and p.status = 'approved');
$$;
revoke all on function public.pandit_is_listed(uuid) from public;
grant execute on function public.pandit_is_listed(uuid) to anon, authenticated;

-- ---------- Services (poojas offered, with price) ----------
create table if not exists public.pandit_services (
    id uuid primary key default gen_random_uuid(),
    pandit_id uuid not null references public.pandits (id) on delete cascade,
    pooja text not null check (pooja ~ '^[a-zA-Z]{2,40}$'),
    price_cents integer not null check (price_cents between 1000 and 1000000),
    duration_minutes integer not null check (duration_minutes between 30 and 600),
    active boolean not null default true,
    unique (pandit_id, pooja)
);
alter table public.pandit_services enable row level security;
drop policy if exists "Anyone reads services of approved pandits" on public.pandit_services;
create policy "Anyone reads services of approved pandits" on public.pandit_services
    for select to anon, authenticated using (
        pandit_id = (select public.my_pandit_id())
        or (select public.pandit_is_listed(pandit_id))
    );
drop policy if exists "Pandits manage their services" on public.pandit_services;
create policy "Pandits manage their services" on public.pandit_services
    for all to authenticated
    using (pandit_id = (select public.my_pandit_id()))
    with check (pandit_id = (select public.my_pandit_id()));
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.pandit_services from anon, authenticated;
grant select on public.pandit_services to anon, authenticated;
grant insert, update, delete on public.pandit_services to authenticated;
grant all on public.pandit_services to service_role;

-- ---------- Weekly hours and days off ----------
-- weekday: 1 = Monday … 7 = Sunday; minutes from local midnight in the
-- pandit's time zone.
create table if not exists public.pandit_hours (
    id uuid primary key default gen_random_uuid(),
    pandit_id uuid not null references public.pandits (id) on delete cascade,
    weekday integer not null check (weekday between 1 and 7),
    start_minute integer not null check (start_minute between 0 and 1439),
    end_minute integer not null check (end_minute between 1 and 1440),
    check (end_minute > start_minute)
);
create index if not exists pandit_hours_pandit on public.pandit_hours (pandit_id);

create table if not exists public.pandit_days_off (
    pandit_id uuid not null references public.pandits (id) on delete cascade,
    day date not null,
    primary key (pandit_id, day)
);

alter table public.pandit_hours enable row level security;
alter table public.pandit_days_off enable row level security;
drop policy if exists "Anyone reads hours of approved pandits" on public.pandit_hours;
create policy "Anyone reads hours of approved pandits" on public.pandit_hours
    for select to anon, authenticated using (
        pandit_id = (select public.my_pandit_id())
        or (select public.pandit_is_listed(pandit_id))
    );
drop policy if exists "Pandits manage their hours" on public.pandit_hours;
create policy "Pandits manage their hours" on public.pandit_hours
    for all to authenticated
    using (pandit_id = (select public.my_pandit_id()))
    with check (pandit_id = (select public.my_pandit_id()));
drop policy if exists "Anyone reads days off of approved pandits" on public.pandit_days_off;
create policy "Anyone reads days off of approved pandits" on public.pandit_days_off
    for select to anon, authenticated using (
        pandit_id = (select public.my_pandit_id())
        or (select public.pandit_is_listed(pandit_id))
    );
drop policy if exists "Pandits manage their days off" on public.pandit_days_off;
create policy "Pandits manage their days off" on public.pandit_days_off
    for all to authenticated
    using (pandit_id = (select public.my_pandit_id()))
    with check (pandit_id = (select public.my_pandit_id()));
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.pandit_hours, public.pandit_days_off from anon, authenticated;
grant select on public.pandit_hours, public.pandit_days_off to anon, authenticated;
grant insert, update, delete on public.pandit_hours, public.pandit_days_off to authenticated;
grant all on public.pandit_hours, public.pandit_days_off to service_role;

-- ---------- Bookings ----------
create table if not exists public.pandit_bookings (
    id uuid primary key default gen_random_uuid(),
    created_at timestamptz not null default now(),
    user_id uuid not null references auth.users (id) on delete cascade,
    pandit_id uuid not null references public.pandits (id) on delete restrict,
    pooja text not null,
    slot_start timestamptz not null,
    slot_end timestamptz not null,
    check (slot_end > slot_start),
    name text not null check (char_length(name) between 1 and 120),
    phone text not null check (char_length(phone) between 6 and 32),
    email text check (email is null or char_length(email) <= 254),
    address text not null check (char_length(address) between 5 and 300),
    zip text not null check (zip ~ '^[0-9]{5}$'),
    notes text check (notes is null or char_length(notes) <= 1000),
    contact_pref text[] not null default '{email}'
        check (contact_pref <@ array['email', 'sms', 'whatsapp']),
    repeat text not null default 'none' check (repeat in ('none', 'monthly', 'yearly')),
    series_id uuid not null default gen_random_uuid(),
    repeat_spawned boolean not null default false,
    price_cents integer not null check (price_cents > 0),
    fee_cents integer not null check (fee_cents >= 0),
    currency text not null default 'usd' check (currency = 'usd'),
    status text not null default 'pending_payment' check (status in (
        'due', 'pending_payment', 'requested', 'accepted', 'on_the_way',
        'in_progress', 'completed', 'declined', 'expired', 'cancelled')),
    respond_by timestamptz,
    stripe_session_id text,
    payment_intent_id text,
    captured_at timestamptz,
    refunded_cents integer not null default 0,
    cancelled_by text check (cancelled_by in ('family', 'pandit', 'admin', 'system')),
    cancel_reason text check (cancel_reason is null or char_length(cancel_reason) <= 500),
    pandit_note text check (pandit_note is null or char_length(pandit_note) <= 500),
    issue text check (issue is null or char_length(issue) <= 1000),
    issue_status text check (issue_status in ('open', 'resolved')),
    vidhi_step integer not null default 0 check (vidhi_step between 0 and 200),
    reminded_24h boolean not null default false,
    reminded_2h boolean not null default false,
    updated_at timestamptz not null default now()
);

-- A pandit can't be in two places at once.
alter table public.pandit_bookings drop constraint if exists pandit_bookings_no_overlap;
alter table public.pandit_bookings add constraint pandit_bookings_no_overlap
    exclude using gist (
        pandit_id with =,
        tstzrange(slot_start, slot_end) with &&
    ) where (status in ('due', 'pending_payment', 'requested', 'accepted',
                        'on_the_way', 'in_progress'));

create index if not exists pandit_bookings_user on public.pandit_bookings (user_id, slot_start desc);
create index if not exists pandit_bookings_pandit on public.pandit_bookings (pandit_id, slot_start);
create index if not exists pandit_bookings_status on public.pandit_bookings (status, respond_by);

create or replace function public.pandit_bookings_touch()
returns trigger language plpgsql set search_path = '' as $$
begin
    new.updated_at := now();
    return new;
end;
$$;
drop trigger if exists pandit_bookings_touch on public.pandit_bookings;
revoke all on function public.pandit_bookings_touch() from public, anon, authenticated;
create trigger pandit_bookings_touch before update on public.pandit_bookings
    for each row execute function public.pandit_bookings_touch();

alter table public.pandit_bookings enable row level security;
-- Families read their own bookings. Pandits read theirs through
-- pandit_inbox(), which hides the address and phone until they accept.
drop policy if exists "Families read their own pandit bookings" on public.pandit_bookings;
create policy "Families read their own pandit bookings" on public.pandit_bookings
    for select to authenticated
    using ((select auth.uid()) = user_id or (select public.is_app_admin()));
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.pandit_bookings from anon, authenticated;
grant select on public.pandit_bookings to authenticated;
grant all on public.pandit_bookings to service_role;

-- Live vidhi: families follow the pandit's current step.
do $$
begin
    alter publication supabase_realtime add table public.pandit_bookings;
exception when others then null;
end;
$$;

-- ---------- Reviews ----------
create table if not exists public.pandit_reviews (
    booking_id uuid primary key references public.pandit_bookings (id) on delete cascade,
    pandit_id uuid not null references public.pandits (id) on delete cascade,
    user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
    created_at timestamptz not null default now(),
    rating integer not null check (rating between 1 and 5),
    comment text check (comment is null or char_length(comment) <= 1000)
);
create index if not exists pandit_reviews_pandit on public.pandit_reviews (pandit_id, created_at desc);
alter table public.pandit_reviews enable row level security;
drop policy if exists "Anyone reads reviews" on public.pandit_reviews;
create policy "Anyone reads reviews" on public.pandit_reviews
    for select to anon, authenticated using (true);
drop policy if exists "Families review completed bookings" on public.pandit_reviews;
create policy "Families review completed bookings" on public.pandit_reviews
    for insert to authenticated with check (
        (select auth.uid()) = user_id
        and exists (
            select 1 from public.pandit_bookings b
            where b.id = booking_id
              and b.user_id = (select auth.uid())
              and b.pandit_id = pandit_reviews.pandit_id
              and b.status = 'completed'
        )
    );
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.pandit_reviews from anon, authenticated;
grant select on public.pandit_reviews to anon, authenticated;
grant insert on public.pandit_reviews to authenticated;
grant all on public.pandit_reviews to service_role;

create or replace function public.pandit_reviews_rollup()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
    update public.pandits p
    set rating_avg = s.avg, rating_count = s.n
    from (
        select round(avg(r.rating)::numeric, 2) as avg, count(*)::int as n
        from public.pandit_reviews r where r.pandit_id = new.pandit_id
    ) s
    where p.id = new.pandit_id;
    return new;
end;
$$;
drop trigger if exists pandit_reviews_rollup on public.pandit_reviews;
revoke all on function public.pandit_reviews_rollup() from public, anon, authenticated;
create trigger pandit_reviews_rollup after insert on public.pandit_reviews
    for each row execute function public.pandit_reviews_rollup();

-- ---------- US ZIP codes (filled by the next migration) ----------
create table if not exists public.zip_codes (
    zip text primary key,
    lat double precision not null,
    lng double precision not null,
    city text,
    state text
);
alter table public.zip_codes enable row level security;
drop policy if exists "Anyone reads zip codes" on public.zip_codes;
create policy "Anyone reads zip codes" on public.zip_codes
    for select to anon, authenticated using (true);
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.zip_codes from anon, authenticated;
grant select on public.zip_codes to anon, authenticated;
grant all on public.zip_codes to service_role;

create or replace function public.miles_between(
    lat1 double precision, lng1 double precision,
    lat2 double precision, lng2 double precision)
returns double precision
language sql immutable set search_path = ''
as $$
    select 3958.8 * 2 * asin(sqrt(
        power(sin(radians(lat2 - lat1) / 2), 2)
        + cos(radians(lat1)) * cos(radians(lat2))
          * power(sin(radians(lng2 - lng1) / 2), 2)));
$$;

-- ---------- Search ----------
-- Approved pandits who can be paid, serve this ZIP and offer the pooja.
create or replace function public.search_pandits(
    p_zip text,
    p_pooja text,
    p_language text default null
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
    duration_minutes integer
)
language sql stable security definer set search_path = ''
as $$
    with here as (select z.lat, z.lng from public.zip_codes z where z.zip = p_zip)
    select p.id, p.display_name, p.bio, p.languages, p.traditions,
           p.years_experience, p.rating_avg, p.rating_count, p.time_zone,
           pz.city, pz.state,
           round(public.miles_between(here.lat, here.lng, pz.lat, pz.lng)::numeric, 1),
           s.id, s.price_cents, s.duration_minutes
    from here
    join public.pandits p on p.status = 'approved' and p.payouts_enabled
    join public.zip_codes pz on pz.zip = p.zip
    join public.pandit_services s
        on s.pandit_id = p.id and s.active and s.pooja = p_pooja
    where public.miles_between(here.lat, here.lng, pz.lat, pz.lng) <= p.service_radius_miles
      and (p_language is null or p_language = any (p.languages))
    order by 12, p.rating_avg desc nulls last
    limit 50;
$$;
revoke all on function public.search_pandits(text, text, text) from public;
grant execute on function public.search_pandits(text, text, text) to anon, authenticated;

-- Times a pandit is already booked, without saying by whom.
create or replace function public.pandit_busy(
    p_pandit uuid, from_time timestamptz, to_time timestamptz)
returns table (slot_start timestamptz, slot_end timestamptz)
language sql stable security definer set search_path = ''
as $$
    select b.slot_start, b.slot_end from public.pandit_bookings b
    where b.pandit_id = p_pandit
      and b.status in ('due', 'pending_payment', 'requested', 'accepted',
                       'on_the_way', 'in_progress')
      and b.slot_end > from_time and b.slot_start < to_time;
$$;
revoke all on function public.pandit_busy(uuid, timestamptz, timestamptz) from public;
grant execute on function public.pandit_busy(uuid, timestamptz, timestamptz) to anon, authenticated;

-- ---------- Creating a booking ----------
-- The price, commission and end time come from the pandit's service, never
-- from the app. The slot must be inside the pandit's hours, not on a day
-- off, with enough notice. Returns the new booking (pending_payment).
create or replace function public.create_pandit_booking(
    p_service uuid,
    p_slot_start timestamptz,
    p_name text,
    p_phone text,
    p_email text,
    p_address text,
    p_zip text,
    p_notes text,
    p_contact_pref text[],
    p_repeat text
)
returns public.pandit_bookings
language plpgsql security definer set search_path = ''
as $$
declare
    s public.pandit_services;
    p public.pandits;
    cfg public.pandit_settings;
    local_start timestamp;
    local_end timestamp;
    slot_end timestamptz;
    new_row public.pandit_bookings;
begin
    if (select auth.uid()) is null then
        raise exception 'sign_in_required' using errcode = '28000';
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
        address, zip, notes, contact_pref, repeat, price_cents, fee_cents)
    values (
        (select auth.uid()), p.id, s.pooja, p_slot_start, slot_end,
        p_name, p_phone, nullif(p_email, ''), p_address, p_zip,
        nullif(p_notes, ''), coalesce(p_contact_pref, '{email}'),
        coalesce(p_repeat, 'none'), s.price_cents,
        round(s.price_cents * cfg.commission_pct / 100.0)::int)
    returning * into new_row;
    return new_row;
end;
$$;
revoke all on function public.create_pandit_booking(uuid, timestamptz, text, text, text, text, text, text, text[], text) from public, anon;
grant execute on function public.create_pandit_booking(uuid, timestamptz, text, text, text, text, text, text, text[], text) to authenticated;

-- The family's bookings with the pandit's name, and the pandit's phone
-- once they have accepted.
create or replace function public.my_pandit_bookings()
returns setof jsonb
language sql stable security definer set search_path = ''
as $$
    select to_jsonb(b) - 'payment_intent_id' - 'stripe_session_id'
        || jsonb_build_object(
            'pandit_name', p.display_name,
            'pandit_time_zone', p.time_zone,
            'pandit_phone', case when b.status in ('accepted', 'on_the_way',
                'in_progress', 'completed') then p.phone end,
            'reviewed', exists (select 1 from public.pandit_reviews r
                                where r.booking_id = b.id))
    from public.pandit_bookings b
    join public.pandits p on p.id = b.pandit_id
    where b.user_id = (select auth.uid())
    order by b.slot_start desc
    limit 100;
$$;
revoke all on function public.my_pandit_bookings() from public, anon;
grant execute on function public.my_pandit_bookings() to authenticated;

-- ---------- The pandit's side ----------
-- The pandit's bookings. Contact details and address appear once the
-- pandit has accepted (as with a ride, the driver sees the pickup after
-- accepting).
create or replace function public.pandit_inbox()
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
    issue_status text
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
           b.refunded_cents, b.vidhi_step, b.issue_status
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

-- The pandit moves the live vidhi to a step; the family's screen follows.
create or replace function public.pandit_set_vidhi_step(p_booking uuid, p_step integer)
returns void
language sql security definer set search_path = ''
as $$
    update public.pandit_bookings
    set vidhi_step = greatest(0, least(p_step, 200))
    where id = p_booking
      and pandit_id = (select public.my_pandit_id())
      and status in ('accepted', 'on_the_way', 'in_progress');
$$;
revoke all on function public.pandit_set_vidhi_step(uuid, integer) from public, anon;
grant execute on function public.pandit_set_vidhi_step(uuid, integer) to authenticated;

-- ---------- Admin ----------
create or replace function public.admin_pandits()
returns setof public.pandits
language sql stable security definer set search_path = ''
as $$
    select * from public.pandits
    where (select public.is_app_admin())
    order by case status when 'pending' then 0 when 'approved' then 1 else 2 end,
             created_at desc;
$$;
revoke all on function public.admin_pandits() from public, anon;
grant execute on function public.admin_pandits() to authenticated;

create or replace function public.admin_set_pandit_status(
    p_pandit uuid, p_status text, p_note text default null)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
    if not (select public.is_app_admin()) then
        raise exception 'not_admin' using errcode = '42501';
    end if;
    if p_status not in ('pending', 'approved', 'suspended') then
        raise exception 'bad_status' using errcode = '22023';
    end if;
    update public.pandits set status = p_status, admin_note = p_note where id = p_pandit;
end;
$$;
revoke all on function public.admin_set_pandit_status(uuid, text, text) from public, anon;
grant execute on function public.admin_set_pandit_status(uuid, text, text) to authenticated;

-- Bookings with a reported problem, for the admin screen.
create or replace function public.admin_pandit_issues()
returns table (
    id uuid, pandit_name text, pooja text, slot_start timestamptz,
    status text, name text, phone text, email text, issue text,
    issue_status text, price_cents integer, refunded_cents integer,
    captured boolean)
language sql stable security definer set search_path = ''
as $$
    select b.id, p.display_name, b.pooja, b.slot_start, b.status, b.name,
           b.phone, b.email, b.issue, b.issue_status, b.price_cents,
           b.refunded_cents, b.captured_at is not null
    from public.pandit_bookings b
    join public.pandits p on p.id = b.pandit_id
    where (select public.is_app_admin()) and b.issue is not null
    order by (b.issue_status = 'open') desc, b.updated_at desc
    limit 200;
$$;
revoke all on function public.admin_pandit_issues() from public, anon;
grant execute on function public.admin_pandit_issues() to authenticated;

-- ---------- Housekeeping ----------
create extension if not exists pg_cron with schema pg_catalog;

-- Abandoned Stripe pages: free the slot after 40 minutes (Stripe's
-- session expires after 31). The card was never held, so nothing to
-- release.
select cron.schedule(
    'expire-unpaid-pandit-bookings',
    '*/5 * * * *',
    $$
    update public.pandit_bookings
    set status = 'cancelled', cancelled_by = 'system'
    where status = 'pending_payment'
      and created_at < now() - interval '40 minutes';
    update public.pandit_bookings
    set status = 'cancelled', cancelled_by = 'system'
    where status = 'due' and slot_start < now() + interval '2 days';
    $$
);

-- Next date of monthly / yearly bookings, created as 'due' once the
-- current one has happened. Returns the new rows so the caller (the
-- pandit-cron function) can tell the family to confirm and pay.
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
        begin
            insert into public.pandit_bookings (
                user_id, pandit_id, pooja, slot_start, slot_end, name, phone,
                email, address, zip, notes, contact_pref, repeat, series_id,
                price_cents, fee_cents, status)
            values (
                b.user_id, b.pandit_id, b.pooja, next_start,
                next_start + make_interval(mins => s.duration_minutes),
                b.name, b.phone, b.email, b.address, b.zip, b.notes,
                b.contact_pref, b.repeat, b.series_id, s.price_cents,
                round(s.price_cents * cfg.commission_pct / 100.0)::int, 'due')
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
