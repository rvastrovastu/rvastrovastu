import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/cloud_state.dart';
import '../../core/storage/device_owner.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

/// The three small daily practices on Today.
enum SadhanaItem { japa, diya, vidhi }

/// Which practices were done on which days: the last 400 days, kept on the
/// phone and, for email accounts, in the account.
class SadhanaLog {
  final Map<String, Set<SadhanaItem>> days;

  const SadhanaLog(this.days);

  static String keyOf(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Set<SadhanaItem> on(DateTime day) => days[keyOf(day)] ?? const {};

  /// Days in a row with at least one practice, ending today (or yesterday,
  /// if today has none yet). One missed day in any seven keeps the streak
  /// going, so a busy day doesn't undo weeks of practice.
  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (on(day).isEmpty) day = day.subtract(const Duration(days: 1));
    var count = 0;
    final skipped = <DateTime>[];
    for (var i = 0; i < 400; i++) {
      if (on(day).isNotEmpty) {
        count++;
      } else {
        // Allowed only if no other day was skipped in the 7 days after it.
        final recent = skipped.any((s) => s.difference(day).inDays < 7);
        if (recent || count == 0) break;
        skipped.add(day);
      }
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  Map<String, dynamic> toJson() => {
    for (final e in days.entries) e.key: [for (final i in e.value) i.name],
  };

  static SadhanaLog fromJson(Map<String, dynamic> json) => SadhanaLog({
    for (final e in json.entries)
      e.key: {
        for (final n in (e.value as List)) ?SadhanaItem.values.asNameMap()[n],
      },
  });
}

final sadhanaProvider = AsyncNotifierProvider<SadhanaNotifier, SadhanaLog>(
  SadhanaNotifier.new,
);

class SadhanaNotifier extends AsyncNotifier<SadhanaLog> {
  static const _key = 'sadhana_log_v1';
  static const _cloud = CloudState('sadhana');

  /// How far back days are kept; the streak can run this long.
  static const keepDays = 400;

  @override
  Future<SadhanaLog> build() async {
    // Signing in brings the account's practice days back.
    ref.watch(authUserIdProvider);
    final uid = DeviceDataOwner.signedInId;
    if (uid != null) await DeviceDataOwner.claimFor(uid);
    final local = await _loadLocal();
    if (uid == null) return local;
    final raw = await _cloud.pull();
    if (raw == null) {
      if (local.days.isNotEmpty) await _cloud.push(local.toJson());
      return local;
    }
    final cloud = _parse(raw);
    final merged = SadhanaLog({
      for (final k in {...cloud.days.keys, ...local.days.keys})
        k: {...?cloud.days[k], ...?local.days[k]},
    });
    final json = merged.toJson();
    await _saveLocal(merged);
    if (jsonEncode(json) != jsonEncode(cloud.toJson())) await _cloud.push(json);
    return merged;
  }

  static SadhanaLog _parse(Map<String, dynamic> raw) {
    try {
      return SadhanaLog.fromJson(raw);
    } catch (_) {
      return const SadhanaLog({});
    }
  }

  Future<SadhanaLog> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const SadhanaLog({});
    try {
      return _parse(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const SadhanaLog({});
    }
  }

  Future<void> _saveLocal(SadhanaLog log) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(log.toJson()));
  }

  Future<void> set(SadhanaItem item, bool done, {DateTime? on}) async {
    final day = on ?? DateTime.now();
    final key = SadhanaLog.keyOf(day);
    final current = state.value ?? const SadhanaLog({});
    final limit = SadhanaLog.keyOf(
      day.subtract(const Duration(days: keepDays)),
    );
    final days = <String, Set<SadhanaItem>>{
      for (final e in current.days.entries)
        if (e.key.compareTo(limit) >= 0) e.key: {...e.value},
    };
    final items = days.putIfAbsent(key, () => <SadhanaItem>{});
    done ? items.add(item) : items.remove(item);
    if (items.isEmpty) days.remove(key);
    final next = SadhanaLog(days);
    state = AsyncData(next);
    await _saveLocal(next);
    await _cloud.push(next.toJson());
  }
}
