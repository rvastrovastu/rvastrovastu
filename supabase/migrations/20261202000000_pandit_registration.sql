-- ============================================
-- PANDIT REGISTRATION AND VERIFICATION
-- ============================================
--
-- A pandit applies in 8 steps (account, about you, training, current work
-- and references, identity, address, poojas and hours, payouts and
-- agreements). Verification:
--   identity   Stripe Identity: government ID + matching selfie
--              (pandit-identity function and the Stripe webhook set it)
--   address    matched automatically when the address on the ID equals
--              the home address; otherwise a proof-of-address document in
--              the private pandit-docs bucket, reviewed by an admin
--   references checked by an admin (phone call, optional video call)
-- An admin can approve only a submitted application whose identity and
-- address are verified.

-- ---------- Profile details the pandit writes ----------
alter table public.pandits
    add column if not exists legal_name text
        check (legal_name is null or char_length(legal_name) between 2 and 120),
    add column if not exists date_of_birth date,
    add column if not exists street text
        check (street is null or char_length(street) between 3 and 200),
    add column if not exists city text
        check (city is null or char_length(city) between 2 and 80),
    add column if not exists state text
        check (state is null or state ~ '^[A-Z]{2}$'),
    add column if not exists photo_path text
        check (photo_path is null or char_length(photo_path) <= 300),
    add column if not exists training text
        check (training in ('gurukul', 'university', 'family', 'temple', 'other')),
    add column if not exists institution text
        check (institution is null or char_length(institution) <= 200),
    add column if not exists qualification text
        check (qualification in ('acharya', 'shastri', 'vedacharya', 'other', 'none')),
    add column if not exists specialities text[] not null default '{}'
        check (cardinality(specialities) <= 20),
    add column if not exists certificate_paths text[] not null default '{}'
        check (cardinality(certificate_paths) <= 6),
    add column if not exists current_work text
        check (current_work in ('temple', 'independent', 'other_job')),
    add column if not exists temple_name text
        check (temple_name is null or char_length(temple_name) <= 120),
    add column if not exists temple_role text
        check (temple_role is null or char_length(temple_role) <= 80),
    add column if not exists temple_since integer
        check (temple_since is null or temple_since between 1950 and 2100),
    add column if not exists free_days text
        check (free_days in ('weekends', 'any', 'weekdays')),
    -- [{"name": "...", "phone": "...", "relation": "..."}]
    add column if not exists referees jsonb not null default '[]'
        check (jsonb_typeof(referees) = 'array' and jsonb_array_length(referees) <= 3);

-- ---------- Verification, set only by the server and admins ----------
alter table public.pandits
    add column if not exists id_status text not null default 'not_started'
        check (id_status in ('not_started', 'pending', 'processing', 'verified',
                             'requires_input', 'review')),
    add column if not exists id_session_id text,
    add column if not exists id_verified_name text,
    add column if not exists id_verified_at timestamptz,
    add column if not exists id_note text,
    add column if not exists address_status text not null default 'not_started'
        check (address_status in ('not_started', 'id_match', 'submitted',
                                  'verified', 'rejected')),
    add column if not exists address_doc_path text,
    add column if not exists address_doc_type text
        check (address_doc_type in ('utility', 'lease', 'bank', 'government')),
    add column if not exists address_note text,
    add column if not exists referees_checked boolean not null default false,
    add column if not exists submitted_at timestamptz,
    add column if not exists terms_accepted_at timestamptz;

-- Sign-up can't arrive already verified or submitted.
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
        and address_status = 'not_started'
        and address_doc_path is null
        and referees_checked = false
        and submitted_at is null
        and terms_accepted_at is null
        and (select public.is_full_account())
    );

grant update (legal_name, date_of_birth, street, city, state, photo_path,
    training, institution, qualification, specialities, certificate_paths,
    current_work, temple_name, temple_role, temple_since, free_days, referees)
    on public.pandits to authenticated;

-- ---------- Files ----------
-- pandit-photos (public): <user id>/photo.jpg, shown to families.
-- pandit-docs (private): <user id>/address-….jpg, <user id>/cert-….jpg;
-- only the pandit and admins can open them.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
    ('pandit-photos', 'pandit-photos', true, 2097152,
     array['image/jpeg', 'image/png', 'image/webp']),
    ('pandit-docs', 'pandit-docs', false, 8388608,
     array['image/jpeg', 'image/png', 'image/webp', 'application/pdf'])
on conflict (id) do nothing;

drop policy if exists "Pandits read their files" on storage.objects;
create policy "Pandits read their files"
    on storage.objects for select to authenticated
    using (bucket_id in ('pandit-photos', 'pandit-docs')
           and ((storage.foldername(name))[1] = (select auth.uid())::text
                or (select public.is_app_admin())));

drop policy if exists "Pandits upload their files" on storage.objects;
create policy "Pandits upload their files"
    on storage.objects for insert to authenticated
    with check (bucket_id in ('pandit-photos', 'pandit-docs')
                and (storage.foldername(name))[1] = (select auth.uid())::text
                and (select public.is_full_account()));

drop policy if exists "Pandits replace their files" on storage.objects;
create policy "Pandits replace their files"
    on storage.objects for update to authenticated
    using (bucket_id in ('pandit-photos', 'pandit-docs')
           and (storage.foldername(name))[1] = (select auth.uid())::text)
    with check (bucket_id in ('pandit-photos', 'pandit-docs')
                and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Pandits remove their files" on storage.objects;
create policy "Pandits remove their files"
    on storage.objects for delete to authenticated
    using (bucket_id in ('pandit-photos', 'pandit-docs')
           and (storage.foldername(name))[1] = (select auth.uid())::text);

-- ---------- The pandit's steps ----------
-- Proof of address, when the address on the ID doesn't match.
create or replace function public.pandit_submit_address_doc(p_path text, p_type text)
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
    set address_doc_path = p_path,
        address_doc_type = p_type,
        address_status = 'submitted',
        address_note = null
    where user_id = (select auth.uid())
      and address_status in ('not_started', 'submitted', 'rejected')
    returning address_status into result;
    if result is null then
        select address_status into result from public.pandits
        where user_id = (select auth.uid());
    end if;
    return result;
end;
$$;
revoke all on function public.pandit_submit_address_doc(text, text) from public, anon;
grant execute on function public.pandit_submit_address_doc(text, text) to authenticated;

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
       or p.city is null or p.state is null or cardinality(p.languages) = 0 then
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
    update public.pandits
    set submitted_at = coalesce(submitted_at, now()), terms_accepted_at = now()
    where id = p.id
    returning submitted_at into p.submitted_at;
    return p.submitted_at;
end;
$$;
revoke all on function public.pandit_submit_application() from public, anon;
grant execute on function public.pandit_submit_application() to authenticated;

-- ---------- Admin ----------
-- Approval needs a submitted application with identity and address verified.
create or replace function public.admin_set_pandit_status(
    p_pandit uuid, p_status text, p_note text default null)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
    p public.pandits;
begin
    if not (select public.is_app_admin()) then
        raise exception 'not_admin' using errcode = '42501';
    end if;
    if p_status not in ('pending', 'approved', 'suspended') then
        raise exception 'bad_status' using errcode = '22023';
    end if;
    select * into p from public.pandits where id = p_pandit;
    if p_status = 'approved' and (
        p.submitted_at is null
        or p.id_status <> 'verified'
        or p.address_status not in ('id_match', 'verified')) then
        raise exception 'not_verified' using errcode = '22023';
    end if;
    update public.pandits set status = p_status, admin_note = p_note where id = p_pandit;
end;
$$;
revoke all on function public.admin_set_pandit_status(uuid, text, text) from public, anon;
grant execute on function public.admin_set_pandit_status(uuid, text, text) to authenticated;

-- Address document verdict, references checked, or a manual identity
-- decision after Stripe flagged a mismatch for review.
create or replace function public.admin_review_pandit(
    p_pandit uuid,
    p_address_status text default null,
    p_referees_checked boolean default null,
    p_id_status text default null,
    p_note text default null)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
    if not (select public.is_app_admin()) then
        raise exception 'not_admin' using errcode = '42501';
    end if;
    if p_address_status is not null and p_address_status not in ('verified', 'rejected') then
        raise exception 'bad_status' using errcode = '22023';
    end if;
    if p_id_status is not null and p_id_status not in ('verified', 'requires_input') then
        raise exception 'bad_status' using errcode = '22023';
    end if;
    update public.pandits set
        address_status = coalesce(p_address_status, address_status),
        address_note = case when p_address_status is not null then p_note else address_note end,
        referees_checked = coalesce(p_referees_checked, referees_checked),
        id_status = case
            -- A manual decision only after Stripe's own check finished.
            when p_id_status is not null and id_status in ('review', 'verified', 'requires_input')
                then p_id_status
            else id_status end,
        id_note = case when p_id_status is not null then p_note else id_note end,
        id_verified_at = case when p_id_status = 'verified' then coalesce(id_verified_at, now())
                              else id_verified_at end
    where id = p_pandit;
end;
$$;
revoke all on function public.admin_review_pandit(uuid, text, boolean, text, text) from public, anon;
grant execute on function public.admin_review_pandit(uuid, text, boolean, text, text) to authenticated;

-- ---------- Search shows the photo ----------
drop function if exists public.search_pandits(text, text, text);
create function public.search_pandits(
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
    duration_minutes integer,
    photo_path text,
    qualification text,
    specialities text[]
)
language sql stable security definer set search_path = ''
as $$
    with here as (select z.lat, z.lng from public.zip_codes z where z.zip = p_zip)
    select p.id, p.display_name, p.bio, p.languages, p.traditions,
           p.years_experience, p.rating_avg, p.rating_count, p.time_zone,
           pz.city, pz.state,
           round(public.miles_between(here.lat, here.lng, pz.lat, pz.lng)::numeric, 1),
           s.id, s.price_cents, s.duration_minutes,
           p.photo_path, p.qualification, p.specialities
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
