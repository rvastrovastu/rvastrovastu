-- ============================================
-- PANDITS IN INDIA
-- ============================================
--
-- Families in India find pandits by 6-digit PIN code or city, see prices in
-- rupees and pay the pandit directly (UPI or cash) after the pooja:
--
--   pending_payment  the family is sending the request (no card, no hold)
--   requested        the pandit has respond_hours to answer
--   accepted         the pandit accepted AND confirmed the final price
--   ...              then on_the_way, in_progress, completed as in the US
--
-- Each pandit sets their own price per pooja, or "price on request", and
-- confirms the final price when accepting. The platform's commission (the
-- same commission_pct as in the US) on each completed pooja becomes
-- "commission due". The pandit pays it to the platform's UPI ID and enters
-- the UPI transaction ID (UTR); an admin confirms it. A pandit whose unpaid
-- commission passes due_limit_inr_cents, or is older than due_days, is
-- hidden from search until they pay.
--
-- Indian pandits are verified by an admin from an uploaded ID (Aadhaar,
-- PAN, voter ID, passport or driving licence) instead of Stripe Identity,
-- and need no Stripe account: families pay them directly.
--
-- Amounts in rupees are stored in paise (1/100 rupee) in the same *_cents
-- columns, with currency 'inr'.

-- ---------- Indian PIN codes (filled by the next migration) ----------
create table if not exists public.in_pin_codes (
    pin text primary key check (pin ~ '^[1-9][0-9]{5}$'),
    lat double precision not null,
    lng double precision not null,
    area text,
    district text,
    state text
);
alter table public.in_pin_codes enable row level security;
drop policy if exists "Anyone reads PIN codes" on public.in_pin_codes;
create policy "Anyone reads PIN codes" on public.in_pin_codes
    for select to anon, authenticated using (true);
-- Drop Supabase's default grants; only what follows applies.
revoke all on public.in_pin_codes from anon, authenticated;
grant select on public.in_pin_codes to anon, authenticated;
grant all on public.in_pin_codes to service_role;

-- The centre of a postal code: a US ZIP (5 digits) or an Indian PIN (6).
-- city is the district for a PIN ("Pune", "New Delhi").
create or replace function public.postal_point(p_code text)
returns table (lat double precision, lng double precision, city text,
               state text, country text)
language sql stable set search_path = ''
as $$
    select z.lat, z.lng, z.city, z.state, 'US'::text
    from public.zip_codes z
    where p_code ~ '^[0-9]{5}$' and z.zip = p_code
    union all
    select i.lat, i.lng, coalesce(i.district, i.area), i.state, 'IN'::text
    from public.in_pin_codes i
    where p_code ~ '^[1-9][0-9]{5}$' and i.pin = p_code;
$$;
revoke all on function public.postal_point(text) from public;
grant execute on function public.postal_point(text) to anon, authenticated;

-- Places in India for the search box: a PIN (or its first digits), a
-- city / district, or a post office area. Exact names first.
create or replace function public.india_places(p_query text)
returns table (pin text, area text, district text, state text)
language sql stable set search_path = ''
as $$
    with q as (select lower(btrim(coalesce(p_query, ''))) as q)
    select i.pin, i.area, i.district, i.state
    from public.in_pin_codes i, q
    where char_length(q.q) >= 2 and (
        (q.q ~ '^[0-9]+$' and i.pin like q.q || '%')
        or lower(i.district) like q.q || '%'
        or lower(i.area) like q.q || '%')
    order by lower(i.area) = q.q desc,
             lower(i.district) = q.q and lower(i.area) like q.q || '%' desc,
             lower(i.district) = q.q desc,
             i.pin
    limit 20;
$$;
revoke all on function public.india_places(text) from public;
grant execute on function public.india_places(text) to anon, authenticated;

-- ---------- Pandits: country, PIN, UPI ID, ID document ----------
alter table public.pandits
    add column if not exists country text not null default 'US'
        check (country in ('US', 'IN')),
    add column if not exists pin text
        check (pin is null or pin ~ '^[1-9][0-9]{5}$'),
    -- Where families pay an Indian pandit (shown once they accept).
    add column if not exists upi_id text
        check (upi_id is null or (char_length(upi_id) <= 100
               and upi_id ~ '^[a-zA-Z0-9._-]{2,64}@[a-zA-Z][a-zA-Z0-9.-]{1,32}$')),
    -- India: the ID an admin checks (in the private pandit-docs bucket).
    add column if not exists id_doc_path text
        check (id_doc_path is null or char_length(id_doc_path) <= 300),
    add column if not exists id_doc_type text
        check (id_doc_type in ('aadhaar', 'pan', 'voter', 'passport', 'driving'));
alter table public.pandits alter column zip drop not null;
alter table public.pandits drop constraint if exists pandits_place;
alter table public.pandits add constraint pandits_place check (
    (country = 'US' and zip is not null) or (country = 'IN' and pin is not null));
grant update (country, pin, upi_id) on public.pandits to authenticated;

-- Sign-up can't arrive verified or with an ID already accepted.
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
        and id_status = 'not_started'
        and id_session_id is null
        and id_verified_name is null
        and id_verified_at is null
        and id_doc_path is null
        and address_status = 'not_started'
        and address_doc_path is null
        and referees_checked = false
        and submitted_at is null
        and terms_accepted_at is null
        and (select public.is_full_account())
    );

-- Verified details stay verified; a new address (or country) needs a new
-- proof, and a listed pandit is reviewed again.
create or replace function public.pandits_keep_verified()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    -- The server (no signed-in user) and admins may change anything.
    if (select auth.uid()) is null or (select public.is_app_admin()) then
        return new;
    end if;
    if old.id_status in ('verified', 'review')
       and (new.legal_name is distinct from old.legal_name
            or new.date_of_birth is distinct from old.date_of_birth
            or new.country is distinct from old.country) then
        raise exception 'identity_locked' using errcode = '42501';
    end if;
    if old.address_status in ('id_match', 'submitted', 'verified')
       and (new.street is distinct from old.street
            or new.city is distinct from old.city
            or new.state is distinct from old.state
            or new.zip is distinct from old.zip
            or new.pin is distinct from old.pin
            or new.country is distinct from old.country) then
        new.address_status := 'not_started';
        new.address_doc_path := null;
        new.address_doc_type := null;
        new.address_note := null;
        if old.status = 'approved' then
            new.status := 'pending';
            new.admin_note := 'Address changed: new proof of address needed';
        end if;
    end if;
    return new;
end;
$$;
revoke all on function public.pandits_keep_verified() from public, anon, authenticated;

-- India: the pandit uploads an ID for an admin to check. When the ID also
-- shows their home address (Aadhaar, voter ID…), it is their proof of
-- address too.
create or replace function public.pandit_submit_id_doc(
    p_path text, p_type text, p_shows_address boolean default false)
returns text
language plpgsql security definer set search_path = ''
as $$
declare
    result text;
begin
    if p_path is null or p_path not like (select auth.uid())::text || '/%'
       or p_path like '%..%' then
        raise exception 'bad_path' using errcode = '22023';
    end if;
    if p_type not in ('aadhaar', 'pan', 'voter', 'passport', 'driving') then
        raise exception 'bad_type' using errcode = '22023';
    end if;
    update public.pandits
    set id_doc_path = p_path,
        id_doc_type = p_type,
        id_status = 'review',
        id_note = null,
        address_doc_path = case when coalesce(p_shows_address, false)
            and address_status in ('not_started', 'submitted', 'rejected')
            then p_path else address_doc_path end,
        address_doc_type = case when coalesce(p_shows_address, false)
            and address_status in ('not_started', 'submitted', 'rejected')
            then 'government' else address_doc_type end,
        address_status = case when coalesce(p_shows_address, false)
            and address_status in ('not_started', 'submitted', 'rejected')
            then 'submitted' else address_status end
    where user_id = (select auth.uid())
      and country = 'IN'
      and id_status in ('not_started', 'requires_input', 'review')
    returning id_status into result;
    if result is null then
        raise exception 'not_allowed' using errcode = '42501';
    end if;
    return result;
end;
$$;
revoke all on function public.pandit_submit_id_doc(text, text, boolean) from public, anon;
grant execute on function public.pandit_submit_id_doc(text, text, boolean) to authenticated;

-- Sends the application for review; says which part is missing if any.
create or replace function public.pandit_submit_application()
returns timestamptz
language plpgsql security definer set search_path = ''
as $$
declare
    p public.pandits;
begin
    select * into p from public.pandits where user_id = (select auth.uid());
    if not found then raise exception 'incomplete:profile' using errcode = '22023'; end if;
    if p.legal_name is null or p.date_of_birth is null or p.street is null
       or p.city is null or p.state is null or cardinality(p.languages) = 0
       or (p.country = 'US' and p.zip is null)
       or (p.country = 'IN' and p.pin is null) then
        raise exception 'incomplete:about' using errcode = '22023';
    end if;
    if p.date_of_birth > (current_date - interval '18 years')::date then
        raise exception 'incomplete:age' using errcode = '22023';
    end if;
    if p.training is null then
        raise exception 'incomplete:training' using errcode = '22023';
    end if;
    if p.current_work is null or jsonb_array_length(p.referees) < 2 then
        raise exception 'incomplete:work' using errcode = '22023';
    end if;
    if p.id_status = 'not_started' or p.id_status = 'requires_input' then
        raise exception 'incomplete:identity' using errcode = '22023';
    end if;
    if p.address_status in ('not_started', 'rejected') then
        raise exception 'incomplete:address' using errcode = '22023';
    end if;
    if not exists (select 1 from public.pandit_services s where s.pandit_id = p.id and s.active)
       or not exists (select 1 from public.pandit_hours h where h.pandit_id = p.id) then
        raise exception 'incomplete:services' using errcode = '22023';
    end if;
    if p.country = 'IN' and p.upi_id is null then
        raise exception 'incomplete:upi' using errcode = '22023';
    end if;
    update public.pandits
    set submitted_at = coalesce(submitted_at, now()), terms_accepted_at = now()
    where id = p.id
    returning submitted_at into p.submitted_at;
    return p.submitted_at;
end;
$$;
revoke all on function public.pandit_submit_application() from public, anon;
grant execute on function public.pandit_submit_application() to authenticated;

-- ---------- Services: prices in rupees, or "price on request" ----------
-- The pandit sets their own price for each pooja. In India they may leave
-- it to be quoted, and they confirm the final price when accepting.
alter table public.pandit_services
    add column if not exists price_on_request boolean not null default false;
alter table public.pandit_services alter column price_cents drop not null;
alter table public.pandit_services drop constraint if exists pandit_services_price_cents_check;
alter table public.pandit_services drop constraint if exists pandit_services_online_price_cents_check;
alter table public.pandit_services drop constraint if exists pandit_services_price;
alter table public.pandit_services add constraint pandit_services_price check (
    (price_on_request and price_cents is null and online_price_cents is null)
    or (not price_on_request and price_cents is not null));

-- Price ranges follow the pandit's country: $10–$10,000 in the US (card
-- payments, so a price is required), ₹100–₹5,00,000 in India.
create or replace function public.pandit_services_check_price()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
    v_country text;
    lo integer;
    hi integer;
begin
    select p.country into v_country from public.pandits p where p.id = new.pandit_id;
    if v_country = 'IN' then
        lo := 10000; hi := 50000000;
    else
        lo := 1000; hi := 1000000;
        if new.price_on_request then
            raise exception 'price_required' using errcode = '22023';
        end if;
    end if;
    if (new.price_cents is not null and new.price_cents not between lo and hi)
       or (new.online_price_cents is not null and new.online_price_cents not between lo and hi) then
        raise exception 'price_out_of_range' using errcode = '22023';
    end if;
    return new;
end;
$$;
revoke all on function public.pandit_services_check_price() from public, anon, authenticated;
drop trigger if exists pandit_services_check_price on public.pandit_services;
create trigger pandit_services_check_price before insert or update on public.pandit_services
    for each row execute function public.pandit_services_check_price();

-- ---------- Bookings: rupees, paid directly, price confirmed on accept ----------
alter table public.pandit_bookings
    add column if not exists pay_direct boolean not null default false,
    add column if not exists price_confirmed_at timestamptz;
alter table public.pandit_bookings drop constraint if exists pandit_bookings_currency_check;
alter table public.pandit_bookings add constraint pandit_bookings_currency_check
    check (currency in ('usd', 'inr'));
alter table public.pandit_bookings drop constraint if exists pandit_bookings_zip_check;
alter table public.pandit_bookings add constraint pandit_bookings_zip_check
    check (zip is null or zip ~ '^[0-9]{5}$' or zip ~ '^[1-9][0-9]{5}$');
alter table public.pandit_bookings alter column price_cents drop not null;
alter table public.pandit_bookings alter column fee_cents drop not null;
-- A price may be missing only while a pay-direct request waits for the
-- pandit's quote (or ended without one).
alter table public.pandit_bookings drop constraint if exists pandit_bookings_priced;
alter table public.pandit_bookings add constraint pandit_bookings_priced check (
    (price_cents is not null and fee_cents is not null)
    or (pay_direct and status in ('pending_payment', 'due', 'requested',
                                  'declined', 'expired', 'cancelled')));

-- ---------- Commission: settings, payments, dues ----------
alter table public.pandit_settings
    add column if not exists upi_id text
        check (upi_id is null or (char_length(upi_id) <= 100
               and upi_id ~ '^[a-zA-Z0-9._-]{2,64}@[a-zA-Z][a-zA-Z0-9.-]{1,32}$')),
    add column if not exists upi_name text
        check (upi_name is null or char_length(upi_name) <= 80),
    -- Hidden from search above ₹1,000 unpaid…
    add column if not exists due_limit_inr_cents integer not null default 100000
        check (due_limit_inr_cents between 0 and 100000000),
    -- …or when the oldest unpaid commission is older than 15 days.
    add column if not exists due_days integer not null default 15
        check (due_days between 1 and 90);

create table if not exists public.pandit_commission_payments (
    id uuid primary key default gen_random_uuid(),
    pandit_id uuid not null references public.pandits (id) on delete cascade,
    created_at timestamptz not null default now(),
    amount_cents integer not null check (amount_cents between 100 and 10000000),
    currency text not null default 'inr' check (currency = 'inr'),
    utr text not null check (utr ~ '^[A-Za-z0-9]{6,35}$'),
    status text not null default 'submitted'
        check (status in ('submitted', 'confirmed', 'rejected')),
    decided_at timestamptz,
    decided_by uuid references auth.users (id) on delete set null,
    note text check (note is null or char_length(note) <= 300)
);
-- A UPI transaction counts once (a rejected one may be entered again).
create unique index if not exists pandit_commission_payments_utr
    on public.pandit_commission_payments (upper(utr)) where status <> 'rejected';
create index if not exists pandit_commission_payments_pandit
    on public.pandit_commission_payments (pandit_id, created_at desc);
alter table public.pandit_commission_payments enable row level security;
drop policy if exists "Pandits read their commission payments" on public.pandit_commission_payments;
create policy "Pandits read their commission payments" on public.pandit_commission_payments
    for select to authenticated using (
        pandit_id = (select public.my_pandit_id()) or (select public.is_app_admin()));
-- Drop Supabase's default grants; only what follows applies. Payments are
-- entered and decided through the functions below.
revoke all on public.pandit_commission_payments from anon, authenticated;
grant select on public.pandit_commission_payments to authenticated;
grant all on public.pandit_commission_payments to service_role;

-- What a pandit owes: commission on completed pay-direct poojas, less
-- confirmed payments. Payments waiting for confirmation count as paid for
-- staying listed (until an admin rejects them). The oldest unpaid pooja is
-- found first-in, first-out.
create or replace function public.pandit_dues(p_pandit uuid)
returns table (
    owed_cents bigint,
    confirmed_cents bigint,
    pending_cents bigint,
    due_cents bigint,
    oldest_unpaid timestamptz,
    blocked boolean
)
language sql stable security definer set search_path = ''
as $$
    with cfg as (
        select s.due_limit_inr_cents as lim, s.due_days as days
        from public.pandit_settings s where s.id
    ),
    fees as (
        select b.slot_end, b.fee_cents,
               sum(b.fee_cents) over (order by b.slot_end, b.id) as running
        from public.pandit_bookings b
        where b.pandit_id = p_pandit and b.pay_direct and b.status = 'completed'
          and coalesce(b.fee_cents, 0) > 0
    ),
    paid as (
        select coalesce(sum(c.amount_cents) filter (where c.status = 'confirmed'), 0)::bigint as confirmed,
               coalesce(sum(c.amount_cents) filter (where c.status = 'submitted'), 0)::bigint as pending
        from public.pandit_commission_payments c
        where c.pandit_id = p_pandit
    ),
    totals as (
        select coalesce((select sum(f.fee_cents) from fees f), 0)::bigint as owed,
               paid.confirmed, paid.pending,
               (select min(f.slot_end) from fees f
                 where f.running > paid.confirmed + paid.pending) as oldest
        from paid
    )
    select t.owed, t.confirmed, t.pending,
           greatest(t.owed - t.confirmed - t.pending, 0),
           t.oldest,
           (t.owed - t.confirmed - t.pending > cfg.lim
            or t.oldest < now() - make_interval(days => cfg.days))
    from totals t, cfg;
$$;
revoke all on function public.pandit_dues(uuid) from public, anon, authenticated;

-- Whether families can book this pandit now: approved, can be paid (Stripe
-- payouts in the US, a UPI ID in India) and not behind on commission.
create or replace function public.pandit_bookable(p_pandit uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
    select exists (
        select 1 from public.pandits p
        where p.id = p_pandit and p.status = 'approved'
          and case when p.country = 'IN' then p.upi_id is not null
                   else p.payouts_enabled end)
       and not coalesce((select d.blocked from public.pandit_dues(p_pandit) d), false);
$$;
revoke all on function public.pandit_bookable(uuid) from public, anon, authenticated;
-- pandit-checkout asks before sending a request.
grant execute on function public.pandit_bookable(uuid) to service_role;

-- The signed-in pandit's commission: what is due, where to pay it, and
-- whether they are hidden from search for now.
create or replace function public.my_commission()
returns table (
    owed_cents bigint,
    confirmed_cents bigint,
    pending_cents bigint,
    due_cents bigint,
    oldest_unpaid timestamptz,
    blocked boolean,
    due_limit_cents integer,
    due_days integer,
    pay_to_upi text,
    pay_to_name text,
    commission_pct numeric
)
language sql stable security definer set search_path = ''
as $$
    select d.owed_cents, d.confirmed_cents, d.pending_cents, d.due_cents,
           d.oldest_unpaid, d.blocked, s.due_limit_inr_cents, s.due_days,
           s.upi_id, s.upi_name, s.commission_pct
    from public.pandit_settings s
    cross join lateral public.pandit_dues((select public.my_pandit_id())) d
    where s.id and (select public.my_pandit_id()) is not null;
$$;
revoke all on function public.my_commission() from public, anon;
grant execute on function public.my_commission() to authenticated;

-- The pandit reports a UPI payment of their commission.
create or replace function public.pandit_report_commission_payment(
    p_amount_cents integer, p_utr text)
returns public.pandit_commission_payments
language plpgsql security definer set search_path = ''
as $$
declare
    v_pandit uuid := (select public.my_pandit_id());
    v_utr text := upper(regexp_replace(coalesce(p_utr, ''), '\s', '', 'g'));
    row public.pandit_commission_payments;
begin
    if v_pandit is null then
        raise exception 'not_a_pandit' using errcode = '42501';
    end if;
    if not exists (select 1 from public.pandits p where p.id = v_pandit and p.country = 'IN') then
        raise exception 'not_allowed' using errcode = '42501';
    end if;
    if v_utr !~ '^[A-Z0-9]{6,35}$' then
        raise exception 'bad_utr' using errcode = '22023';
    end if;
    if p_amount_cents is null or p_amount_cents < 100 or p_amount_cents > 10000000 then
        raise exception 'bad_amount' using errcode = '22023';
    end if;
    if (select count(*) from public.pandit_commission_payments c
        where c.pandit_id = v_pandit and c.status = 'submitted') >= 3 then
        raise exception 'too_many_pending' using errcode = '22023';
    end if;
    begin
        insert into public.pandit_commission_payments (pandit_id, amount_cents, utr)
        values (v_pandit, p_amount_cents, v_utr)
        returning * into row;
    exception when unique_violation then
        raise exception 'utr_used' using errcode = '22023';
    end;
    return row;
end;
$$;
revoke all on function public.pandit_report_commission_payment(integer, text) from public, anon;
grant execute on function public.pandit_report_commission_payment(integer, text) to authenticated;

-- Admin: payments to check (waiting first), with what each pandit owes.
create or replace function public.admin_commission_payments()
returns table (
    id uuid,
    pandit_id uuid,
    pandit_name text,
    pandit_phone text,
    created_at timestamptz,
    amount_cents integer,
    utr text,
    status text,
    note text,
    pandit_due_cents bigint,
    pandit_blocked boolean
)
language sql stable security definer set search_path = ''
as $$
    select c.id, c.pandit_id, p.display_name, p.phone, c.created_at,
           c.amount_cents, c.utr, c.status, c.note, d.due_cents, d.blocked
    from public.pandit_commission_payments c
    join public.pandits p on p.id = c.pandit_id
    cross join lateral public.pandit_dues(c.pandit_id) d
    where (select public.is_app_admin())
    order by (c.status = 'submitted') desc, c.created_at desc
    limit 300;
$$;
revoke all on function public.admin_commission_payments() from public, anon;
grant execute on function public.admin_commission_payments() to authenticated;

-- Admin: what every Indian pandit owes (for the pandit list).
create or replace function public.admin_pandit_dues()
returns table (pandit_id uuid, owed_cents bigint, confirmed_cents bigint,
               pending_cents bigint, due_cents bigint, oldest_unpaid timestamptz,
               blocked boolean)
language sql stable security definer set search_path = ''
as $$
    select p.id, d.owed_cents, d.confirmed_cents, d.pending_cents, d.due_cents,
           d.oldest_unpaid, d.blocked
    from public.pandits p
    cross join lateral public.pandit_dues(p.id) d
    where (select public.is_app_admin()) and p.country = 'IN';
$$;
revoke all on function public.admin_pandit_dues() from public, anon;
grant execute on function public.admin_pandit_dues() to authenticated;

-- Admin: the money arrived (confirm) or didn't (reject, with a reason).
create or replace function public.admin_decide_commission_payment(
    p_payment uuid, p_confirm boolean, p_note text default null)
returns text
language plpgsql security definer set search_path = ''
as $$
declare
    result text;
begin
    if not (select public.is_app_admin()) then
        raise exception 'not_admin' using errcode = '42501';
    end if;
    update public.pandit_commission_payments
    set status = case when p_confirm then 'confirmed' else 'rejected' end,
        decided_at = now(),
        decided_by = (select auth.uid()),
        note = nullif(left(btrim(coalesce(p_note, '')), 300), '')
    where id = p_payment and status = 'submitted'
    returning status into result;
    if result is null then
        raise exception 'already_decided' using errcode = '22023';
    end if;
    return result;
end;
$$;
revoke all on function public.admin_decide_commission_payment(uuid, boolean, text) from public, anon;
grant execute on function public.admin_decide_commission_payment(uuid, boolean, text) to authenticated;

-- ---------- Search: US ZIP or Indian PIN, at home or online ----------
drop function if exists public.search_pandits(text, text, text, text);
drop function if exists public.pandit_pooja_prices(text, text);
drop function if exists public.top_pandits(text, text);
drop function if exists public.pandit_offers(text, text);

-- One row per bookable pandit and active pooja, with the price for the
-- mode (null when the pandit quotes it). At home: pandits in the same
-- country whose travel radius covers the postal code. Online: pandits of
-- p_country (null: any).
create function public.pandit_offers(p_zip text, p_mode text, p_country text)
returns table (
    pandit_id uuid,
    service_id uuid,
    pooja text,
    price_cents integer,
    price_on_request boolean,
    currency text,
    duration_minutes integer,
    distance_miles numeric
)
language sql stable security definer set search_path = ''
as $$
    select p.id, s.id, s.pooja,
           case when p_mode = 'online' then s.online_price_cents else s.price_cents end,
           s.price_on_request,
           case when p.country = 'IN' then 'inr' else 'usd' end,
           s.duration_minutes,
           case when here.lat is not null and pp.lat is not null
                then round(public.miles_between(here.lat, here.lng, pp.lat, pp.lng)::numeric, 1)
           end
    from public.pandits p
    join public.pandit_services s on s.pandit_id = p.id and s.active
    left join lateral public.postal_point(coalesce(p.pin, p.zip)) pp on true
    left join lateral public.postal_point(p_zip) here on true
    where public.pandit_bookable(p.id)
      and case
            when p_mode = 'online' then
                p.offers_online
                and (s.online_price_cents is not null or s.price_on_request)
                and (p_country is null or p.country = p_country)
            else here.lat is not null and pp.lat is not null
                 and here.country = p.country
                 and public.miles_between(here.lat, here.lng, pp.lat, pp.lng)
                     <= p.service_radius_miles
          end;
$$;
revoke all on function public.pandit_offers(text, text, text) from public, anon, authenticated;

create function public.search_pandits(
    p_zip text,
    p_pooja text,
    p_language text default null,
    p_mode text default 'home',
    p_country text default 'US'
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
    specialities text[],
    price_on_request boolean,
    currency text,
    country text
)
language sql stable security definer set search_path = ''
as $$
    select p.id, p.display_name, p.bio, p.languages, p.traditions,
           p.years_experience, p.rating_avg, p.rating_count, p.time_zone,
           pp.city, pp.state, o.distance_miles,
           o.service_id, o.price_cents, o.duration_minutes,
           p.photo_path, p.qualification, p.specialities,
           o.price_on_request, o.currency, p.country
    from public.pandit_offers(p_zip, coalesce(p_mode, 'home'), p_country) o
    join public.pandits p on p.id = o.pandit_id
    left join lateral public.postal_point(coalesce(p.pin, p.zip)) pp on true
    where o.pooja = p_pooja
      and (p_language is null or p_language = any (p.languages))
    order by case when coalesce(p_mode, 'home') = 'online' then null else o.distance_miles end
                 nulls first,
             p.rating_avg desc nulls last, p.rating_count desc
    limit 50;
$$;
revoke all on function public.search_pandits(text, text, text, text, text) from public;
grant execute on function public.search_pandits(text, text, text, text, text) to anon, authenticated;

-- "From ₹2,100" on each pooja tile: the lowest set price (poojas whose
-- pandits all quote on request show no price) and how many pandits.
create function public.pandit_pooja_prices(
    p_zip text, p_mode text default 'home', p_country text default 'US')
returns table (pooja text, min_price_cents integer, pandit_count integer, currency text)
language sql stable security definer set search_path = ''
as $$
    select o.pooja, min(o.price_cents)::int, count(distinct o.pandit_id)::int, min(o.currency)
    from public.pandit_offers(p_zip, coalesce(p_mode, 'home'), p_country) o
    group by o.pooja;
$$;
revoke all on function public.pandit_pooja_prices(text, text, text) from public;
grant execute on function public.pandit_pooja_prices(text, text, text) to anon, authenticated;

-- "Top pandits near you" (or online): best rated first.
create function public.top_pandits(
    p_zip text, p_mode text default 'home', p_country text default 'US')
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
    time_zone text,
    currency text,
    country text
)
language sql stable security definer set search_path = ''
as $$
    select p.id, p.display_name, p.languages, p.years_experience,
           p.rating_avg, p.rating_count, pp.city, pp.state,
           min(o.distance_miles), p.photo_path, min(o.price_cents)::int, p.time_zone,
           min(o.currency), p.country
    from public.pandit_offers(p_zip, coalesce(p_mode, 'home'), p_country) o
    join public.pandits p on p.id = o.pandit_id
    left join lateral public.postal_point(coalesce(p.pin, p.zip)) pp on true
    group by p.id, pp.city, pp.state
    order by p.rating_avg desc nulls last, p.rating_count desc, min(o.distance_miles) nulls last
    limit 10;
$$;
revoke all on function public.top_pandits(text, text, text) from public;
grant execute on function public.top_pandits(text, text, text) to anon, authenticated;

-- ---------- Creating a booking ----------
-- Same arguments as before; an Indian pandit's booking is paid directly
-- (no card), in rupees, and may wait for the pandit's price.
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
    v_direct boolean;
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
        mode, sankalp, ship_prasad, currency, pay_direct)
    values (
        (select auth.uid()), p.id, s.pooja, p_slot_start, slot_end,
        p_name, p_phone, nullif(p_email, ''), v_address, v_zip,
        nullif(p_notes, ''), coalesce(p_contact_pref, '{email}'),
        coalesce(p_repeat, 'none'), v_price,
        case when v_price is not null
             then round(v_price * cfg.commission_pct / 100.0)::int end,
        v_mode, v_sankalp, v_mode = 'online' and coalesce(p_ship_prasad, false),
        case when v_direct then 'inr' else 'usd' end, v_direct)
    returning * into new_row;
    return new_row;
end;
$$;

-- ---------- What the family and the pandit see ----------
-- The family's bookings: once an Indian pandit accepts, their UPI ID so
-- the family can pay them.
create or replace function public.my_pandit_bookings()
returns setof jsonb
language sql stable security definer set search_path = ''
as $$
    select to_jsonb(b) - 'payment_intent_id' - 'stripe_session_id' - 'transfer_id'
        || jsonb_build_object(
            'pandit_name', p.display_name,
            'pandit_time_zone', coalesce(p.time_zone, 'America/Chicago'),
            'pandit_phone', case when b.status in ('accepted', 'on_the_way',
                'in_progress', 'completed') then p.phone end,
            'pandit_upi_id', case when b.pay_direct and b.status in ('accepted',
                'on_the_way', 'in_progress', 'completed') then p.upi_id end,
            'pandit_country', p.country,
            'reviewed', exists (select 1 from public.pandit_reviews r
                                where r.booking_id = b.id))
    from public.pandit_bookings b
    left join public.pandits p on p.id = b.pandit_id
    where b.user_id = (select auth.uid())
    order by b.slot_start desc
    limit 100;
$$;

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
    video_link text,
    paid_out_at timestamptz,
    payout_cents integer,
    pay_direct boolean,
    currency text,
    price_confirmed_at timestamptz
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
           b.mode, b.sankalp, b.ship_prasad, b.video_link,
           b.paid_out_at, b.payout_cents,
           b.pay_direct, b.currency, b.price_confirmed_at
    from public.pandit_bookings b
    left join lateral public.postal_point(b.zip) z on true
    cross join lateral (select b.status in ('accepted', 'on_the_way',
        'in_progress', 'completed') as shown) v
    where b.pandit_id = (select public.my_pandit_id())
      and b.status not in ('pending_payment', 'due')
    order by b.slot_start desc
    limit 300;
$$;
revoke all on function public.pandit_inbox() from public, anon;
grant execute on function public.pandit_inbox() to authenticated;

drop function if exists public.admin_pandit_issues();
create function public.admin_pandit_issues()
returns table (
    id uuid, pandit_name text, pooja text, slot_start timestamptz,
    status text, name text, phone text, email text, issue text,
    issue_status text, price_cents integer, refunded_cents integer,
    captured boolean, currency text, pay_direct boolean)
language sql stable security definer set search_path = ''
as $$
    select b.id, p.display_name, b.pooja, b.slot_start, b.status, b.name,
           b.phone, b.email, b.issue, b.issue_status, b.price_cents,
           b.refunded_cents, b.captured_at is not null, b.currency, b.pay_direct
    from public.pandit_bookings b
    join public.pandits p on p.id = b.pandit_id
    where (select public.is_app_admin()) and b.issue is not null
    order by (b.issue_status = 'open') desc, b.updated_at desc
    limit 200;
$$;
revoke all on function public.admin_pandit_issues() from public, anon;
grant execute on function public.admin_pandit_issues() to authenticated;

-- ---------- Repeats keep paying the same way ----------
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
                currency, pay_direct)
            values (
                b.user_id, b.pandit_id, b.pooja, next_start,
                next_start + make_interval(mins => s.duration_minutes),
                b.name, b.phone, b.email, b.address, b.zip, b.notes,
                b.contact_pref, b.repeat, b.series_id, v_price,
                case when v_price is not null
                     then round(v_price * cfg.commission_pct / 100.0)::int end,
                'due', b.mode, b.sankalp, b.ship_prasad,
                case when p.country = 'IN' then 'inr' else 'usd' end, p.country = 'IN')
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

-- ---------- Deleting an account with commission unpaid ----------
create or replace function public.account_deletion_blockers()
returns text[]
language sql stable security definer set search_path = ''
as $$
    select array_remove(array[
        case when exists (
            select 1 from public.pandit_bookings b
            where b.user_id = (select auth.uid())
              and b.status in ('requested', 'accepted', 'on_the_way', 'in_progress')
              and b.slot_end > now())
        then 'upcoming_bookings' end,
        case when exists (
            select 1 from public.pandit_bookings b
            join public.pandits p on p.id = b.pandit_id
            where p.user_id = (select auth.uid())
              and b.status in ('requested', 'accepted', 'on_the_way', 'in_progress')
              and b.slot_end > now())
        then 'upcoming_poojas' end,
        case when exists (
            select 1 from public.pandit_bookings b
            join public.pandits p on p.id = b.pandit_id
            where p.user_id = (select auth.uid())
              and b.captured_at is not null
              and b.paid_out_at is null
              and b.refunded_cents < b.price_cents
              and b.status in ('accepted', 'on_the_way', 'in_progress', 'completed', 'cancelled'))
        then 'payouts_pending' end,
        case when exists (
            select 1 from public.pandits p
            cross join lateral public.pandit_dues(p.id) d
            where p.user_id = (select auth.uid())
              and d.owed_cents > d.confirmed_cents)
        then 'commission_due' end
    ], null);
$$;
revoke all on function public.account_deletion_blockers() from public, anon;
grant execute on function public.account_deletion_blockers() to authenticated;
