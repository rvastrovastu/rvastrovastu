import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit_slots.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/widgets/pandit_widgets.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  group('panditSlots', () {
    late tz.Location chicago;
    // Monday 2026-12-07, 9:00 AM in Chicago (CST, UTC-6).
    final now = DateTime.utc(2026, 12, 7, 15);
    final weekdays9to5 = [
      for (var d = 1; d <= 5; d++) WeeklyHours(d, 9 * 60, 17 * 60),
    ];

    setUp(() => chicago = tz.getLocation('America/Chicago'));

    DateTime chicagoUtc(int y, int m, int d, int h, [int min = 0]) =>
        DateTime.fromMicrosecondsSinceEpoch(
          tz.TZDateTime(chicago, y, m, d, h, min).microsecondsSinceEpoch,
          isUtc: true,
        );

    test('the whole pooja fits inside the hours, after 24 hours notice', () {
      final days = panditSlots(
        now: now,
        zone: chicago,
        hours: weekdays9to5,
        minutes: 120,
        days: 7,
      );
      // Monday is within the notice; Tuesday 9 AM is exactly 24 hours later.
      expect(days.first.$1, DateTime(2026, 12, 8));
      final tuesday = days.first.$2;
      expect(tuesday.first, chicagoUtc(2026, 12, 8, 9));
      // A 2-hour pooja must end by 5 PM, so the last start is 3 PM.
      expect(tuesday.last, chicagoUtc(2026, 12, 8, 15));
      expect(tuesday.length, 13); // 9:00 … 15:00 every 30 minutes
      // No weekend days.
      expect(days.map((d) => d.$1.weekday), isNot(contains(DateTime.saturday)));
    });

    test('busy times and days off are left out', () {
      final days = panditSlots(
        now: now,
        zone: chicago,
        hours: weekdays9to5,
        minutes: 60,
        daysOff: {DateTime(2026, 12, 9)},
        busy: [(chicagoUtc(2026, 12, 8, 11), chicagoUtc(2026, 12, 8, 13))],
        days: 7,
      );
      final tuesday = days.firstWhere((d) => d.$1 == DateTime(2026, 12, 8)).$2;
      // 10:30 would run into the 11:00 booking; 13:00 is free again.
      expect(tuesday, contains(chicagoUtc(2026, 12, 8, 10)));
      expect(tuesday, isNot(contains(chicagoUtc(2026, 12, 8, 10, 30))));
      expect(tuesday, isNot(contains(chicagoUtc(2026, 12, 8, 12))));
      expect(tuesday, contains(chicagoUtc(2026, 12, 8, 13)));
      expect(days.map((d) => d.$1), isNot(contains(DateTime(2026, 12, 9))));
    });

    test('times follow the pandit\'s zone across daylight saving', () {
      // Sunday 2027-03-14: clocks go forward in Chicago.
      final days = panditSlots(
        now: DateTime.utc(2027, 3, 10, 15),
        zone: chicago,
        hours: [const WeeklyHours(1, 9 * 60, 10 * 60)],
        minutes: 60,
        days: 7,
      );
      final monday = days.single;
      expect(monday.$1, DateTime(2027, 3, 15));
      // 9 AM CDT is 14:00 UTC (it was 15:00 UTC in winter).
      expect(monday.$2.single, DateTime.utc(2027, 3, 15, 14));
    });
  });

  test('prices show as dollars', () {
    expect(formatUsd(25100), '\$251');
    expect(formatUsd(150050), '\$1,500.50');
    expect(formatUsd(1005), '\$10.05');
  });

  test('US ZIP codes are five digits', () {
    expect(isUsZip('75201'), isTrue);
    expect(isUsZip(' 75201 '), isTrue);
    expect(isUsZip('7520'), isFalse);
    expect(isUsZip('75201-1234'), isFalse);
    expect(isUsZip('ABCDE'), isFalse);
  });

  test('a family booking row reads with the pandit\'s name and phone', () {
    final b = PanditBooking.fromRow({
      'id': 'b1',
      'pandit_id': 'p1',
      'pandit_name': 'Pt Sharma',
      'pandit_phone': '2145550101',
      'pandit_time_zone': 'America/New_York',
      'pooja': 'satyanarayan',
      'slot_start': '2026-12-08T15:00:00+00:00',
      'slot_end': '2026-12-08T17:00:00+00:00',
      'status': 'on_the_way',
      'name': 'Family',
      'zip': '75201',
      'repeat': 'monthly',
      'price_cents': 25100,
      'fee_cents': 3765,
      'reviewed': false,
    });
    expect(b.pooja, Pooja.satyanarayan);
    expect(b.status, PanditBookingStatus.onTheWay);
    expect(b.status.isConfirmed, isTrue);
    expect(b.repeat, RepeatRule.monthly);
    expect(b.minutes, 120);
    expect(b.earningsCents, 21335);
    expect(b.panditPhone, '2145550101');
    expect(b.panditTimeZone, 'America/New_York');
  });

  test('unknown status and pooja names don\'t crash', () {
    expect(PanditBookingStatus.parse('weird'), PanditBookingStatus.cancelled);
    expect(Pooja.byName('notAPooja'), isNull);
    expect(
      PanditService.fromRow({
        'pooja': 'notAPooja',
        'price_cents': 1,
        'duration_minutes': 1,
      }),
      isNull,
    );
  });

  test('a pandit profile keeps only known contact channels', () {
    final p = PanditProfile.fromRow({
      'id': 'p1',
      'display_name': 'Pt Sharma',
      'phone': '5551234567',
      'zip': '75038',
      'contact_pref': ['email', 'pigeon', 'whatsapp'],
      'status': 'approved',
      'payouts_enabled': true,
      'stripe_account_id': 'acct_1',
    });
    expect(p.contact, [ContactChannel.email, ContactChannel.whatsapp]);
    expect(p.isListed, isTrue);
    expect(p.hasStripeAccount, isTrue);
    expect(
      p.toWrite().containsKey('status'),
      isFalse,
      reason: 'the app never writes its own approval',
    );
  });

  test('every pooja has a samagri list and a step-by-step vidhi', () {
    final json =
        jsonDecode(File('assets/pandit_vidhi/en.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final pooja in Pooja.values) {
      final entry = json[pooja.name] as Map<String, dynamic>?;
      expect(entry, isNotNull, reason: pooja.name);
      expect((entry!['samagri'] as List), isNotEmpty, reason: pooja.name);
      final steps = entry['steps'] as List;
      expect(steps.length, greaterThanOrEqualTo(3), reason: pooja.name);
      for (final step in steps) {
        expect((step as Map)['title'], isA<String>());
        expect(step['text'], isA<String>());
      }
    }
  });

  test('avatars use the name, not the title', () {
    expect(initialOf('Pt. Ramesh Sharma'), 'R');
    expect(initialOf('Acharya Venkatesh'), 'V');
    expect(initialOf('Hemant Joshi'), 'H');
    expect(initialOf('Pt.'), 'P');
  });

  test('pandits keep the price minus the commission', () {
    expect(const PanditRules().keepPct, 85);
    expect(const PanditRules(commissionPct: 12.5).keepPct, 88);
  });
}
