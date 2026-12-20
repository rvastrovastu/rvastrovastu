import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'package:rv_astro_vastu/core/location/device_time_zone.dart';
import 'package:rv_astro_vastu/core/location/time_zone_coordinates.dart';

void main() {
  setUpAll(tz.initializeTimeZones);

  test('every zone the app places on the map has a clock', () {
    final unknown = <String>[
      for (final zone in [...zoneCoordinates.keys, ...zoneAliases.keys])
        if (!_resolves(zone)) zone,
    ];
    expect(unknown, isEmpty);
  });

  test('Longyearbyen keeps Central European time and its own place', () {
    final winter = DateTime.utc(2026, 12, 19, 12);
    expect(
      tzLocation('Arctic/Longyearbyen').timeZone(winter.millisecondsSinceEpoch).offset,
      tzLocation('Europe/Berlin').timeZone(winter.millisecondsSinceEpoch).offset,
    );
    expect(timeZonePlace('Arctic/Longyearbyen')?.city, 'Longyearbyen');
  });
}

bool _resolves(String zone) {
  try {
    tzLocation(zone);
    return true;
  } catch (_) {
    return false;
  }
}
