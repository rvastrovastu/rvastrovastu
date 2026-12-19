-- Pandit registration extras (Dec 2026):
--   * an alternate phone number and email for reaching the pandit;
--   * where the pandit performs poojas: at the family's home and/or online
--     (offers_online already existed; offers_home is new);
--   * India: a selfie after the ID photo, so an admin can match the face.

alter table public.pandits
    add column if not exists alt_phone text
        check (alt_phone is null or char_length(alt_phone) between 7 and 20),
    add column if not exists alt_email text
        check (alt_email is null or (char_length(alt_email) <= 200
               and alt_email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$')),
    add column if not exists offers_home boolean not null default true,
    add column if not exists id_selfie_path text
        check (id_selfie_path is null or char_length(id_selfie_path) <= 300);

-- The pandit edits these themselves; the selfie goes through
-- pandit_submit_id_selfie below.
grant update (alt_phone, alt_email, offers_home) on public.pandits to authenticated;

-- Sign-up can't arrive with a selfie already on file.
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
        and id_selfie_path is null
        and address_status = 'not_started'
        and address_doc_path is null
        and referees_checked = false
        and submitted_at is null
        and terms_accepted_at is null
        and (select public.is_full_account())
    );

-- India: the selfie that goes with the uploaded ID (private pandit-docs
-- bucket, in the pandit's own folder). Allowed until the ID is accepted.
create or replace function public.pandit_submit_id_selfie(p_path text)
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
    update public.pandits
    set id_selfie_path = p_path
    where user_id = (select auth.uid())
      and country = 'IN'
      and id_status in ('not_started', 'requires_input', 'review')
    returning id_selfie_path into result;
    if result is null then
        raise exception 'not_allowed' using errcode = '42501';
    end if;
    return result;
end;
$$;
revoke all on function public.pandit_submit_id_selfie(text) from public, anon;
grant execute on function public.pandit_submit_id_selfie(text) to authenticated;

-- Sends the application for review; says which part is missing if any.
-- New: at least one place to perform poojas, and in India a selfie.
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
       or (p.country = 'IN' and p.pin is null)
       or not (p.offers_home or p.offers_online) then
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
    if p.id_status = 'not_started' or p.id_status = 'requires_input'
       or (p.country = 'IN' and p.id_status <> 'verified' and p.id_selfie_path is null) then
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

-- Search: a pandit who doesn't go to homes isn't offered for home poojas.
-- (Same as 20261208000000_pandit_india.sql, plus p.offers_home.)
create or replace function public.pandit_offers(p_zip text, p_mode text, p_country text)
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
            else p.offers_home
                 and here.lat is not null and pp.lat is not null
                 and here.country = p.country
                 and public.miles_between(here.lat, here.lng, pp.lat, pp.lng)
                     <= p.service_radius_miles
          end;
$$;
revoke all on function public.pandit_offers(text, text, text) from public, anon, authenticated;
