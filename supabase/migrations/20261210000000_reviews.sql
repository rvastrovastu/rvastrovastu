-- Ratings and reviews.
--
-- How a rating is defined: after a booking is completed, the family who
-- booked it gives 1 to 5 stars and an optional comment, once per booking.
-- A pandit's rating is the average of their reviews that aren't hidden,
-- rounded to two places, with the number of reviews beside it. Only
-- completed bookings can be reviewed, so every review is from a real
-- pooja or consultation.
--
-- This migration adds:
--   * the reviewer's first name and initial, and the pooja, on each review
--   * editing your own review for 60 days
--   * the pandit's public reply
--   * hiding abusive reviews (admin), which also drops them from the rating
--   * the same reviews for consultations with the RV Astro Vastu astrologer

-- ---------- Shared ----------
-- "ritesh kumar vyas" -> "Ritesh V."; one word stays as it is.
create or replace function public.review_display_name(p_name text)
returns text
language sql immutable set search_path = ''
as $$
    select case
        when p_name is null or btrim(p_name) = '' then null
        else initcap(split_part(btrim(p_name), ' ', 1))
             || case
                    when btrim(p_name) ~ '\s'
                    then ' ' || upper(left(regexp_replace(btrim(p_name), '^.*\s', ''), 1)) || '.'
                    else ''
                end
    end;
$$;

-- ---------- Pandit reviews ----------
alter table public.pandit_reviews
    add column if not exists reviewer_name text,
    add column if not exists pooja text,
    add column if not exists updated_at timestamptz,
    add column if not exists hidden boolean not null default false,
    add column if not exists hidden_reason text,
    add column if not exists reply text,
    add column if not exists replied_at timestamptz;
alter table public.pandit_reviews drop constraint if exists pandit_reviews_reply_length;
alter table public.pandit_reviews add constraint pandit_reviews_reply_length
    check (reply is null or char_length(reply) <= 1000);

-- Fill the name and pooja from the booking. Older app builds insert
-- directly, so anything else they send (hidden, reply) is reset here.
create or replace function public.pandit_reviews_fill()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
    b record;
begin
    select name, pooja into b from public.pandit_bookings where id = new.booking_id;
    new.reviewer_name := public.review_display_name(b.name);
    new.pooja := b.pooja;
    new.comment := nullif(btrim(new.comment), '');
    new.created_at := now();
    new.updated_at := null;
    new.hidden := false;
    new.hidden_reason := null;
    new.reply := null;
    new.replied_at := null;
    return new;
end;
$$;
revoke all on function public.pandit_reviews_fill() from public, anon, authenticated;
drop trigger if exists pandit_reviews_fill on public.pandit_reviews;
create trigger pandit_reviews_fill before insert on public.pandit_reviews
    for each row execute function public.pandit_reviews_fill();

-- Names for reviews written before this migration.
update public.pandit_reviews r
set reviewer_name = public.review_display_name(b.name), pooja = b.pooja
from public.pandit_bookings b
where b.id = r.booking_id and r.reviewer_name is null;

-- The rating counts only reviews that aren't hidden, and follows edits,
-- hiding and deletes too.
create or replace function public.pandit_rating_refresh(p_pandit uuid)
returns void language sql security definer set search_path = '' as $$
    update public.pandits p
    set rating_avg = s.avg, rating_count = s.n
    from (
        select round(avg(r.rating)::numeric, 2) as avg, count(*)::int as n
        from public.pandit_reviews r
        where r.pandit_id = p_pandit and not r.hidden
    ) s
    where p.id = p_pandit;
$$;
revoke all on function public.pandit_rating_refresh(uuid) from public, anon, authenticated;

create or replace function public.pandit_reviews_rollup()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
    if tg_op = 'DELETE' then
        perform public.pandit_rating_refresh(old.pandit_id);
        return old;
    end if;
    perform public.pandit_rating_refresh(new.pandit_id);
    if tg_op = 'UPDATE' and old.pandit_id is distinct from new.pandit_id then
        perform public.pandit_rating_refresh(old.pandit_id);
    end if;
    return new;
end;
$$;
revoke all on function public.pandit_reviews_rollup() from public, anon, authenticated;
drop trigger if exists pandit_reviews_rollup on public.pandit_reviews;
create trigger pandit_reviews_rollup after insert or update or delete on public.pandit_reviews
    for each row execute function public.pandit_reviews_rollup();

-- Ratings for reviews hidden before now (none yet) and for safety.
do $$
declare
    pid uuid;
begin
    for pid in select distinct pandit_id from public.pandit_reviews where pandit_id is not null loop
        perform public.pandit_rating_refresh(pid);
    end loop;
end $$;

-- Hidden reviews aren't shown; who wrote a review never is.
drop policy if exists "Anyone reads reviews" on public.pandit_reviews;
create policy "Anyone reads reviews" on public.pandit_reviews
    for select to anon, authenticated using (not hidden);
revoke select on public.pandit_reviews from anon, authenticated;
grant select (pandit_id, rating, comment, created_at, reviewer_name, pooja,
              updated_at, reply, replied_at)
    on public.pandit_reviews to anon, authenticated;

-- Write or edit your review of a completed booking. Edits are open for
-- 60 days after the first review.
create or replace function public.save_pandit_review(
    p_booking uuid, p_rating integer, p_comment text default null)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
    b public.pandit_bookings;
    old_created timestamptz;
begin
    select * into b from public.pandit_bookings
    where id = p_booking and user_id = (select auth.uid());
    if not found then
        raise exception 'not_yours' using errcode = '42501';
    end if;
    if b.status <> 'completed' then
        raise exception 'not_completed' using errcode = '22023';
    end if;
    if p_rating is null or p_rating not between 1 and 5 then
        raise exception 'bad_rating' using errcode = '22023';
    end if;
    if char_length(coalesce(p_comment, '')) > 1000 then
        raise exception 'too_long' using errcode = '22023';
    end if;
    select created_at into old_created from public.pandit_reviews where booking_id = p_booking;
    if found then
        if old_created < now() - interval '60 days' then
            raise exception 'review_closed' using errcode = '22023';
        end if;
        update public.pandit_reviews
        set rating = p_rating, comment = nullif(btrim(p_comment), ''), updated_at = now()
        where booking_id = p_booking;
    else
        insert into public.pandit_reviews (booking_id, pandit_id, user_id, rating, comment)
        values (p_booking, b.pandit_id, (select auth.uid()), p_rating, p_comment);
    end if;
end;
$$;
revoke all on function public.save_pandit_review(uuid, integer, text) from public, anon;
grant execute on function public.save_pandit_review(uuid, integer, text) to authenticated;

-- The pandit answers a review of theirs (empty removes the reply).
create or replace function public.pandit_reply_review(p_booking uuid, p_reply text)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
    if char_length(coalesce(p_reply, '')) > 1000 then
        raise exception 'too_long' using errcode = '22023';
    end if;
    update public.pandit_reviews r
    set reply = nullif(btrim(p_reply), ''),
        replied_at = case when nullif(btrim(p_reply), '') is null then null else now() end
    where r.booking_id = p_booking
      and r.pandit_id in (select id from public.pandits where user_id = (select auth.uid()));
    if not found then
        raise exception 'not_yours' using errcode = '42501';
    end if;
end;
$$;
revoke all on function public.pandit_reply_review(uuid, text) from public, anon;
grant execute on function public.pandit_reply_review(uuid, text) to authenticated;

-- The pandit's own reviews, hidden ones included (marked).
create or replace function public.pandit_my_reviews()
returns table (booking_id uuid, rating integer, comment text, reviewer_name text,
               pooja text, created_at timestamptz, updated_at timestamptz,
               reply text, replied_at timestamptz, hidden boolean)
language sql stable security definer set search_path = ''
as $$
    select r.booking_id, r.rating, r.comment, r.reviewer_name, r.pooja, r.created_at,
           r.updated_at, r.reply, r.replied_at, r.hidden
    from public.pandit_reviews r
    join public.pandits p on p.id = r.pandit_id
    where p.user_id = (select auth.uid())
    order by r.created_at desc
    limit 200;
$$;
revoke all on function public.pandit_my_reviews() from public, anon;
grant execute on function public.pandit_my_reviews() to authenticated;

-- ---------- Consultation reviews (the RV Astro Vastu astrologer) ----------
create table if not exists public.consultation_reviews (
    id uuid primary key default gen_random_uuid(),
    -- Kept (without the link) if the family deletes their account.
    request_id uuid unique references public.consultation_requests (id) on delete set null,
    user_id uuid default auth.uid() references auth.users (id) on delete set null,
    created_at timestamptz not null default now(),
    updated_at timestamptz,
    rating integer not null check (rating between 1 and 5),
    comment text check (comment is null or char_length(comment) <= 1000),
    reviewer_name text,
    topic text,
    hidden boolean not null default false,
    hidden_reason text,
    reply text check (reply is null or char_length(reply) <= 1000),
    replied_at timestamptz
);
create index if not exists consultation_reviews_time
    on public.consultation_reviews (created_at desc);
alter table public.consultation_reviews enable row level security;
drop policy if exists "Anyone reads consultation reviews" on public.consultation_reviews;
create policy "Anyone reads consultation reviews" on public.consultation_reviews
    for select to anon, authenticated using (not hidden);
revoke all on public.consultation_reviews from anon, authenticated;
grant select (id, rating, comment, created_at, updated_at, reviewer_name, topic,
              reply, replied_at)
    on public.consultation_reviews to anon, authenticated;
grant all on public.consultation_reviews to service_role;

create or replace function public.save_consultation_review(
    p_request uuid, p_rating integer, p_comment text default null)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
    c public.consultation_requests;
    old_created timestamptz;
begin
    select * into c from public.consultation_requests
    where id = p_request and user_id = (select auth.uid());
    if not found then
        raise exception 'not_yours' using errcode = '42501';
    end if;
    if c.status <> 'completed' then
        raise exception 'not_completed' using errcode = '22023';
    end if;
    if p_rating is null or p_rating not between 1 and 5 then
        raise exception 'bad_rating' using errcode = '22023';
    end if;
    if char_length(coalesce(p_comment, '')) > 1000 then
        raise exception 'too_long' using errcode = '22023';
    end if;
    select created_at into old_created from public.consultation_reviews where request_id = p_request;
    if found then
        if old_created < now() - interval '60 days' then
            raise exception 'review_closed' using errcode = '22023';
        end if;
        update public.consultation_reviews
        set rating = p_rating, comment = nullif(btrim(p_comment), ''), updated_at = now()
        where request_id = p_request;
    else
        insert into public.consultation_reviews
            (request_id, user_id, rating, comment, reviewer_name, topic)
        values (p_request, (select auth.uid()), p_rating, nullif(btrim(p_comment), ''),
                public.review_display_name(c.name), c.topic);
    end if;
end;
$$;
revoke all on function public.save_consultation_review(uuid, integer, text) from public, anon;
grant execute on function public.save_consultation_review(uuid, integer, text) to authenticated;

-- The RV Astro Vastu astrologer's rating, like a pandit's.
create or replace function public.house_rating()
returns table (rating_avg numeric, rating_count integer)
language sql stable security definer set search_path = ''
as $$
    select round(avg(rating)::numeric, 2), count(*)::int
    from public.consultation_reviews where not hidden;
$$;
revoke all on function public.house_rating() from public;
grant execute on function public.house_rating() to anon, authenticated;

-- ---------- The family's own reviews (to show and edit them) ----------
create or replace function public.my_reviews()
returns table (kind text, id uuid, rating integer, comment text,
               created_at timestamptz, editable boolean)
language sql stable security definer set search_path = ''
as $$
    select 'pandit', r.booking_id, r.rating, r.comment, r.created_at,
           r.created_at > now() - interval '60 days'
    from public.pandit_reviews r where r.user_id = (select auth.uid())
    union all
    select 'consultation', r.request_id, r.rating, r.comment, r.created_at,
           r.created_at > now() - interval '60 days'
    from public.consultation_reviews r
    where r.user_id = (select auth.uid()) and r.request_id is not null;
$$;
revoke all on function public.my_reviews() from public, anon;
grant execute on function public.my_reviews() to authenticated;

-- ---------- Admin ----------
create or replace function public.admin_reviews()
returns table (kind text, id uuid, subject text, rating integer, comment text,
               reviewer_name text, created_at timestamptz, hidden boolean,
               hidden_reason text, reply text)
language sql stable security definer set search_path = ''
as $$
    select * from (
        select 'pandit'::text, r.booking_id, p.display_name, r.rating, r.comment,
               r.reviewer_name, r.created_at, r.hidden, r.hidden_reason, r.reply
        from public.pandit_reviews r
        left join public.pandits p on p.id = r.pandit_id
        union all
        select 'consultation', r.id, 'RV Astro Vastu', r.rating, r.comment,
               r.reviewer_name, r.created_at, r.hidden, r.hidden_reason, r.reply
        from public.consultation_reviews r
    ) a
    where (select public.is_app_admin())
    order by 7 desc
    limit 300;
$$;
revoke all on function public.admin_reviews() from public, anon;
grant execute on function public.admin_reviews() to authenticated;

-- Hide a review (abuse, personal details, not about the service) or show
-- it again. A hidden review doesn't count toward the rating.
create or replace function public.admin_hide_review(
    p_kind text, p_id uuid, p_hidden boolean, p_reason text default null)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
    if not (select public.is_app_admin()) then
        raise exception 'not_admin' using errcode = '42501';
    end if;
    if p_kind = 'pandit' then
        update public.pandit_reviews
        set hidden = p_hidden, hidden_reason = case when p_hidden then nullif(btrim(p_reason), '') end
        where booking_id = p_id;
    elsif p_kind = 'consultation' then
        update public.consultation_reviews
        set hidden = p_hidden, hidden_reason = case when p_hidden then nullif(btrim(p_reason), '') end
        where id = p_id;
    else
        raise exception 'bad_kind' using errcode = '22023';
    end if;
    if not found then
        raise exception 'not_found' using errcode = '22023';
    end if;
end;
$$;
revoke all on function public.admin_hide_review(text, uuid, boolean, text) from public, anon;
grant execute on function public.admin_hide_review(text, uuid, boolean, text) to authenticated;

-- RV Astro Vastu answers a consultation review.
create or replace function public.admin_reply_consultation_review(p_id uuid, p_reply text)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
    if not (select public.is_app_admin()) then
        raise exception 'not_admin' using errcode = '42501';
    end if;
    if char_length(coalesce(p_reply, '')) > 1000 then
        raise exception 'too_long' using errcode = '22023';
    end if;
    update public.consultation_reviews
    set reply = nullif(btrim(p_reply), ''),
        replied_at = case when nullif(btrim(p_reply), '') is null then null else now() end
    where id = p_id;
    if not found then
        raise exception 'not_found' using errcode = '22023';
    end if;
end;
$$;
revoke all on function public.admin_reply_consultation_review(uuid, text) from public, anon;
grant execute on function public.admin_reply_consultation_review(uuid, text) to authenticated;
