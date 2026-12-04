-- Permission checks run in CI after all migrations. Every block must
-- behave as its comment says, or the script stops with an error.
\set ON_ERROR_STOP 1

insert into auth.users values
    ('11111111-1111-1111-1111-111111111111', false),
    ('22222222-2222-2222-2222-222222222222', false);

set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';

insert into public.consultation_requests
    (topic, duration_minutes, slot_start, mode, name, phone)
values
    ('kundli', 60, date_trunc('hour', now()) + interval '2 days',
     'phone', 'A', '+1 214 555 0182');

-- Currency follows the phone number, not the app.
do $$ begin
    if (select currency from public.consultation_requests limit 1) <> 'usd' then
        raise exception 'currency rule broken';
    end if;
end $$;

-- A user cannot write payment fields.
do $$ begin
    begin
        insert into public.consultation_requests
            (topic, duration_minutes, slot_start, mode, name, phone, amount_paid)
        values ('kundli', 30, date_trunc('hour', now()) + interval '3 days',
                'phone', 'A', '+1 214 555 0182', 1900);
        raise exception 'payment field write allowed';
    exception when insufficient_privilege then null;
    end;
end $$;

-- An overlapping booking is refused.
do $$ begin
    begin
        insert into public.consultation_requests
            (topic, duration_minutes, slot_start, mode, name, phone)
        values ('kundli', 30, date_trunc('hour', now()) + interval '2 days 30 minutes',
                'phone', 'A', '+1 214 555 0182');
        raise exception 'overlap allowed';
    exception when exclusion_violation then null;
    end;
end $$;

-- User B sees nothing of user A's.
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    if (select count(*) from public.consultation_requests) <> 0 then
        raise exception 'user B can read user A bookings';
    end if;
end $$;

-- Logged-out visitors read nothing.
reset role;
set role anon;
do $$ begin
    begin
        perform 1 from public.consultation_requests;
        raise exception 'anon can read bookings';
    exception when insufficient_privilege then null;
    end;
end $$;

reset role;
\echo 'RLS checks passed'

-- ---------- Audit trail ----------
reset role;
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';

-- App users cannot read or write the audit log.
do $$ begin
    begin
        perform 1 from public.audit_log;
        raise exception 'audit log readable by users';
    exception when insufficient_privilege then null;
    end;
    begin
        insert into public.audit_log (table_name, row_id, action, actor_role)
        values ('x', 'x', 'insert', 'x');
        raise exception 'audit log writable by users';
    exception when insufficient_privilege then null;
    end;
end $$;

reset role;

-- The booking made above was logged, with the user as actor and no
-- contact details.
do $$ begin
    if not exists (
        select 1 from public.audit_log
        where table_name = 'consultation_requests' and action = 'insert'
          and actor_id = '11111111-1111-1111-1111-111111111111'
          and changes ->> 'phone' = 'changed'
          and changes::text not like '%555%'
    ) then
        raise exception 'booking insert not audited';
    end if;
end $$;

-- A payment update by the service role is logged with old and new status.
set request.jwt.claims = '{"role":"service_role"}';
set request.jwt.claim.sub = '';
update public.consultation_requests
set status = 'paid', amount_paid = 3500, paid_at = now()
where id = (select id from public.consultation_requests order by created_at limit 1);
do $$ begin
    if not exists (
        select 1 from public.audit_log
        where action = 'update' and actor_role = 'service_role'
          and changes -> 'status' ->> 1 = 'paid'
          and changes -> 'amount_paid' ->> 1 = '3500'
    ) then
        raise exception 'payment update not audited';
    end if;
end $$;
reset request.jwt.claims;

-- ---------- Vastu plan sync ----------
insert into auth.users values ('33333333-3333-3333-3333-333333333333', true);
reset request.jwt.claims;
set role authenticated;

-- An email account saves a plan and its picture in its own folder.
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
insert into public.vastu_layouts (id, layout) values ('p1', '{"name":"Home"}');
insert into storage.objects (bucket_id, name)
values ('vastu-plans', '11111111-1111-1111-1111-111111111111/p1_1.jpg');

-- It cannot put a picture in someone else's folder.
do $$ begin
    begin
        insert into storage.objects (bucket_id, name)
        values ('vastu-plans', '22222222-2222-2222-2222-222222222222/x.jpg');
        raise exception 'wrote into another folder';
    exception when insufficient_privilege then null;
    end;
end $$;

-- Another account sees neither the plan nor the picture.
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    if exists (select 1 from public.vastu_layouts)
       or exists (select 1 from storage.objects where bucket_id = 'vastu-plans') then
        raise exception 'plan visible to another account';
    end if;
end $$;

-- A guest cannot store plans in the cloud.
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
do $$ begin
    begin
        insert into public.vastu_layouts (id, layout) values ('g1', '{}');
        raise exception 'guest stored a plan';
    exception when insufficient_privilege then null;
    end;
end $$;

-- Anonymous visitors have no access at all.
reset role;
set role anon;
do $$ begin
    begin
        perform 1 from public.vastu_layouts;
        raise exception 'anon read plans';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;

-- ============ Book a Pandit ============
-- 4444 = a pandit, 5555 = a family, 6666 = the admin; 3333 is a guest.
insert into auth.users values
    ('44444444-4444-4444-4444-444444444444', false),
    ('55555555-5555-5555-5555-555555555555', false),
    ('66666666-6666-6666-6666-666666666666', false);
insert into public.app_admins values ('66666666-6666-6666-6666-666666666666');
insert into public.zip_codes values ('75201', 32.7904, -96.8044, 'Dallas', 'TX'),
    ('75038', 32.8735, -96.9947, 'Irving', 'TX'), ('10001', 40.7484, -73.9967, 'New York', 'NY')
    on conflict do nothing;

-- A guest cannot sign up as a pandit.
set role authenticated;
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
do $$ begin
    begin
        insert into public.pandits (display_name, phone, zip) values ('G', '5551234567', '75201');
        raise exception 'guest became a pandit';
    exception when insufficient_privilege then null;
    end;
end $$;

-- A pandit signs up as pending and cannot approve themselves or turn on payouts.
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
insert into public.pandits (display_name, phone, zip, languages)
    values ('Pt Sharma', '5551234567', '75038', '{hi,en}');
do $$ begin
    begin
        update public.pandits set status = 'approved';
        raise exception 'pandit approved themselves';
    exception when insufficient_privilege then null;
    end;
    begin
        update public.pandits set payouts_enabled = true;
        raise exception 'pandit enabled payouts';
    exception when insufficient_privilege then null;
    end;
end $$;
update public.pandits set bio = 'Vedic priest, 20 years';
insert into public.pandit_services (pandit_id, pooja, price_cents, duration_minutes)
    values (public.my_pandit_id(), 'satyanarayan', 25100, 120);
insert into public.pandit_hours (pandit_id, weekday, start_minute, end_minute)
    select public.my_pandit_id(), d, 480, 1200 from generate_series(1, 7) d;

-- Not listed until approved and able to be paid.
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if exists (select 1 from public.search_pandits('75201', 'satyanarayan')) then
        raise exception 'unapproved pandit listed';
    end if;
    if exists (select 1 from public.admin_pandits()) then
        raise exception 'non-admin saw the pandit list';
    end if;
    begin
        perform public.admin_set_pandit_status(
            (select id from public.search_pandits('75201', 'satyanarayan') limit 1), 'approved');
    exception when insufficient_privilege then null;
    end;
end $$;

-- Registration: the pandit can't mark themselves verified or submitted.
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    begin
        update public.pandits set id_status = 'verified';
        raise exception 'pandit verified their own identity';
    exception when insufficient_privilege then null;
    end;
    begin
        update public.pandits set address_status = 'verified';
        raise exception 'pandit verified their own address';
    exception when insufficient_privilege then null;
    end;
    begin
        update public.pandits set submitted_at = now();
        raise exception 'pandit set submitted_at directly';
    exception when insufficient_privilege then null;
    end;
    begin
        perform public.pandit_submit_application();
        raise exception 'incomplete application accepted';
    exception when invalid_parameter_value then null;
    end;
    begin
        perform public.pandit_submit_address_doc('55555555-5555-5555-5555-555555555555/x.jpg', 'utility');
        raise exception 'address document in someone else''s folder accepted';
    exception when invalid_parameter_value then null;
    end;
end $$;
update public.pandits set legal_name = 'Ramesh Kumar Sharma', date_of_birth = '1979-03-14',
    street = '1820 W Northgate Dr', city = 'Irving', state = 'TX', training = 'gurukul',
    current_work = 'temple', temple_name = 'DFW Hindu Temple',
    referees = '[{"name":"A","phone":"9725550177"},{"name":"B","phone":"4695550120"}]';
do $$ begin
    if public.pandit_submit_address_doc('44444444-4444-4444-4444-444444444444/address-1.jpg', 'utility')
       <> 'submitted' then
        raise exception 'address document not recorded';
    end if;
    -- Identity not started yet.
    begin
        perform public.pandit_submit_application();
        raise exception 'application without identity accepted';
    exception when invalid_parameter_value then null;
    end;
end $$;

-- Private documents: the owner and admins only.
reset role;
insert into storage.objects (bucket_id, name, owner) values
    ('pandit-docs', '44444444-4444-4444-4444-444444444444/address-1.jpg',
     '44444444-4444-4444-4444-444444444444');
set role authenticated;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if exists (select 1 from storage.objects where bucket_id = 'pandit-docs') then
        raise exception 'family read a pandit''s address document';
    end if;
end $$;
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
do $$ begin
    if not exists (select 1 from storage.objects where bucket_id = 'pandit-docs') then
        raise exception 'admin cannot open the address document';
    end if;
    -- Not approvable before verification.
    begin
        perform public.admin_set_pandit_status((select id from public.admin_pandits() limit 1), 'approved');
        raise exception 'unverified pandit approved';
    exception when invalid_parameter_value then null;
    end;
end $$;

-- Stripe Identity verifies the ID (the server writes this); the pandit submits.
reset role;
update public.pandits set id_status = 'verified', id_verified_name = 'RAMESH KUMAR SHARMA',
    id_verified_at = now();
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    if public.pandit_submit_application() is null then
        raise exception 'complete application refused';
    end if;
end $$;

-- Admin: address document accepted, references checked, then approval.
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
select public.admin_review_pandit((select id from public.admin_pandits() limit 1),
    p_address_status => 'verified', p_referees_checked => true);
select public.admin_set_pandit_status((select id from public.admin_pandits() limit 1), 'approved');
reset role;
update public.pandits set payouts_enabled = true;  -- Stripe says the account is ready
set role authenticated;

-- A family nearby finds the pandit; far away or another language does not.
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if (select count(*) from public.search_pandits('75201', 'satyanarayan')) <> 1 then
        raise exception 'nearby pandit not found';
    end if;
    if exists (select 1 from public.search_pandits('10001', 'satyanarayan'))
       or exists (select 1 from public.search_pandits('75201', 'satyanarayan', 'ta'))
       or exists (select 1 from public.search_pandits('75201', 'havan')) then
        raise exception 'search filter broken';
    end if;
    if (select phone from public.pandits limit 1) is not null then
        raise exception 'family read the pandit''s phone';
    end if;
end $$;

-- Booking: price and commission come from the server; slot rules hold.
do $$
declare
    svc uuid := (select service_id from public.search_pandits('75201', 'satyanarayan'));
    at10 timestamptz := ((current_date + 3)::timestamp + time '10:00') at time zone 'America/Chicago';
    b public.pandit_bookings;
begin
    b := public.create_pandit_booking(svc, at10, 'Family', '2145550101', 'f@example.com',
        '1 Main St, Dallas TX', '75201', null, '{email,sms}', 'monthly');
    if b.status <> 'pending_payment' or b.price_cents <> 25100 or b.fee_cents <> 3765 then
        raise exception 'booking price or status wrong: %', row_to_json(b);
    end if;
    begin
        perform public.create_pandit_booking(svc, at10 + interval '1 hour', 'X', '2145550101',
            null, '2 Main St, Dallas TX', '75201', null, null, 'none');
        raise exception 'double booking allowed';
    exception when exclusion_violation then null;
    end;
    begin
        perform public.create_pandit_booking(svc, at10 + interval '1 day 9 hours', 'X',
            '2145550101', null, '2 Main St, Dallas TX', '75201', null, null, 'none');
        raise exception 'booking outside hours allowed';
    exception when invalid_parameter_value then null;
    end;
    begin
        perform public.create_pandit_booking(svc, now() + interval '2 hours', 'X',
            '2145550101', null, '2 Main St, Dallas TX', '75201', null, null, 'none');
        raise exception 'booking without notice allowed';
    exception when invalid_parameter_value then null;
    end;
    begin
        update public.pandit_bookings set status = 'completed';
        raise exception 'family changed booking status';
    exception when insufficient_privilege then null;
    end;
end $$;

-- The pandit doesn't see the address or phone until they accept.
reset role;
update public.pandit_bookings set status = 'requested';
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    if (select count(*) from public.pandit_inbox()) <> 1 then
        raise exception 'pandit inbox empty';
    end if;
    if (select address from public.pandit_inbox()) is not null
       or (select phone from public.pandit_inbox()) is not null then
        raise exception 'address shown before accepting';
    end if;
    if exists (select 1 from public.pandit_bookings) then
        raise exception 'pandit read the bookings table directly';
    end if;
end $$;
reset role;
update public.pandit_bookings set status = 'accepted',
    slot_start = now() - interval '3 hours', slot_end = now() - interval '1 hour';
set role authenticated;
do $$ begin
    if (select address from public.pandit_inbox()) is null then
        raise exception 'address hidden after accepting';
    end if;
    perform public.pandit_set_vidhi_step((select id from public.pandit_inbox()), 4);
end $$;

-- Other accounts can't move the live vidhi or see the booking.
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    perform public.pandit_set_vidhi_step((select id from public.pandit_bookings limit 1), 9);
    if exists (select 1 from public.pandit_bookings) then
        raise exception 'stranger saw a pandit booking';
    end if;
end $$;

-- Reviews only after the pooja is completed.
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if (select count(*) from public.my_pandit_bookings()) <> 1
       or (select b ->> 'pandit_phone' from public.my_pandit_bookings() b) is null
       or (select b ? 'payment_intent_id' from public.my_pandit_bookings() b) then
        raise exception 'my_pandit_bookings wrong';
    end if;
    if (select vidhi_step from public.pandit_bookings) <> 4 then
        raise exception 'vidhi step not saved or changed by a stranger';
    end if;
    begin
        insert into public.pandit_reviews (booking_id, pandit_id, rating)
            select id, pandit_id, 5 from public.pandit_bookings;
        raise exception 'review before completion';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;
update public.pandit_bookings set status = 'completed';
set role authenticated;
insert into public.pandit_reviews (booking_id, pandit_id, rating, comment)
    select id, pandit_id, 4, 'Very good' from public.pandit_bookings;
reset role;
do $$ begin
    if (select rating_count from public.pandits) <> 1
       or (select rating_avg from public.pandits) <> 4 then
        raise exception 'rating not rolled up';
    end if;
    -- The monthly booking's next date is created once, as 'due'.
    declare first_run int; second_run int; due int;
    begin
        select count(*) into first_run from public.pandit_spawn_repeats();
        select count(*) into second_run from public.pandit_spawn_repeats();
        select count(*) into due from public.pandit_bookings where status = 'due';
        if first_run <> 1 or second_run <> 0 or due <> 1 then
            raise exception 'monthly repeat not created exactly once: % % %',
                first_run, second_run, due;
        end if;
    end;
end $$;

-- Families can't run the repeat job; guests and visitors can't search contact data.
set role authenticated;
do $$ begin
    begin
        perform public.pandit_spawn_repeats();
        raise exception 'user ran the repeat job';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;
set role anon;
do $$ begin
    if (select count(*) from public.search_pandits('75201', 'satyanarayan')) <> 1 then
        raise exception 'visitors cannot search';
    end if;
    begin
        perform 1 from public.pandit_bookings;
        raise exception 'anon read pandit bookings';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;

-- ---------- Pandit tab: online poojas, sankalp, prices, top pandits ----------
-- Not online yet: online search is empty and an online booking is refused.
set role authenticated;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if exists (select 1 from public.search_pandits('10001', 'satyanarayan', null, 'online')) then
        raise exception 'pandit listed online without offering it';
    end if;
    begin
        perform public.create_pandit_booking(
            (select service_id from public.search_pandits('75201', 'satyanarayan')),
            ((current_date + 5)::timestamp + time '10:00') at time zone 'America/Chicago',
            'Family', '2145550101', 'f@example.com', null, null, null, '{email}', 'none',
            'online');
        raise exception 'online booking allowed without online price';
    exception when invalid_parameter_value then null;
    end;
end $$;

-- The pandit turns on online poojas with a price; they can't set a bad link.
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
update public.pandits set offers_online = true, video_link = 'https://meet.example.com/ramesh';
update public.pandit_services set online_price_cents = 15100 where pooja = 'satyanarayan';
do $$ begin
    begin
        update public.pandits set video_link = 'javascript:alert(1)';
        raise exception 'bad video link accepted';
    exception when check_violation then null;
    end;
end $$;

-- Anyone finds the pandit online from any ZIP (or none), at the online price.
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$
declare
    svc uuid := (select service_id from public.search_pandits('10001', 'satyanarayan', null, 'online'));
    at10 timestamptz := ((current_date + 5)::timestamp + time '10:00') at time zone 'America/Chicago';
    b public.pandit_bookings;
begin
    if svc is null
       or (select price_cents from public.search_pandits('', 'satyanarayan', null, 'online')) <> 15100
       or (select price_cents from public.search_pandits('75201', 'satyanarayan')) <> 25100 then
        raise exception 'online search or prices wrong';
    end if;
    if (select min_price_cents from public.pandit_pooja_prices('75201') where pooja = 'satyanarayan') <> 25100
       or (select min_price_cents from public.pandit_pooja_prices('10001', 'online')
           where pooja = 'satyanarayan') <> 15100
       or exists (select 1 from public.pandit_pooja_prices('10001')) then
        raise exception 'pooja prices wrong';
    end if;
    if (select count(*) from public.top_pandits('75201')) <> 1
       or (select from_price_cents from public.top_pandits('75201')) <> 25100
       or exists (select 1 from public.top_pandits('10001')) then
        raise exception 'top pandits wrong';
    end if;

    -- Online booking: online price, no address needed, sankalp cleaned.
    b := public.create_pandit_booking(svc, at10, 'Family', '2145550101', 'f@example.com',
        'ignored when not shipping', null, null, '{email}', 'none', 'online',
        '[{"name":" Ritesh ","gotra":"Kashyap","relation":"Self"},{"name":""},{"gotra":"x"},
          {"name":"Priya","extra":"dropped"}]'::jsonb, false);
    if b.mode <> 'online' or b.price_cents <> 15100 or b.address is not null
       or b.ship_prasad or b.sankalp <> '[{"name":"Ritesh","gotra":"Kashyap","relation":"Self"},
                                          {"name":"Priya"}]'::jsonb then
        raise exception 'online booking wrong: %', row_to_json(b);
    end if;
    begin
        perform public.create_pandit_booking(svc, at10 + interval '1 day', 'F', '2145550101',
            null, null, null, null, null, 'none', 'online', '[]', true);
        raise exception 'prasad shipping without an address allowed';
    exception when invalid_parameter_value then null;
    end;
    begin
        perform public.create_pandit_booking(svc, at10 + interval '1 day', 'F', '2145550101',
            null, null, null, null, null, 'none', 'home');
        raise exception 'home booking without an address allowed';
    exception when invalid_parameter_value then null;
    end;
end $$;

-- The pandit sees the sankalp and mode; only they can set the link once accepted.
reset role;
update public.pandit_bookings set status = 'accepted' where mode = 'online';
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    if (select sankalp -> 0 ->> 'gotra' from public.pandit_inbox() where mode = 'online') <> 'Kashyap' then
        raise exception 'pandit cannot see the sankalp';
    end if;
    perform public.pandit_set_video_link(
        (select id from public.pandit_inbox() where mode = 'online'), 'https://zoom.example.com/j/1');
end $$;
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    perform public.pandit_set_video_link(
        (select id from public.pandit_bookings limit 1), 'https://evil.example.com');
end $$;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if (select b ->> 'video_link' from public.my_pandit_bookings() b where b ->> 'mode' = 'online')
       <> 'https://zoom.example.com/j/1' then
        raise exception 'family does not see the pandit''s link, or a stranger changed it';
    end if;
end $$;

-- Gotra is saved on a family's birth profile.
insert into public.birth_profiles (id, user_id, name, gender, relationship, date_of_birth,
    birth_time, birth_city, latitude, longitude, timezone, gotra)
values ('p-gotra', '55555555-5555-5555-5555-555555555555', 'Ritesh', 'Male', 'Self',
    '1988-04-12', '06:30', 'Dallas', 32.77, -96.79, 'America/Chicago', 'Kashyap');
reset role;

-- ---------- Hardening (20261204) ----------
-- Reviews don't say who wrote them.
set role anon;
do $$ begin
    begin
        perform user_id from public.pandit_reviews limit 1;
        raise exception 'anyone can see who wrote a review';
    exception when insufficient_privilege then null;
    end;
    if not exists (select rating, comment from public.pandit_reviews) then
        raise exception 'reviews no longer readable';
    end if;
end $$;
reset role;

-- A verified pandit can't change the name or birth date on their ID; a
-- new address needs a new proof and takes them off the list for review.
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    begin
        update public.pandits set legal_name = 'Someone Else';
        raise exception 'verified legal name changed';
    exception when insufficient_privilege then null;
    end;
    update public.pandits set bio = 'Still editable';
    update public.pandits set zip = '75039';
end $$;
reset role;
do $$ begin
    if (select address_status || '/' || status from public.pandits
        where user_id = '44444444-4444-4444-4444-444444444444') <> 'not_started/pending' then
        raise exception 'address change did not ask for a new review';
    end if;
end $$;
-- An admin puts them back (as after checking the new proof).
update public.pandits set address_status = 'verified', status = 'approved', zip = '75038'
    where user_id = '44444444-4444-4444-4444-444444444444';

-- At most two unpaid holds per account.
set role authenticated;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$
declare
    svc uuid := (select service_id from public.search_pandits('75201', 'satyanarayan'));
    d date := current_date + 8;
begin
    perform public.create_pandit_booking(svc, (d::timestamp + time '09:00') at time zone 'America/Chicago',
        'F', '2145550101', null, '1 Main St', '75201', null, '{email}', 'none');
    perform public.create_pandit_booking(svc, (d::timestamp + time '12:00') at time zone 'America/Chicago',
        'F', '2145550101', null, '1 Main St', '75201', null, '{email}', 'none');
    begin
        perform public.create_pandit_booking(svc, (d::timestamp + time '15:00') at time zone 'America/Chicago',
            'F', '2145550101', null, '1 Main St', '75201', null, '{email}', 'none');
        raise exception 'third unpaid hold allowed';
    exception when invalid_parameter_value then null;
    end;
end $$;
reset role;

-- Deleting accounts: blocked while poojas are coming up or money is on its
-- way; afterwards both sides keep their (anonymized) bookings.
update public.pandit_bookings set status = 'accepted', captured_at = now(),
    slot_start = now() + interval '3 days', slot_end = now() + interval '3 days 2 hours'
    where id = (select id from public.pandit_bookings where mode = 'online' limit 1);
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    if not ('upcoming_poojas' = any (public.account_deletion_blockers())) then
        raise exception 'pandit with an upcoming pooja not blocked';
    end if;
    begin
        perform public.delete_my_account();
        raise exception 'pandit deleted with an upcoming pooja';
    exception when raise_exception then null;
    end;
end $$;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if not ('upcoming_bookings' = any (public.account_deletion_blockers())) then
        raise exception 'family with an upcoming pooja not blocked';
    end if;
end $$;
reset role;
-- The pooja happened and the pandit was paid.
update public.pandit_bookings set status = 'completed', paid_out_at = now(),
    slot_start = now() - interval '3 days', slot_end = now() - interval '3 days' + interval '2 hours'
    where status in ('accepted', 'on_the_way', 'in_progress', 'requested', 'completed');
update public.pandit_bookings set paid_out_at = now() where captured_at is not null;
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    if cardinality(public.account_deletion_blockers()) > 0 then
        raise exception 'pandit still blocked: %', public.account_deletion_blockers();
    end if;
    perform public.delete_my_account();
end $$;
reset role;
do $$ begin
    if exists (select 1 from public.pandits where user_id = '44444444-4444-4444-4444-444444444444')
       or not exists (select 1 from public.pandit_bookings where pandit_id is null) then
        raise exception 'pandit not deleted, or bookings went with them';
    end if;
end $$;
set role authenticated;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
do $$ begin
    if (select count(*) from public.my_pandit_bookings()) = 0 then
        raise exception 'family lost their bookings when the pandit left';
    end if;
    perform public.delete_my_account();
end $$;
reset role;
do $$ begin
    if exists (select 1 from public.pandit_bookings where name <> 'Deleted account'
               and user_id is null and created_at > now() - interval '1 day'
               and phone <> 'deleted') then
        raise exception 'family details left behind';
    end if;
    if exists (select 1 from public.pandit_bookings
               where user_id = '55555555-5555-5555-5555-555555555555') then
        raise exception 'bookings still linked to the deleted family';
    end if;
end $$;
