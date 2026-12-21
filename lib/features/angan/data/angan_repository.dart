import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_initialization.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/storage/device_owner.dart';
import '../domain/angan.dart';

/// The angan, kept on the phone first and, for email accounts, also in
/// `angan_state`, so the plant and its days follow them to a new phone.
/// Cloud failures never reach the user.
class AnganRepository {
  const AnganRepository();

  static const prefsKey = 'tulsi_angan_v1';

  /// Whose account this phone's copy was last saved for (none: a guest's).
  /// Logging out keeps the plant on the phone; this stops it from being
  /// merged into a different account that signs in later.
  static const ownerKey = 'tulsi_angan_owner';
  static const table = 'angan_state';

  SupabaseClient? get _client =>
      AppInitialization.supabaseAvailable ? AppInitialization.supabase : null;

  String? get _userId {
    final user = _client?.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.id;
  }

  Future<AnganState> load() async {
    final signedIn = _userId;
    if (signedIn != null) await DeviceDataOwner.claimFor(signedIn);
    final local = await _loadLocal();
    final owner = await _owner();
    final client = _client;
    final uid = _userId;
    if (client == null || uid == null) return local;
    try {
      final row = await client
          .from(table)
          .select('state')
          .eq('user_id', uid)
          .maybeSingle();
      final raw = row?['state'];
      final cloud = raw is Map
          ? AnganState.fromJson(Map<String, dynamic>.from(raw))
          : null;
      final next = anganOnSignIn(
        uid: uid,
        local: local,
        localOwner: owner,
        cloud: cloud,
      );
      final nextJson = jsonEncode(next.toJson());
      if (nextJson != jsonEncode(local.toJson()) || owner != uid) {
        await _saveLocal(next, owner: uid);
      }
      if (next.setup &&
          (cloud == null || nextJson != jsonEncode(cloud.toJson()))) {
        await _push(next);
      }
      return next;
    } catch (error, stack) {
      debugPrint('Angan download skipped: $error');
      Telemetry.recordError(error, stack, reason: 'angan_pull');
      // Offline: show this phone's copy only if it is this account's or a
      // guest's; it merges with the account's copy next time.
      return owner == null || owner == uid ? local : const AnganState();
    }
  }

  Future<void> save(AnganState state) async {
    // Signed in, the copy is the account's; as a guest it stays with
    // whoever it was (a guest's own, or the last account's plant).
    await _saveLocal(state, owner: _userId);
    await _push(state);
  }

  Future<void> _push(AnganState state) async {
    final client = _client;
    final uid = _userId;
    if (client == null || uid == null) return;
    try {
      await client.from(table).upsert({
        'user_id': uid,
        'state': state.toJson(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (error, stack) {
      debugPrint('Angan upload skipped: $error');
      Telemetry.recordError(error, stack, reason: 'angan_push');
    }
  }

  Future<AnganState> _loadLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(prefsKey);
      if (raw == null) return const AnganState();
      return AnganState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AnganState();
    }
  }

  Future<String?> _owner() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(ownerKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveLocal(AnganState state, {String? owner}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, jsonEncode(state.toJson()));
      if (owner != null) await prefs.setString(ownerKey, owner);
    } catch (error) {
      debugPrint('Angan save failed: $error');
    }
  }
}
