import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

import 'current_location.dart';
import 'time_zone_coordinates.dart';

/// The phone's time zone setting (an IANA id such as 'America/Chicago'),
/// or null when it can't be read.
final deviceTimeZoneProvider = FutureProvider<String?>((ref) async {
  try {
    final id = (await FlutterTimezone.getLocalTimezone()).identifier;
    return id.trim().isEmpty ? null : id;
  } catch (_) {
    return null;
  }
});

/// [zone] under its current name ('Asia/Calcutta' → 'Asia/Kolkata').
String canonicalZone(String zone) => zoneAliases[zone] ?? zone;

bool sameZone(String a, String b) => canonicalZone(a) == canonicalZone(b);

/// The principal city of time zone [zone], e.g. Chicago for
/// 'America/Chicago'. Null for zones with no city (UTC, Etc/GMT+5).
CurrentLocation? timeZonePlace(String zone) {
  final canonical = canonicalZone(zone);
  final coordinates = zoneCoordinates[canonical];
  if (coordinates == null) return null;
  final (latitude, longitude) = coordinates;
  return CurrentLocation(
    latitude: latitude,
    longitude: longitude,
    timezone: _knownZone(zone, canonical),
    city: canonical.split('/').last.replaceAll('_', ' '),
  );
}

/// Whichever of the two names the time zone database knows.
String _knownZone(String zone, String canonical) => knownZoneName(zone);

/// Zones the time zone database has folded into another zone with the
/// same clock, where the old name is no longer in the database but we
/// keep its own place (coordinates and city).
const Map<String, String> zoneClocks = {
  'Arctic/Longyearbyen': 'Europe/Berlin',
};

/// [zone] itself if the time zone database has it, otherwise the zone
/// whose clock it now follows (a renamed or merged zone). Returns [zone]
/// unchanged if none is known, so the caller's error stays meaningful.
String knownZoneName(String zone) {
  for (final name in [zone, ?zoneAliases[zone], ?zoneClocks[zone]]) {
    try {
      tz.getLocation(name);
      return name;
    } catch (_) {}
  }
  return zone;
}

/// The time zone database entry for [zone], following renamed zones.
tz.Location tzLocation(String zone) => tz.getLocation(knownZoneName(zone));
