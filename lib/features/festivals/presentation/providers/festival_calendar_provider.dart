import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/time/app_clock_provider.dart';

import '../../../../core/location/current_location.dart';
import '../../../../core/location/current_location_provider.dart';
import '../../../../core/location/device_time_zone.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../panchang/presentation/providers/panchang_location_provider.dart';
import '../../data/repositories/swiss_ephemeris_lunar_calendar_repository.dart';
import '../../domain/entities/calendar_observance.dart';
import '../../domain/entities/indian_region.dart';
import '../../domain/repositories/lunar_calendar_repository.dart';
import '../../domain/usecases/build_festival_calendar.dart';

final lunarCalendarRepositoryProvider = Provider<LunarCalendarRepository>(
  (ref) => SwissEphemerisLunarCalendarRepository(),
);

/// "Today" for the calendar. Read once so the 12-month calculation is not
/// repeated every minute; overridable in tests.
/// Today's date. It follows the app clock, so the festival shown changes at
/// midnight even when the app stays open.
final festivalTodayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(appClockProvider);
  return DateTime(now.year, now.month, now.day);
});

/// Where festival dates are calculated for.
class FestivalPlace {
  final double latitude;
  final double longitude;
  final String timezone;

  /// City name when the place comes from the birth profile; `null` for the
  /// device's current location.
  final String? fallbackCity;

  const FestivalPlace({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.fallbackCity,
  });

  @override
  bool operator ==(Object other) =>
      other is FestivalPlace &&
      other.latitude.toStringAsFixed(2) == latitude.toStringAsFixed(2) &&
      other.longitude.toStringAsFixed(2) == longitude.toStringAsFixed(2) &&
      other.timezone == timezone;

  @override
  int get hashCode => Object.hash(
    latitude.toStringAsFixed(2),
    longitude.toStringAsFixed(2),
    timezone,
  );
}

/// The same place as Today's Panchang (see [resolvePanchangPlace]):
/// GPS, else the phone's time zone, else the birth-profile city. `null`
/// when none of them is available.
final festivalPlaceProvider = FutureProvider<FestivalPlace?>((ref) async {
  final profile = ref.watch(birthProfileProvider);

  CurrentLocation? live;
  try {
    live = await ref.watch(currentLocationProvider.future);
  } catch (_) {
    // Fall through to the time zone and the birth profile.
  }
  final zone = live == null
      ? await ref.watch(deviceTimeZoneProvider.future)
      : null;

  final place = resolvePanchangPlace(
    live: live,
    deviceZone: zone,
    profile: profile,
  );
  if (place == null) return null;
  return FestivalPlace(
    latitude: place.location.latitude,
    longitude: place.location.longitude,
    timezone: place.location.timezone,
    fallbackCity: place.isFallback ? place.location.city : null,
  );
});

class FestivalCalendar {
  final FestivalPlace place;
  final DateTime from;
  final DateTime to;
  final List<CalendarObservance> observances;

  const FestivalCalendar({
    required this.place,
    required this.from,
    required this.to,
    required this.observances,
  });

  List<CalendarObservance> inMonth(int year, int month) => observances
      .where((o) => o.date.year == year && o.date.month == month)
      .toList();

  FestivalCalendar where(bool Function(CalendarObservance) test) =>
      FestivalCalendar(
        place: place,
        from: from,
        to: to,
        observances: observances.where(test).toList(),
      );

  /// Every festival on the first date from [today] on that has one: all-India
  /// festivals, regional festivals shown for [region] (every state's when
  /// none is chosen) and other faiths' festivals. Monthly vrats, Ekadashis
  /// and full and new moons are left out. All-India festivals come first.
  List<CalendarObservance> nextFestivals(DateTime today, IndianRegion? region) {
    final candidates =
        observances
            .where((o) => !o.date.isBefore(today))
            .where((o) => isHighlightFestival(o.id) && o.id.shownIn(region))
            .toList()
          ..sort((a, b) {
            final byDate = a.date.compareTo(b.date);
            if (byDate != 0) return byDate;
            return a.id.category.index.compareTo(b.id.category.index);
          });
    if (candidates.isEmpty) return const [];
    final first = candidates.first.date;
    final seen = <ObservanceId>{};
    return [
      for (final o in candidates)
        if (o.date == first && seen.add(o.id)) o,
    ];
  }

  List<CalendarObservance> upcoming(DateTime today, {bool majorOnly = false}) =>
      observances
          .where((o) => !o.date.isBefore(today))
          .where((o) => !majorOnly || o.id.isMajorFestival)
          .toList();
}

/// Festivals for the "Next festival" card: not monthly vrats, Ekadashis or
/// full and new moons.
bool isHighlightFestival(ObservanceId id) => switch (id.category) {
  ObservanceCategory.festival ||
  ObservanceCategory.regional ||
  ObservanceCategory.otherFaiths => true,
  _ => false,
};

/// The next ~10 weeks of every festival, before the reminders' state
/// filter: what Today's "Next festival" card shows.
final upcomingAllFestivalsProvider = FutureProvider<FestivalCalendar?>(
  (ref) => ref.watch(_upcomingCalendarProvider.future),
);

/// The state whose regional festivals the user follows, or `null` for
/// none chosen. Saved on the device.
final festivalRegionProvider =
    AsyncNotifierProvider<FestivalRegionNotifier, IndianRegion?>(
      FestivalRegionNotifier.new,
    );

class FestivalRegionNotifier extends AsyncNotifier<IndianRegion?> {
  static const _key = 'festival_region';

  @override
  Future<IndianRegion?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return IndianRegion.values.asNameMap()[prefs.getString(_key)];
  }

  Future<void> choose(IndianRegion? region) async {
    state = AsyncData(region);
    final prefs = await SharedPreferences.getInstance();
    if (region == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, region.name);
    }
  }
}

/// Twelve months of festivals and vrats starting with the current month,
/// for the chosen state: all-India observances plus that state's regional
/// festivals, or every regional festival when no state is chosen.
final festivalCalendarProvider = FutureProvider<FestivalCalendar?>((ref) async {
  final calendar = await ref.watch(_fullYearCalendarProvider.future);
  if (calendar == null) return null;
  final region = await ref.watch(festivalRegionProvider.future);
  return calendar.where((o) => o.id.shownIn(region));
});

final _fullYearCalendarProvider = FutureProvider<FestivalCalendar?>((
  ref,
) async {
  final today = ref.watch(festivalTodayProvider);
  final repository = ref.watch(lunarCalendarRepositoryProvider);
  final place = await ref.watch(festivalPlaceProvider.future);
  if (place == null) return null;

  final from = DateTime(today.year, today.month);
  final to = DateTime(today.year, today.month + 12, 0);

  final data = await repository.calculate(
    fromDate: from,
    toDate: to,
    latitude: place.latitude,
    longitude: place.longitude,
    timezone: place.timezone,
  );

  return FestivalCalendar(
    place: place,
    from: from,
    to: to,
    observances: const BuildFestivalCalendar()(
      data,
      fromDate: from,
      toDate: to,
    ),
  );
});

/// The next ~10 weeks only: what Home's next-festival card and the
/// evening reminders need. Much cheaper than the full-year calendar, so it
/// can run while the Today screen loads. Regional festivals are included
/// only for the state the user chose.
final upcomingFestivalsProvider = FutureProvider<FestivalCalendar?>((
  ref,
) async {
  final calendar = await ref.watch(_upcomingCalendarProvider.future);
  if (calendar == null) return null;
  final region = await ref.watch(festivalRegionProvider.future);
  return calendar.where(
    (o) =>
        !o.id.isRegional || (region != null && o.id.regions.contains(region)),
  );
});

final _upcomingCalendarProvider = FutureProvider<FestivalCalendar?>((
  ref,
) async {
  final today = ref.watch(festivalTodayProvider);
  final repository = ref.watch(lunarCalendarRepositoryProvider);
  final place = await ref.watch(festivalPlaceProvider.future);
  if (place == null) return null;

  final to = DateTime(today.year, today.month, today.day + 75);

  final data = await repository.calculate(
    fromDate: today,
    toDate: to,
    latitude: place.latitude,
    longitude: place.longitude,
    timezone: place.timezone,
  );

  return FestivalCalendar(
    place: place,
    from: today,
    to: to,
    observances: const BuildFestivalCalendar()(
      data,
      fromDate: today,
      toDate: to,
    ),
  );
});
