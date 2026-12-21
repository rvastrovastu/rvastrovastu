import 'package:flutter/foundation.dart';

import '../config/app_initialization.dart';
import '../telemetry/telemetry.dart';
import 'device_owner.dart';

/// One small record per account and [kind] in `user_state`, for things
/// that used to live only on the phone. Email accounts only; cloud
/// failures never reach the user (the phone's copy is always kept).
class CloudState {
  final String kind;

  const CloudState(this.kind);

  static const table = 'user_state';

  /// The account's copy; null for a guest, offline, or none saved yet.
  Future<Map<String, dynamic>?> pull() async {
    final uid = DeviceDataOwner.signedInId;
    if (uid == null) return null;
    try {
      final row = await AppInitialization.supabase
          .from(table)
          .select('state')
          .eq('user_id', uid)
          .eq('kind', kind)
          .maybeSingle();
      final raw = row?['state'];
      return raw is Map ? Map<String, dynamic>.from(raw) : null;
    } catch (error, stack) {
      debugPrint('[$kind] download skipped: $error');
      Telemetry.recordError(error, stack, reason: '${kind}_pull');
      return null;
    }
  }

  Future<void> push(Map<String, dynamic> state) async {
    final uid = DeviceDataOwner.signedInId;
    if (uid == null) return;
    try {
      await AppInitialization.supabase.from(table).upsert({
        'user_id': uid,
        'kind': kind,
        'state': state,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (error, stack) {
      debugPrint('[$kind] upload skipped: $error');
      Telemetry.recordError(error, stack, reason: '${kind}_push');
    }
  }
}
