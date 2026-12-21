import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/cloud_state.dart';
import '../../../core/storage/device_owner.dart';
import '../domain/daily_loop.dart';

/// What the user has done in the daily loop: kept on the device and, for
/// email accounts, in the account (see [DailyLoopStorage.sync]).
class DailyLoopRecord {
  /// Days ('yyyy-mm-dd') the daily remedy was done.
  final Set<String> remedyDays;

  /// Night check-in answers by day.
  final Map<String, CheckIn> checkIns;

  const DailyLoopRecord({
    this.remedyDays = const {},
    this.checkIns = const {},
  });

  Map<String, dynamic> toJson() => {
    'remedy': remedyDays.toList()..sort(),
    'checkIns': {for (final e in checkIns.entries) e.key: e.value.name},
  };

  static DailyLoopRecord fromJson(Map<String, dynamic> j) => DailyLoopRecord(
    remedyDays: {
      if (j['remedy'] is List)
        for (final d in j['remedy'] as List)
          if (d is String) d,
    },
    checkIns: {
      if (j['checkIns'] is Map)
        for (final e in (j['checkIns'] as Map).entries)
          if (e.key is String && CheckIn.values.asNameMap()[e.value] != null)
            e.key as String: CheckIn.values.asNameMap()[e.value]!,
    },
  );

  /// Both copies together: every remedy day, every check-in (this phone's
  /// answer wins a clash).
  static DailyLoopRecord merge(DailyLoopRecord phone, DailyLoopRecord cloud) =>
      DailyLoopRecord(
        remedyDays: {...cloud.remedyDays, ...phone.remedyDays},
        checkIns: {...cloud.checkIns, ...phone.checkIns},
      );

  DailyLoopRecord copyWith({
    Set<String>? remedyDays,
    Map<String, CheckIn>? checkIns,
  }) => DailyLoopRecord(
    remedyDays: remedyDays ?? this.remedyDays,
    checkIns: checkIns ?? this.checkIns,
  );
}

class DailyLoopStorage {
  static const _remedy = 'daily_loop_remedy_days';
  static const _checkIns = 'daily_loop_check_ins';

  /// Older days are dropped; streaks and match rates only look back
  /// this far.
  static const keepDays = 400;

  const DailyLoopStorage();

  Future<DailyLoopRecord> load() async {
    final prefs = await SharedPreferences.getInstance();
    final checkIns = <String, CheckIn>{};
    try {
      final raw = prefs.getString(_checkIns);
      if (raw != null) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          final answer = CheckIn.values.asNameMap()[entry.value];
          if (answer != null) checkIns[entry.key] = answer;
        }
      }
    } on FormatException {
      // Corrupt data: start again.
    }
    return DailyLoopRecord(
      remedyDays: (prefs.getStringList(_remedy) ?? const []).toSet(),
      checkIns: checkIns,
    );
  }

  static const _cloud = CloudState('daily_loop');

  /// For an email account: this phone's copy and the account's, merged,
  /// saved on both. Otherwise just this phone's.
  Future<DailyLoopRecord> sync(DateTime today) async {
    final uid = DeviceDataOwner.signedInId;
    if (uid == null) return load();
    await DeviceDataOwner.claimFor(uid);
    final local = await load();
    final raw = await _cloud.pull();
    if (raw == null) {
      if (local.remedyDays.isNotEmpty || local.checkIns.isNotEmpty) {
        await _cloud.push(local.toJson());
      }
      return local;
    }
    final cloud = DailyLoopRecord.fromJson(raw);
    final merged = DailyLoopRecord.merge(local, cloud);
    await _saveLocal(merged, today);
    if (jsonEncode(merged.toJson()) != jsonEncode(cloud.toJson())) {
      await _cloud.push(merged.toJson());
    }
    return merged;
  }

  Future<void> save(DailyLoopRecord record, DateTime today) async {
    await _saveLocal(record, today);
    await _cloud.push(record.toJson());
  }

  Future<void> _saveLocal(DailyLoopRecord record, DateTime today) async {
    final prefs = await SharedPreferences.getInstance();
    final oldest = dayKey(
      DateTime(today.year, today.month, today.day - keepDays),
    );
    bool keep(String day) => day.compareTo(oldest) >= 0;

    await prefs.setStringList(_remedy, [
      for (final day in record.remedyDays)
        if (keep(day)) day,
    ]..sort());
    await prefs.setString(
      _checkIns,
      jsonEncode({
        for (final entry in record.checkIns.entries)
          if (keep(entry.key)) entry.key: entry.value.name,
      }),
    );
  }
}
