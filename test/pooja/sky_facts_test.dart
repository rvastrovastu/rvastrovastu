import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/pooja/sky/sky_facts.dart';

void main() {
  final now = DateTime.utc(2026, 12, 8, 12);
  final start = skyJulianDay(now);

  /// Every planet moves at a steady speed from a fixed longitude.
  SkySampler steady(Map<SkyPlanet, (double lon, double speed)> table) =>
      (planet, jd) {
        final (lon, speed) = table[planet] ?? (100.0, 0.001);
        return (longitude: lon + speed * (jd - start), speed: speed);
      };

  test('sign, nakshatra, pada and when the Moon moves on', () {
    final facts = computeSkyFacts(
      nowUtc: now,
      sample: steady({SkyPlanet.moon: (225.5, 13.2)}),
    );
    final moon = facts.planet(SkyPlanet.moon);
    expect(moon.signName, 'Scorpio');
    expect(moon.nakshatraName, 'Anuradha');
    expect(moon.pada, 4);
    // It reaches Jyeshtha at 226°40′: (226.6667 − 225.5) / 13.2 days.
    final expected = now.add(
      Duration(minutes: ((226 + 2 / 3 - 225.5) / 13.2 * 1440).round()),
    );
    expect(
      facts.moonNakshatraEnds!.difference(expected).inMinutes.abs(),
      lessThanOrEqualTo(2),
    );
    expect(skyNakshatraNames[facts.moonNextNakshatra], 'Jyeshtha');
  });

  test('next sign change and the list coming up', () {
    final facts = computeSkyFacts(
      nowUtc: now,
      sample: steady({
        SkyPlanet.sun: (238.0, 1.0), // Scorpio → Sagittarius in 2 days
        SkyPlanet.mars: (100.0, 0.5), // Cancer → Leo in 40 days
      }),
    );
    final sun = facts.planet(SkyPlanet.sun);
    expect(sun.signName, 'Scorpio');
    expect(skySignNames[sun.nextSign!], 'Sagittarius');
    expect(sun.nextSignAt!.difference(now).inHours, inInclusiveRange(47, 48));

    expect(facts.upcoming.first.planet, SkyPlanet.sun);
    expect(facts.upcoming.any((c) => c.planet == SkyPlanet.mars), isTrue);
    // The Moon is never in the list.
    expect(facts.upcoming.any((c) => c.planet == SkyPlanet.moon), isFalse);
    // Soonest first.
    for (var i = 1; i < facts.upcoming.length; i++) {
      expect(facts.upcoming[i].at.isBefore(facts.upcoming[i - 1].at), isFalse);
    }
  });

  test('retrograde only for the planets that can be', () {
    final facts = computeSkyFacts(
      nowUtc: now,
      sample: steady({
        SkyPlanet.mercury: (50.0, -0.3),
        SkyPlanet.rahu: (350.0, -0.05),
      }),
    );
    expect(facts.planet(SkyPlanet.mercury).retrograde, isTrue);
    expect(facts.planet(SkyPlanet.rahu).retrograde, isFalse);
  });

  test('a planet moving back and forth over a border changes twice', () {
    // Mercury sits just before 60° and moves back and forth across it.
    ({double longitude, double speed}) wobble(SkyPlanet planet, double jd) {
      if (planet != SkyPlanet.mercury) {
        return (longitude: 100.0, speed: 0.001);
      }
      final d = jd - start;
      // Crosses 60° forward on day 5, back on day 25, forward on day 45.
      final lon = d < 15
          ? 59.5 + d * 0.1
          : (d < 35 ? 61 - (d - 15) * 0.1 : 59 + (d - 35) * 0.1);
      return (longitude: lon, speed: 0.1);
    }

    final facts = computeSkyFacts(nowUtc: now, sample: wobble);
    final mercury = facts.upcoming
        .where((c) => c.planet == SkyPlanet.mercury)
        .toList();
    expect(mercury.length, 3);
    expect(skySignNames[mercury[0].to], 'Gemini');
    expect(skySignNames[mercury[1].to], 'Taurus');
    expect(skySignNames[mercury[2].to], 'Gemini');
  });
}
