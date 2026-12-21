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

-- ---------- Daily game plays ----------
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
insert into public.game_plays (game, day, seconds, hints) values ('tara_path', current_date, 42, 0);
do $$ begin
    -- Not a past day, so a streak can't be filled in afterwards.
    begin
        insert into public.game_plays (game, day, seconds) values ('tara_path', current_date - 5, 30);
        raise exception 'backfilled a past play';
    exception when insufficient_privilege then null;
    end;
    -- Saved once: no changing the time afterwards.
    begin
        update public.game_plays set seconds = 1;
        raise exception 'changed a saved time';
    exception when insufficient_privilege then null;
    end;
end $$;
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    if exists (select 1 from public.game_plays) then
        raise exception 'play visible to another account';
    end if;
end $$;
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
do $$ begin
    begin
        insert into public.game_plays (game, day, seconds) values ('tara_path', current_date, 50);
        raise exception 'guest saved a play';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;

-- ---------- Saved daily records (user_state) ----------
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
insert into public.user_state (kind, state) values ('daily_loop', '{"remedy": ["2026-12-20"]}');
insert into public.user_state (kind, state) values ('sadhana', '{"2026-12-20": ["diya"]}');
update public.user_state set state = '{"remedy": ["2026-12-20", "2026-12-21"]}' where kind = 'daily_loop';
do $$ begin
    if (select jsonb_array_length(state->'remedy') from public.user_state where kind = 'daily_loop') <> 2 then
        raise exception 'user_state not updated';
    end if;
    begin
        insert into public.user_state (kind, state) values ('passwords', '{}');
        raise exception 'saved an unknown kind';
    exception when check_violation then null;
    end;
    begin
        update public.user_state set state = '[1]' where kind = 'sadhana';
        raise exception 'saved a non-object state';
    exception when check_violation then null;
    end;
end $$;
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    if exists (select 1 from public.user_state) then
        raise exception 'user_state visible to another account';
    end if;
    begin
        insert into public.user_state (user_id, kind, state)
            values ('11111111-1111-1111-1111-111111111111', 'sadhana', '{}');
        raise exception 'wrote another account''s state';
    exception when insufficient_privilege then null;
    end;
end $$;
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
do $$ begin
    begin
        insert into public.user_state (kind, state) values ('sadhana', '{}');
        raise exception 'guest saved state';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;

-- ---------- Tulsi Angan ----------
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
insert into public.angan_state (state) values ('{"setup": true, "plant": "tulsi"}');
update public.angan_state set state = '{"setup": true, "plant": "lotus"}';
do $$ begin
    if (select state->>'plant' from public.angan_state) <> 'lotus' then
        raise exception 'angan not updated';
    end if;
    -- Not a JSON object.
    begin
        update public.angan_state set state = '[1, 2]';
        raise exception 'saved a non-object angan';
    exception when check_violation then null;
    end;
end $$;
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    if exists (select 1 from public.angan_state) then
        raise exception 'angan visible to another account';
    end if;
    -- Can't write someone else's row.
    update public.angan_state set state = '{"setup": false}';
    begin
        insert into public.angan_state (user_id, state)
            values ('11111111-1111-1111-1111-111111111111', '{"setup": false}');
        raise exception 'wrote another account''s angan';
    exception when insufficient_privilege then null;
    end;
end $$;
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
do $$ begin
    begin
        insert into public.angan_state (state) values ('{"setup": true}');
        raise exception 'guest saved an angan';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;
do $$ begin
    if (select state->>'plant' from public.angan_state
        where user_id = '11111111-1111-1111-1111-111111111111') <> 'lotus' then
        raise exception 'another account changed the angan';
    end if;
end $$;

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

-- ============ Pandits in India ============
-- 7777 = a pandit in Pune, 8888 = a family in Pune; 6666 is still the admin.
insert into auth.users values
    ('77777777-7777-7777-7777-777777777777', false),
    ('88888888-8888-8888-8888-888888888888', false);
update public.pandit_settings set upi_id = 'rvastrovastu@okicici', upi_name = 'RV Astro Vastu';

-- Places: a city name or the first digits of a PIN.
do $$ begin
    if (select pin from public.india_places('pune') limit 1) <> '411001'
       or not exists (select 1 from public.india_places('4110'))
       or exists (select 1 from public.india_places('p')) then
        raise exception 'india_places wrong';
    end if;
    if (select country from public.postal_point('411038')) <> 'IN'
       or (select country from public.postal_point('75201')) <> 'US' then
        raise exception 'postal_point wrong';
    end if;
end $$;

set role authenticated;
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    -- India needs a PIN, not a ZIP.
    begin
        insert into public.pandits (display_name, phone, country, zip, languages)
            values ('Pt. Joshi', '+919800000001', 'IN', '75201', '{hi,mr}');
        raise exception 'Indian pandit without a PIN';
    exception when check_violation then null;
    end;
end $$;
insert into public.pandits (display_name, phone, country, pin, languages, time_zone,
        legal_name, date_of_birth, street, city, state, training, current_work, referees,
        offers_online)
    values ('Pt. Joshi', '+919800000001', 'IN', '411038', '{hi,mr}', 'Asia/Kolkata',
        'Vinayak Joshi', '1975-06-01', '12 Karve Road, Kothrud', 'Pune', 'MH', 'gurukul',
        'independent', '[{"name":"A","phone":"1","relation":"x"},{"name":"B","phone":"2","relation":"y"}]',
        true);
insert into public.pandit_hours (pandit_id, weekday, start_minute, end_minute)
    select public.my_pandit_id(), d, 360, 1260 from generate_series(1, 7) d;
-- The pandit sets their own prices in rupees, or quotes on request.
insert into public.pandit_services (pandit_id, pooja, price_on_request, duration_minutes)
    values (public.my_pandit_id(), 'satyanarayan', true, 120);
insert into public.pandit_services (pandit_id, pooja, price_cents, online_price_cents, duration_minutes)
    values (public.my_pandit_id(), 'ganesh', 110000, 51100, 60);
do $$ begin
    begin
        insert into public.pandit_services (pandit_id, pooja, price_cents, duration_minutes)
            values (public.my_pandit_id(), 'havan', 5000, 60);   -- ₹50: too low
        raise exception 'price under ₹100 allowed';
    exception when invalid_parameter_value then null;
    end;
    begin
        insert into public.pandit_services (pandit_id, pooja, price_on_request, price_cents, duration_minutes)
            values (public.my_pandit_id(), 'havan', true, 50000, 60);
        raise exception 'on request with a price allowed';
    exception when check_violation then null;
    end;
    -- ID by upload: only into their own folder.
    begin
        perform public.pandit_submit_id_doc('55555555-5555-5555-5555-555555555555/id.jpg', 'aadhaar', true);
        raise exception 'ID from another folder accepted';
    exception when invalid_parameter_value then null;
    end;
    if public.pandit_submit_id_doc('77777777-7777-7777-7777-777777777777/id-aadhaar.jpg',
            'aadhaar', true) <> 'review' then
        raise exception 'ID upload not recorded';
    end if;
    if (select address_status from public.pandits) <> 'submitted' then
        raise exception 'ID upload not recorded';
    end if;
    -- India: a selfie goes with the ID before the application can go in.
    begin
        perform public.pandit_submit_application();
        raise exception 'submitted without a selfie';
    exception when invalid_parameter_value then
        if sqlerrm <> 'incomplete:identity' then raise; end if;
    end;
    begin
        perform public.pandit_submit_id_selfie('55555555-5555-5555-5555-555555555555/selfie.jpg');
        raise exception 'selfie from another folder accepted';
    exception when invalid_parameter_value then null;
    end;
    begin
        update public.pandits set id_selfie_path = '77777777-7777-7777-7777-777777777777/x.jpg';
        raise exception 'pandit wrote the selfie path directly';
    exception when insufficient_privilege then null;
    end;
    perform public.pandit_submit_id_selfie('77777777-7777-7777-7777-777777777777/selfie-1.jpg');
    -- No UPI ID yet: can't be submitted.
    begin
        perform public.pandit_submit_application();
        raise exception 'submitted without a UPI ID';
    exception when invalid_parameter_value then
        if sqlerrm <> 'incomplete:upi' then raise; end if;
    end;
    begin
        update public.pandits set upi_id = 'not a upi id';
        raise exception 'bad UPI ID accepted';
    exception when check_violation then null;
    end;
end $$;
update public.pandits set upi_id = 'vjoshi@okaxis';
select public.pandit_submit_application();

-- Admin checks the ID and address and approves.
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
do $$
declare
    pid uuid := (select id from public.admin_pandits() where country = 'IN');
begin
    perform public.admin_review_pandit(pid, p_address_status => 'verified',
        p_referees_checked => true, p_id_status => 'verified');
    perform public.admin_set_pandit_status(pid, 'approved');
end $$;

-- A family in Pune finds them; Delhi, a US ZIP and US online search don't.
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$
declare
    m record;
begin
    select * into m from public.search_pandits('411001', 'satyanarayan', null, 'home', 'IN');
    if m.id is null or m.currency <> 'inr' or not m.price_on_request or m.price_cents is not null
       or m.city <> 'Pune' or m.distance_miles > 10 then
        raise exception 'Pune search wrong: %', row_to_json(m);
    end if;
    if exists (select 1 from public.search_pandits('110001', 'satyanarayan', null, 'home', 'IN'))
       or exists (select 1 from public.search_pandits('75201', 'satyanarayan'))
       or exists (select 1 from public.search_pandits(null, 'ganesh', null, 'online')) then
        raise exception 'Indian pandit shown where they don''t serve';
    end if;
    if (select price_cents from public.search_pandits(null, 'ganesh', null, 'online', 'IN')) <> 51100 then
        raise exception 'online price wrong';
    end if;
    if (select min_price_cents from public.pandit_pooja_prices('411001', 'home', 'IN')
        where pooja = 'ganesh') <> 110000
       or (select min_price_cents from public.pandit_pooja_prices('411001', 'home', 'IN')
           where pooja = 'satyanarayan') is not null
       or (select currency from public.top_pandits('411001', 'home', 'IN') limit 1) <> 'inr' then
        raise exception 'pooja prices / top pandits wrong';
    end if;
end $$;

-- Booking a quoted pooja: no price yet, paid directly, in rupees.
do $$
declare
    svc uuid := (select service_id from public.search_pandits('411001', 'satyanarayan', null, 'home', 'IN'));
    at10 timestamptz := ((current_date + 3)::timestamp + time '10:00') at time zone 'Asia/Kolkata';
    b public.pandit_bookings;
begin
    begin
        perform public.create_pandit_booking(svc, at10, 'Kulkarni', '+919800000002', null,
            '5 FC Road, Pune', '75201', null, '{email}', 'none');
        raise exception 'US ZIP accepted for a pooja in India';
    exception when invalid_parameter_value then null;
    end;
    b := public.create_pandit_booking(svc, at10, 'Kulkarni', '+919800000002', 'k@example.com',
        '5 FC Road, Pune', '411004', null, '{email}', 'none');
    if not b.pay_direct or b.currency <> 'inr' or b.price_cents is not null
       or b.fee_cents is not null or b.status <> 'pending_payment' then
        raise exception 'pay-direct booking wrong: %', row_to_json(b);
    end if;
    if (select pandit_upi_id from (select (j ->> 'pandit_upi_id') as pandit_upi_id
            from public.my_pandit_bookings() j) x limit 1) is not null then
        raise exception 'UPI ID shown before the pandit accepted';
    end if;
end $$;

-- Sent to the pandit (pandit-checkout), who can't accept without a price.
reset role;
update public.pandit_bookings set status = 'requested', respond_by = now() + interval '12 hours'
    where pay_direct;
do $$ begin
    begin
        update public.pandit_bookings set status = 'accepted' where pay_direct;
        raise exception 'accepted without a price';
    exception when check_violation then null;
    end;
end $$;
-- pandit-booking accept: ₹2,100 confirmed, commission 15%.
update public.pandit_bookings set status = 'accepted', price_cents = 210000, fee_cents = 31500,
    price_confirmed_at = now() where pay_direct;
set role authenticated;
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    if not (select pay_direct from public.pandit_inbox() limit 1)
       or (select currency from public.pandit_inbox() limit 1) <> 'inr'
       or (select city from public.pandit_inbox() limit 1) <> 'Pune' then
        raise exception 'inbox missing pay-direct details';
    end if;
end $$;
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$ begin
    if (select j ->> 'pandit_upi_id' from public.my_pandit_bookings() j limit 1) <> 'vjoshi@okaxis' then
        raise exception 'family can''t see where to pay';
    end if;
end $$;

-- The pooja is done: ₹315 commission due, recent and under the limit.
reset role;
update public.pandit_bookings set status = 'completed',
    slot_start = now() - interval '2 days', slot_end = now() - interval '2 days' + interval '2 hours'
    where pay_direct;
set role authenticated;
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    if (select due_cents from public.my_commission()) <> 31500
       or (select blocked from public.my_commission())
       or (select pay_to_upi from public.my_commission()) <> 'rvastrovastu@okicici' then
        raise exception 'commission due wrong: %', (select row_to_json(c) from public.my_commission() c);
    end if;
    if 'commission_due' <> all (public.account_deletion_blockers()) then
        raise exception 'pandit could leave with commission unpaid';
    end if;
end $$;

-- Unpaid for over 15 days: hidden from search, can't be booked.
reset role;
update public.pandit_bookings set slot_start = now() - interval '20 days',
    slot_end = now() - interval '20 days' + interval '2 hours' where pay_direct;
set role authenticated;
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$ begin
    if exists (select 1 from public.search_pandits('411001', 'ganesh', null, 'home', 'IN')) then
        raise exception 'pandit with overdue commission still listed';
    end if;
    begin
        perform public.create_pandit_booking(
            (select id from public.pandit_services where pooja = 'ganesh'),
            ((current_date + 4)::timestamp + time '10:00') at time zone 'Asia/Kolkata',
            'Kulkarni', '+919800000002', null, '5 FC Road, Pune', '411004', null, '{email}', 'none');
        raise exception 'overdue pandit booked';
    exception when no_data_found then null;
    end;
    -- Families can't report or read commission payments.
    begin
        perform public.pandit_report_commission_payment(31500, '412345678901');
        raise exception 'family reported a commission payment';
    exception when insufficient_privilege then null;
    end;
end $$;

-- The pandit pays by UPI and enters the UTR: listed again while it's checked.
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    begin
        perform public.pandit_report_commission_payment(31500, '12');
        raise exception 'bad UTR accepted';
    exception when invalid_parameter_value then null;
    end;
    perform public.pandit_report_commission_payment(31500, '4123 4567 8901');
    if (select due_cents from public.my_commission()) <> 0
       or (select blocked from public.my_commission())
       or (select pending_cents from public.my_commission()) <> 31500 then
        raise exception 'pending payment not counted';
    end if;
    begin
        perform public.pandit_report_commission_payment(31500, '412345678901');
        raise exception 'same UTR used twice';
    exception when invalid_parameter_value then
        if sqlerrm <> 'utr_used' then raise; end if;
    end;
    if (select count(*) from public.admin_commission_payments()) <> 0 then
        raise exception 'pandit saw the admin payment list';
    end if;
end $$;

-- The admin confirms it once; the debt is settled.
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
do $$
declare
    pay uuid := (select id from public.admin_commission_payments() where status = 'submitted');
begin
    if public.admin_decide_commission_payment(pay, true) <> 'confirmed' then
        raise exception 'payment not confirmed';
    end if;
    begin
        perform public.admin_decide_commission_payment(pay, false, 'twice');
        raise exception 'payment decided twice';
    exception when invalid_parameter_value then null;
    end;
    if (select due_cents from public.admin_pandit_dues()) <> 0 then
        raise exception 'admin dues wrong';
    end if;
end $$;
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    if 'commission_due' = any (public.account_deletion_blockers()) then
        raise exception 'paid-up pandit still blocked';
    end if;
end $$;
reset role;

-- The family's time zone is kept for messages about online poojas.
set role authenticated;
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$
declare
    svc uuid := (select id from public.pandit_services where pooja = 'ganesh');
    b public.pandit_bookings;
begin
    b := public.create_pandit_booking(svc,
        ((current_date + 5)::timestamp + time '10:00') at time zone 'Asia/Kolkata',
        'Kulkarni', '+19725550100', null, null, null, null, '{email}', 'none',
        'online', '[]'::jsonb, false, 'America/New_York');
    if b.family_time_zone is distinct from 'America/New_York' or b.mode <> 'online'
       or b.price_cents <> 51100 then
        raise exception 'family zone not kept: %', row_to_json(b);
    end if;
    b := public.create_pandit_booking(svc,
        ((current_date + 6)::timestamp + time '10:00') at time zone 'Asia/Kolkata',
        'Kulkarni', '+19725550100', null, null, null, null, '{email}', 'none',
        'online', '[]'::jsonb, false, 'Mars/Base');
    if b.family_time_zone is not null then
        raise exception 'unknown zone kept';
    end if;
end $$;
reset role;

-- ---------- Reviews (20261210) ----------
-- 7777 = the Pune pandit, 8888 = a family who booked them, 1111 = a stranger.
reset role;
update public.pandit_bookings
set status = 'completed', name = 'meera  shah'
where user_id = '88888888-8888-8888-8888-888888888888';
do $$ begin
    if public.review_display_name('ritesh kumar vyas') <> 'Ritesh V.'
       or public.review_display_name(' Asha ') <> 'Asha'
       or public.review_display_name('') is not null then
        raise exception 'review_display_name wrong';
    end if;
end $$;

set role authenticated;
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$
declare
    bks uuid[] := array(select id from public.pandit_bookings
                        where user_id = '88888888-8888-8888-8888-888888888888'
                        order by created_at);
    bk uuid := bks[1];
begin
    -- An older app build inserts directly; it can't set the reply or hide it.
    insert into public.pandit_reviews (booking_id, pandit_id, rating, reply, hidden)
        select id, pandit_id, 3, 'fake reply', true
        from public.pandit_bookings where id = bks[2];
    -- The new app saves through save_pandit_review, then edits.
    perform public.save_pandit_review(bk, 5, 'Wonderful');
    perform public.save_pandit_review(bk, 2, '  Came late  ');
    if (select rating from public.my_reviews() where id = bk) <> 2
       or (select comment from public.my_reviews() where id = bk) <> 'Came late'
       or not (select editable from public.my_reviews() where id = bk) then
        raise exception 'review not edited: %', (select row_to_json(m) from public.my_reviews() m where id = bk);
    end if;
    begin
        perform public.save_pandit_review(bk, 6, null);
        raise exception 'six stars accepted';
    exception when invalid_parameter_value then
        if sqlerrm <> 'bad_rating' then raise; end if;
    end;
    begin
        perform public.save_pandit_review(bk, 5, repeat('x', 1001));
        raise exception 'long review accepted';
    exception when invalid_parameter_value then null;
    end;
    -- The family can't answer for the pandit, hide reviews or edit them directly.
    begin
        perform public.pandit_reply_review(bk, 'Thanks');
        raise exception 'family replied as the pandit';
    exception when insufficient_privilege then null;
    end;
    begin
        perform public.admin_hide_review('pandit', bk, true);
        raise exception 'family hid a review';
    exception when insufficient_privilege then null;
    end;
    begin
        update public.pandit_reviews set reply = 'fake', hidden = true;
        raise exception 'review updated directly';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;
do $$ begin
    if exists (select 1 from public.pandit_reviews where hidden or reply is not null) then
        raise exception 'old-build insert set hidden or reply';
    end if;
    if (select count(*) from public.pandit_reviews where reviewer_name = 'Meera S.'
        and pooja is not null) <> 2 then
        raise exception 'review name or pooja missing';
    end if;
    if (select rating_avg from public.pandits
        where user_id = '77777777-7777-7777-7777-777777777777') <> 2.5
       or (select rating_count from public.pandits
           where user_id = '77777777-7777-7777-7777-777777777777') <> 2 then
        raise exception 'rating did not follow the edit';
    end if;
end $$;

-- A stranger can't review someone else's booking.
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
do $$ begin
    begin
        perform public.save_pandit_review(
            (select booking_id from public.pandit_reviews limit 1), 5, null);
        raise exception 'stranger reviewed a booking';
    exception when insufficient_privilege then null;
    end;
    if exists (select 1 from public.pandit_my_reviews()) then
        raise exception 'stranger saw a pandit''s review list';
    end if;
end $$;

-- The pandit answers; everyone sees the answer.
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    if (select count(*) from public.pandit_my_reviews()) <> 2 then
        raise exception 'pandit_my_reviews wrong';
    end if;
    perform public.pandit_reply_review(
        (select booking_id from public.pandit_my_reviews() where rating = 2),
        'Sorry, traffic. Thank you!');
end $$;
reset role;
set role anon;
do $$ begin
    if (select reply from public.pandit_reviews where rating = 2) <> 'Sorry, traffic. Thank you!'
       or (select replied_at from public.pandit_reviews where rating = 2) is null then
        raise exception 'reply not shown';
    end if;
end $$;
reset role;

-- The admin hides one: gone from the page and the rating, still in the
-- pandit's own list (marked); shown again, it counts again.
set role authenticated;
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
do $$ begin
    perform public.admin_hide_review('pandit',
        (select id from public.admin_reviews() where kind = 'pandit' and rating = 2),
        true, 'Personal details');
end $$;
reset role;
set role anon;
do $$ begin
    if (select count(*) from public.pandit_reviews) <> 1 then
        raise exception 'hidden review shown';
    end if;
end $$;
reset role;
do $$ begin
    if (select rating_count from public.pandits
        where user_id = '77777777-7777-7777-7777-777777777777') <> 1 then
        raise exception 'hidden review still counted';
    end if;
end $$;
set role authenticated;
set request.jwt.claim.sub = '77777777-7777-7777-7777-777777777777';
do $$ begin
    if not (select hidden from public.pandit_my_reviews() where rating = 2) then
        raise exception 'pandit not told the review is hidden';
    end if;
end $$;
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
do $$ begin
    perform public.admin_hide_review('pandit',
        (select id from public.admin_reviews() where kind = 'pandit' and rating = 2), false);
end $$;
reset role;
do $$ begin
    if (select rating_count from public.pandits
        where user_id = '77777777-7777-7777-7777-777777777777') <> 2 then
        raise exception 'shown review not counted';
    end if;
end $$;

-- Consultations with the RV Astro Vastu astrologer: only after it's done.
insert into public.consultation_requests
    (user_id, topic, duration_minutes, slot_start, mode, name, phone, status)
values
    ('88888888-8888-8888-8888-888888888888', 'marriage', 30,
     date_trunc('hour', now()) + interval '5 days', 'video', 'meera shah',
     '+1 972 555 0100', 'confirmed');
set role authenticated;
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$ begin
    begin
        perform public.save_consultation_review(
            (select id from public.consultation_requests where topic = 'marriage'), 5, 'Great');
        raise exception 'consultation reviewed before it happened';
    exception when invalid_parameter_value then
        if sqlerrm <> 'not_completed' then raise; end if;
    end;
end $$;
reset role;
update public.consultation_requests set status = 'completed' where topic = 'marriage';
set role authenticated;
do $$
declare
    req uuid := (select id from public.consultation_requests where topic = 'marriage');
begin
    perform public.save_consultation_review(req, 5, 'Clear and kind advice');
    if (select rating from public.my_reviews() where id = req) <> 5 then
        raise exception 'consultation review not saved';
    end if;
    begin
        insert into public.consultation_reviews (request_id, rating) values (req, 1);
        raise exception 'consultation review inserted directly';
    exception when insufficient_privilege then null;
    end;
end $$;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
do $$ begin
    begin
        perform public.save_consultation_review(
            (select id from public.consultation_reviews limit 1), 1, null);
        raise exception 'stranger reviewed a consultation';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;
set role anon;
do $$ begin
    if (select rating_count from public.house_rating()) <> 1
       or (select rating_avg from public.house_rating()) <> 5 then
        raise exception 'house rating wrong';
    end if;
    if (select reviewer_name from public.consultation_reviews) <> 'Meera S.' then
        raise exception 'consultation reviewer name wrong';
    end if;
    begin
        perform user_id from public.consultation_reviews;
        raise exception 'anyone can see who wrote a consultation review';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;

-- RV Astro Vastu replies; after 60 days the review can't be changed.
set role authenticated;
set request.jwt.claim.sub = '66666666-6666-6666-6666-666666666666';
do $$ begin
    perform public.admin_reply_consultation_review(
        (select id from public.admin_reviews() where kind = 'consultation'), 'Thank you!');
end $$;
reset role;
update public.consultation_reviews set created_at = now() - interval '61 days';
set role authenticated;
set request.jwt.claim.sub = '88888888-8888-8888-8888-888888888888';
do $$ begin
    if (select editable from public.my_reviews() where kind = 'consultation') then
        raise exception 'old review still editable';
    end if;
    begin
        perform public.save_consultation_review(
            (select id from public.consultation_requests where topic = 'marriage'), 1, null);
        raise exception 'old review changed';
    exception when invalid_parameter_value then
        if sqlerrm <> 'review_closed' then raise; end if;
    end;
end $$;
reset role;
do $$ begin
    if (select reply from public.consultation_reviews) <> 'Thank you!' then
        raise exception 'house reply not saved';
    end if;
end $$;

-- ---------- Circles ----------
reset role;
insert into auth.users values ('44444444-4444-4444-4444-444444444444', false)
    on conflict do nothing;
delete from public.game_plays;
delete from public.angan_state;
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
create temp table circle_ids (id uuid, code text);
grant all on circle_ids to authenticated;
insert into circle_ids select id, invite_code
    from public.create_circle('Ghar Wale', 'parivaar', 'Aarav');
insert into public.game_plays (game, day, seconds, hints)
    values ('tara_path', current_date, 90, 1);
insert into public.angan_state (state)
    values (jsonb_build_object('setup', true, 'focus', jsonb_build_array('health'),
        'days', jsonb_build_object(to_char(current_date, 'YYYY-MM-DD'), 7)));
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
do $$ begin
    -- Not a member yet: nothing visible.
    if exists (select 1 from public.circles) or exists (select 1 from public.circle_members) then
        raise exception 'circle visible before joining';
    end if;
    if exists (select 1 from public.circle_day_board((select id from circle_ids), current_date)) then
        raise exception 'board visible before joining';
    end if;
    if public.friend_angan('11111111-1111-1111-1111-111111111111') is not null then
        raise exception 'angan visible to a stranger';
    end if;
end $$;
select public.join_circle(lower((select code from circle_ids)), 'Neha');
insert into public.game_plays (game, day, seconds, hints)
    values ('tara_path', current_date, 80, 0);
do $$
declare
    b record;
begin
    if (select count(*) from public.circle_members) <> 2 then
        raise exception 'members not visible after joining';
    end if;
    -- Neha 80s beats Aarav 90s + 1 hint (100).
    select * into b from public.circle_day_board((select id from circle_ids), current_date) limit 1;
    if b.display_name <> 'Neha' or b.score <> 80 then
        raise exception 'day board order wrong: %', b.display_name;
    end if;
    -- Aarav: played (10) + Purna (5) = 15; only 2 played, so no podium.
    select * into b from public.circle_week_board((select id from circle_ids),
        current_date - extract(isodow from current_date)::int + 1)
        where display_name = 'Aarav';
    if b.points <> 15 or b.purna_days <> 1 then
        raise exception 'week points wrong: % %', b.points, b.purna_days;
    end if;
    -- Friend's angan, without the areas of life.
    if public.friend_angan('11111111-1111-1111-1111-111111111111') ? 'focus' then
        raise exception 'focus shared';
    end if;
    -- One blessing a day.
    if not public.bless_friend('11111111-1111-1111-1111-111111111111', current_date) then
        raise exception 'blessing not sent';
    end if;
    if public.bless_friend('11111111-1111-1111-1111-111111111111', current_date) then
        raise exception 'second blessing sent';
    end if;
    -- No nudge for someone who has played.
    if public.nudge_friend('11111111-1111-1111-1111-111111111111', current_date) then
        raise exception 'nudged a player';
    end if;
    -- Direct writes are closed; everything goes through the functions.
    begin
        insert into public.circle_members (circle_id, user_id, display_name)
            values ((select id from circle_ids), '44444444-4444-4444-4444-444444444444', 'X');
        raise exception 'added someone else';
    exception when insufficient_privilege then null;
    end;
    perform public.share_chart('11111111-1111-1111-1111-111111111111', 1, 3);
end $$;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
do $$ begin
    begin
        perform public.bless_friend('11111111-1111-1111-1111-111111111111', current_date);
        raise exception 'stranger sent a blessing';
    exception when insufficient_privilege then null;
    end;
    begin
        perform public.share_chart('11111111-1111-1111-1111-111111111111', 1, 3);
        raise exception 'stranger shared a chart';
    exception when insufficient_privilege then null;
    end;
    if exists (select 1 from public.chart_shares) then
        raise exception 'chart share visible to a stranger';
    end if;
end $$;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
do $$ begin
    if (select moon_rashi from public.chart_shares
        where owner = '22222222-2222-2222-2222-222222222222') <> 1 then
        raise exception 'chart share not visible to its viewer';
    end if;
    if (select from_name from public.circle_blessings) <> 'Neha' then
        raise exception 'blessing not received';
    end if;
end $$;
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
do $$ begin
    begin
        perform public.create_circle('Guests', 'circle', 'G');
        raise exception 'guest made a circle';
    exception when insufficient_privilege then null;
    end;
end $$;
reset role;
