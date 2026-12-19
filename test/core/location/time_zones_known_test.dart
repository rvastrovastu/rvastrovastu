import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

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

  test('Longyearbyen follows Central European time', () {
    expect(knownZoneName('Arctic/Longyearbyen'), isNot('Arctic/Longyearbyen'));
    expect(tzLocation('Arctic/Longyearbyen').name, 'Europe/Berlin');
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
