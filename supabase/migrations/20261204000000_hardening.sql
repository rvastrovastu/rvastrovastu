-- Hardening after the December review:
--   1. Account deletion works for pandits and families; bookings stay
--      (anonymized) so the other side keeps its records.
--   2. A verified pandit can't change the name or date of birth on their
--      ID; changing the home address needs a new proof and a new review.
--   3. Pandits are paid after the pooja (separate transfer), tracked here.
--   4. At most two unpaid booking holds per account at a time.
--   5. Guest AI questions are counted per network too.
--   6. Reviews no longer show who wrote them.

-- Payout tracking (section 3), first because functions below read it.
alter table public.pandit_bookings add column if not exists transfer_id text;
alter table public.pandit_bookings add column if not exists paid_out_at timestamptz;
alter table public.pandit_bookings add column if not exists payout_cents integer
    check (payout_cents is null or payout_cents >= 0);
alter table public.pandit_bookings add column if not exists payout_reversed_cents integer
    not null default 0 check (payout_reversed_cents >= 0);

-- ---------- 1. Account deletion ----------
alter table public.pandit_bookings alter column user_id drop not null;
alter table public.pandit_bookings drop constraint if exists pandit_bookings_user_id_fkey;
alter table public.pandit_bookings add constraint pandit_bookings_user_id_fkey
    foreign key (user_id) references auth.users (id) on delete set null;

alter table public.pandit_bookings alter column pandit_id drop not null;
alter table public.pandit_bookings drop constraint if exists pandit_bookings_pandit_id_fkey;
alter table public.pandit_bookings add constraint pandit_bookings_pandit_id_fkey
    foreign key (pandit_id) references public.pandits (id) on delete set null;

-- Reviews stay when the family's account goes (without the link to them).
alter table public.pandit_reviews alter column user_id drop not null;
alter table public.pandit_reviews drop constraint if exists pandit_reviews_user_id_fkey;
alter table public.pandit_reviews add constraint pandit_reviews_user_id_fkey
    foreign key (user_id) references auth.users (id) on delete set null;

-- What stops an account from being deleted right now (empty: nothing).
--   upcoming_bookings  the family has poojas booked that haven't happened
--   upcoming_poojas    the pandit has accepted or open requests to come
--   payouts_pending    the pandit still has money on its way to them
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
        then 'payouts_pending' end
    ], null);
$$;
revoke all on function public.account_deletion_blockers() from public, anon;
grant execute on function public.account_deletion_blockers() to authenticated;

create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
    uid uuid := auth.uid();
    blockers text[];
begin
    if uid is null then
        raise exception 'Not signed in' using errcode = '42501';
    end if;
    blockers := public.account_deletion_blockers();
    if cardinality(blockers) > 0 then
        raise exception 'account_has_active_bookings'
            using errcode = 'P0001', detail = array_to_string(blockers, ',');
    end if;

    -- Holds that were never paid are released.
    update public.consultation_requests
    set status = 'cancelled'
    where user_id = uid and status = 'requested';
    update public.pandit_bookings
    set status = 'cancelled', cancelled_by = 'system'
    where user_id = uid and status in ('pending_payment', 'due');

    -- Every booking keeps its dates, length and payment; the personal
    -- details go.
    update public.consultation_requests
    set name = 'Deleted account',
        phone = 'deleted',
        email = null,
        question = null,
        birth_details = null
    where user_id = uid;
    update public.pandit_bookings
    set name = 'Deleted account',
        phone = 'deleted',
        email = null,
        address = case when mode = 'online' then null else 'Deleted account' end,
        ship_prasad = false,
        notes = null,
        sankalp = '[]'::jsonb,
        issue = case when issue is null then null else 'Removed with the account' end
    where user_id = uid;

    -- The pandit's own row goes with the account (hours, poojas, reviews of
    -- them); their past bookings stay for the families, without the link.
    delete from auth.users where id = uid;
end;
$$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- The family's bookings may outlive the pandit's account.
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
            'reviewed', exists (select 1 from public.pandit_reviews r
                                where r.booking_id = b.id))
    from public.pandit_bookings b
    left join public.pandits p on p.id = b.pandit_id
    where b.user_id = (select auth.uid())
    order by b.slot_start desc
    limit 100;
$$;
revoke all on function public.my_pandit_bookings() from public, anon;
grant execute on function public.my_pandit_bookings() to authenticated;

-- ---------- 2. Verified details stay verified ----------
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
            or new.date_of_birth is distinct from old.date_of_birth) then
        raise exception 'identity_locked' using errcode = '42501';
    end if;
    if old.address_status in ('id_match', 'submitted', 'verified')
       and (new.street is distinct from old.street
            or new.city is distinct from old.city
            or new.state is distinct from old.state
            or new.zip is distinct from old.zip) then
        -- A new address needs a new proof; a listed pandit is reviewed again.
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
drop trigger if exists pandits_keep_verified on public.pandits;
create trigger pandits_keep_verified before update on public.pandits
    for each row execute function public.pandits_keep_verified();

-- ---------- 3. Paying pandits after the pooja ----------
-- The family is charged when the pandit accepts; the pandit's share is
-- transferred after the pooja (24 hours later unless a problem is
-- reported), so a no-show never leaves with the money.

-- The pandit sees when each pooja's money was sent.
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
    payout_cents integer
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
           b.paid_out_at, b.payout_cents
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

-- ---------- 4. Unpaid holds ----------
-- Each unpaid hold blocks the pandit's time for up to 40 minutes; two at a
-- time per account is plenty for a family and stops calendar flooding.
create or replace function public.pandit_bookings_limit_holds()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    if new.status = 'pending_payment' and new.user_id is not null and (
        select count(*) from public.pandit_bookings b
        where b.user_id = new.user_id
          and b.status = 'pending_payment'
          and b.created_at > now() - interval '40 minutes') >= 2 then
        raise exception 'too_many_holds' using errcode = '22023';
    end if;
    return new;
end;
$$;
revoke all on function public.pandit_bookings_limit_holds() from public, anon, authenticated;
drop trigger if exists pandit_bookings_limit_holds on public.pandit_bookings;
create trigger pandit_bookings_limit_holds before insert on public.pandit_bookings
    for each row execute function public.pandit_bookings_limit_holds();

-- ---------- 5. Guest AI questions per network ----------
-- A salted hash of the network address (never the address itself), so
-- new guest sessions from one place share the free questions.
alter table public.ai_questions add column if not exists net_hash text;
create index if not exists ai_questions_net_time
    on public.ai_questions (net_hash, created_at desc) where net_hash is not null;

-- ---------- 6. Reviews without who wrote them ----------
revoke select on public.pandit_reviews from anon, authenticated;
grant select (pandit_id, rating, comment, created_at) on public.pandit_reviews
    to anon, authenticated;
