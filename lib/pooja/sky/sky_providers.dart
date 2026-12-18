import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swisseph/swisseph.dart';

import '../../core/astro/swiss_eph_loader.dart';
import 'sky_facts.dart';

/// Today's planet positions from the Swiss Ephemeris (sidereal, Lahiri,
/// mean node for Rahu, Ketu opposite). Pull to refresh on Today to update.
final skyFactsProvider = FutureProvider<SkyFacts>((ref) async {
  return calculateSkyFacts(DateTime.now().toUtc());
});

Future<SkyFacts> calculateSkyFacts(
  DateTime nowUtc, {
  int upcomingDays = 90,
}) async {
  const flags = seFlgSwiEph | seFlgSidereal | seFlgSpeed;
  final swe = await loadSwissEph();
  try {
    swe.setSidMode(seSidmLahiri);
    ({double longitude, double speed}) sample(SkyPlanet planet, double jd) {
      final body = switch (planet) {
        SkyPlanet.sun => seSun,
        SkyPlanet.moon => seMoon,
        SkyPlanet.mars => seMars,
        SkyPlanet.mercury => seMercury,
        SkyPlanet.jupiter => seJupiter,
        SkyPlanet.venus => seVenus,
        SkyPlanet.saturn => seSaturn,
        SkyPlanet.rahu || SkyPlanet.ketu => seMeanNode,
      };
      final r = swe.calcUt(jd, body, flags);
      final lon = planet == SkyPlanet.ketu ? r.longitude + 180 : r.longitude;
      return (longitude: lon, speed: r.longitudeSpeed);
    }

    return computeSkyFacts(
      nowUtc: nowUtc,
      sample: sample,
      upcomingDays: upcomingDays,
    );
  } finally {
    swe.close();
  }
}
