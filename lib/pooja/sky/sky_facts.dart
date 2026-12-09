/// Where the planets are: the sidereal (Lahiri) rashi and nakshatra of each
/// graha, whether it is retrograde, and when it next changes sign.
///
/// Facts only, as in a printed Panchang. There is no reading of what a
/// position means for anyone.
library;

enum SkyPlanet {
  sun('Sun'),
  moon('Moon'),
  mars('Mars'),
  mercury('Mercury'),
  jupiter('Jupiter'),
  venus('Venus'),
  saturn('Saturn'),
  rahu('Rahu'),
  ketu('Ketu');

  /// Name as used by the l10n `planetName` helper.
  final String key;

  const SkyPlanet(this.key);

  /// Rahu and Ketu always move backwards; "retrograde" means nothing new
  /// for them, so it is not shown.
  bool get showsRetrograde =>
      this != sun && this != moon && this != rahu && this != ketu;

  /// How far ahead to look for the next sign change, and the scan step.
  (double maxDays, double stepDays) get _scan => switch (this) {
    moon => (3.5, 0.25),
    sun => (35, 1),
    mercury => (140, 1),
    venus => (170, 1),
    mars => (260, 2),
    jupiter => (430, 5),
    saturn => (1100, 5),
    rahu || ketu => (620, 5),
  };
}

/// English names as used by the l10n `rashiName` helper. Aries = 0.
const skySignNames = <String>[
  'Aries',
  'Taurus',
  'Gemini',
  'Cancer',
  'Leo',
  'Virgo',
  'Libra',
  'Scorpio',
  'Sagittarius',
  'Capricorn',
  'Aquarius',
  'Pisces',
];

/// English names as used by `localizedNakshatra`. Ashwini = 0.
const skyNakshatraNames = <String>[
  'Ashwini',
  'Bharani',
  'Krittika',
  'Rohini',
  'Mrigashira',
  'Ardra',
  'Punarvasu',
  'Pushya',
  'Ashlesha',
  'Magha',
  'Purva Phalguni',
  'Uttara Phalguni',
  'Hasta',
  'Chitra',
  'Swati',
  'Vishakha',
  'Anuradha',
  'Jyeshtha',
  'Mula',
  'Purva Ashadha',
  'Uttara Ashadha',
  'Shravana',
  'Dhanishtha',
  'Shatabhisha',
  'Purva Bhadrapada',
  'Uttara Bhadrapada',
  'Revati',
];

/// Sidereal longitude (degrees) and daily speed of [planet] at Julian day
/// [jd] (UT).
typedef SkySampler =
    ({double longitude, double speed}) Function(SkyPlanet planet, double jd);

class PlanetNow {
  final SkyPlanet planet;
  final double longitude;

  /// Aries = 0.
  final int sign;

  /// Ashwini = 0.
  final int nakshatra;

  /// 1 to 4.
  final int pada;
  final bool retrograde;

  /// When it next moves into another sign, if within the scan window.
  final DateTime? nextSignAt;
  final int? nextSign;

  const PlanetNow({
    required this.planet,
    required this.longitude,
    required this.sign,
    required this.nakshatra,
    required this.pada,
    required this.retrograde,
    this.nextSignAt,
    this.nextSign,
  });

  String get signName => skySignNames[sign];
  String get nakshatraName => skyNakshatraNames[nakshatra];
}

class SignChange {
  final SkyPlanet planet;
  final int from;
  final int to;
  final DateTime at;

  const SignChange({
    required this.planet,
    required this.from,
    required this.to,
    required this.at,
  });
}

class SkyFacts {
  final DateTime at;
  final List<PlanetNow> planets;

  /// When the Moon leaves its current nakshatra, and the next one.
  final DateTime? moonNakshatraEnds;
  final int moonNextNakshatra;

  /// Sign changes of every graha but the Moon, soonest first.
  final List<SignChange> upcoming;

  const SkyFacts({
    required this.at,
    required this.planets,
    required this.moonNakshatraEnds,
    required this.moonNextNakshatra,
    required this.upcoming,
  });

  PlanetNow planet(SkyPlanet p) => planets.firstWhere((e) => e.planet == p);
}

const _unixEpochJd = 2440587.5;
const _nakshatraSpan = 360 / 27;

double skyJulianDay(DateTime utc) =>
    _unixEpochJd +
    utc.toUtc().millisecondsSinceEpoch / Duration.millisecondsPerDay;

DateTime _fromJd(double jd) => DateTime.fromMillisecondsSinceEpoch(
  ((jd - _unixEpochJd) * Duration.millisecondsPerDay).round(),
  isUtc: true,
);

double _norm(double degrees) {
  final v = degrees % 360;
  return v < 0 ? v + 360 : v;
}

/// Works out [SkyFacts] at [nowUtc], with sign changes up to
/// [upcomingDays] ahead.
SkyFacts computeSkyFacts({
  required DateTime nowUtc,
  required SkySampler sample,
  int upcomingDays = 90,
}) {
  final start = skyJulianDay(nowUtc);

  int signAt(SkyPlanet p, double jd) =>
      (_norm(sample(p, jd).longitude) / 30).floor() % 12;
  int nakshatraAt(SkyPlanet p, double jd) =>
      (_norm(sample(p, jd).longitude) / _nakshatraSpan).floor() % 27;

  /// First moment after [from] where [part] changes, searched up to [to].
  (double, int)? nextChange(
    int Function(double jd) part,
    double from,
    double to,
    double step,
    double precision,
  ) {
    final current = part(from);
    var jd = from;
    while (jd < to) {
      final next = jd + step > to ? to : jd + step;
      final value = part(next);
      if (value != current) {
        var low = jd;
        var high = next;
        while (high - low > precision) {
          final mid = (low + high) / 2;
          if (part(mid) == current) {
            low = mid;
          } else {
            high = mid;
          }
        }
        return (high, part(high));
      }
      jd = next;
    }
    return null;
  }

  const minute = 1 / 1440;
  final planets = <PlanetNow>[];
  for (final p in SkyPlanet.values) {
    final s = sample(p, start);
    final lon = _norm(s.longitude);
    final (maxDays, step) = p._scan;
    final change = nextChange(
      (jd) => signAt(p, jd),
      start,
      start + maxDays,
      step,
      minute,
    );
    planets.add(
      PlanetNow(
        planet: p,
        longitude: lon,
        sign: (lon / 30).floor() % 12,
        nakshatra: (lon / _nakshatraSpan).floor() % 27,
        pada: ((lon % _nakshatraSpan) / (_nakshatraSpan / 4)).floor() + 1,
        retrograde: p.showsRetrograde && s.speed < 0,
        nextSignAt: change == null ? null : _fromJd(change.$1),
        nextSign: change?.$2,
      ),
    );
  }

  final moonNak = nextChange(
    (jd) => nakshatraAt(SkyPlanet.moon, jd),
    start,
    start + 1.6,
    0.1,
    minute,
  );

  final upcoming = <SignChange>[];
  final end = start + upcomingDays;
  for (final p in SkyPlanet.values) {
    if (p == SkyPlanet.moon) continue;
    final (_, step) = p._scan;
    var from = start;
    var sign = signAt(p, from);
    while (true) {
      final change = nextChange((jd) => signAt(p, jd), from, end, step, minute);
      if (change == null) break;
      upcoming.add(
        SignChange(
          planet: p,
          from: sign,
          to: change.$2,
          at: _fromJd(change.$1),
        ),
      );
      // Step just past the change so it is not found again.
      from = change.$1 + minute;
      sign = change.$2;
    }
  }
  upcoming.sort((a, b) => a.at.compareTo(b.at));

  final moon = planets.firstWhere((e) => e.planet == SkyPlanet.moon);
  return SkyFacts(
    at: nowUtc.toUtc(),
    planets: planets,
    moonNakshatraEnds: moonNak == null ? null : _fromJd(moonNak.$1),
    moonNextNakshatra: moonNak?.$2 ?? (moon.nakshatra + 1) % 27,
    upcoming: upcoming,
  );
}
