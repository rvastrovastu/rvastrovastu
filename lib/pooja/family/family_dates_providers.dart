import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_initialization.dart';
import '../../core/telemetry/telemetry.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/festivals/month/hindu_month.dart';
import '../../features/festivals/presentation/providers/festival_calendar_provider.dart';
import '../../core/storage/device_owner.dart';
import 'family_date.dart';

/// Family dates are kept on the phone first. With an email account they
/// are also saved in `family_dates`, so they follow the family to a new
/// phone (guests keep them on the phone only).
class FamilyDatesStore {
  const FamilyDatesStore();

  static const _key = 'family_dates_v1';
  static const table = 'family_dates';

  SupabaseClient? get _client =>
      AppInitialization.supabaseAvailable ? AppInitialization.supabase : null;

  String? get _userId {
    final user = _client?.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.id;
  }

  Future<List<FamilyDate>> loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          ?FamilyDate.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLocal(List<FamilyDate> all) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode([for (final d in all) d.toJson()]));
  }

  /// Rows saved with the account, including deleted markers.
  Future<List<FamilyDate>> pull() async {
    final client = _client;
    final uid = _userId;
    if (client == null || uid == null) return const [];
    try {
      final rows = await client.from(table).select('data');
      return [
        for (final row in rows)
          ?FamilyDate.fromJson(Map<String, dynamic>.from(row['data'] as Map)),
      ];
    } catch (error, stack) {
      debugPrint('Family dates download skipped: $error');
      Telemetry.recordError(error, stack, reason: 'family_dates_pull');
      return const [];
    }
  }

  Future<void> push(FamilyDate entry) async {
    final client = _client;
    final uid = _userId;
    if (client == null || uid == null) return;
    try {
      await client.from(table).upsert({
        'user_id': uid,
        'id': entry.id,
        'data': entry.toJson(),
        'updated_at': entry.updatedAt.toUtc().toIso8601String(),
        'deleted': entry.deleted,
      });
    } catch (error, stack) {
      debugPrint('Family date upload skipped: $error');
      Telemetry.recordError(error, stack, reason: 'family_dates_push');
    }
  }
}

final familyDatesStoreProvider = Provider((ref) => const FamilyDatesStore());

/// Every family date (deleted ones left out), newest change wins between
/// this phone and the account.
final familyDatesProvider =
    AsyncNotifierProvider<FamilyDatesNotifier, List<FamilyDate>>(
      FamilyDatesNotifier.new,
    );

class FamilyDatesNotifier extends AsyncNotifier<List<FamilyDate>> {
  /// Including deleted markers, so a sync can't bring a deleted date back.
  List<FamilyDate> _all = const [];

  FamilyDatesStore get _store => ref.read(familyDatesStoreProvider);

  @override
  Future<List<FamilyDate>> build() async {
    // Sign-in or sign-out: merge again.
    ref.watch(authUserIdProvider);
    final uid = DeviceDataOwner.signedInId;
    if (uid != null) await DeviceDataOwner.claimFor(uid);
    _all = await _store.loadLocal();
    final remote = await _store.pull();
    // Signed in: merge, and send up dates saved on this phone before
    // (even when the account has none yet).
    if (uid != null && (remote.isNotEmpty || _all.isNotEmpty)) {
      final byId = {for (final d in _all) d.id: d};
      for (final r in remote) {
        final mine = byId[r.id];
        if (mine == null || r.updatedAt.isAfter(mine.updatedAt)) byId[r.id] = r;
      }
      // Dates added on this phone before signing in go up to the account.
      final remoteIds = {for (final r in remote) r.id};
      for (final d in byId.values) {
        if (!remoteIds.contains(d.id)) await _store.push(d);
      }
      _all = byId.values.toList();
      await _store.saveLocal(_all);
    }
    return _visible();
  }

  List<FamilyDate> _visible() => [
    for (final d in _all)
      if (!d.deleted) d,
  ];

  Future<void> save(FamilyDate entry) async {
    // Let the first load finish, so it can't replace this change.
    await future;
    _all = [
      for (final d in _all)
        if (d.id != entry.id) d,
      entry,
    ];
    await _store.saveLocal(_all);
    state = AsyncData(_visible());
    await _store.push(entry);
  }

  Future<void> remove(String id) async {
    await future;
    final now = DateTime.now();
    FamilyDate? removed;
    _all = [
      for (final d in _all)
        if (d.id == id)
          removed = d.copyWith(deleted: true, updatedAt: now)
        else
          d,
    ];
    await _store.saveLocal(_all);
    state = AsyncData(_visible());
    if (removed != null) await _store.push(removed);
  }
}

/// About thirteen months of Hindu calendar days from today at the
/// calendar's place, to find each family date's next day. Null without a
/// place.
final familyCalendarDaysProvider = FutureProvider<List<HinduDay>?>((ref) async {
  final place = await ref.watch(festivalPlaceProvider.future);
  if (place == null) return null;
  final now = DateTime.now();
  final from = DateTime(now.year, now.month);
  final to = DateTime(now.year, now.month + 14, 0);
  final data = await ref
      .watch(lunarCalendarRepositoryProvider)
      .calculate(
        fromDate: from,
        toDate: to,
        latitude: place.latitude,
        longitude: place.longitude,
        timezone: place.timezone,
      );
  return [
    for (var m = 0; m < 14; m++)
      ...buildHinduMonth(
        data,
        DateTime(now.year, now.month + m).year,
        DateTime(now.year, now.month + m).month,
      ),
  ];
});

/// A family date with its next day (null when it can't be worked out).
typedef UpcomingFamilyDate = ({FamilyDate entry, DateTime? next});

/// Family dates soonest first; those without a next day at the end.
final upcomingFamilyDatesProvider = FutureProvider<List<UpcomingFamilyDate>>((
  ref,
) async {
  final dates = await ref.watch(familyDatesProvider.future);
  if (dates.isEmpty) return const [];
  List<HinduDay> days = const [];
  if (dates.any((d) => d.byTithi)) {
    try {
      days = await ref.watch(familyCalendarDaysProvider.future) ?? const [];
    } catch (error) {
      debugPrint('Family calendar unavailable: $error');
    }
  }
  final today = DateTime.now();
  final out = [
    for (final d in dates) (entry: d, next: nextFamilyDate(d, today, days)),
  ];
  out.sort((a, b) {
    if (a.next == null) return b.next == null ? 0 : 1;
    if (b.next == null) return -1;
    return a.next!.compareTo(b.next!);
  });
  return out;
});
