import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_initialization.dart';
import '../../../core/telemetry/telemetry.dart';
import '../domain/angan.dart';

/// The angan, kept on the phone first and, for email accounts, also in
/// `angan_state`, so the plant and its days follow them to a new phone.
/// Cloud failures never reach the user.
class AnganRepository {
  const AnganRepository();

  static const prefsKey = 'tulsi_angan_v1';
  static const table = 'angan_state';

  SupabaseClient? get _client =>
      AppInitialization.supabaseAvailable ? AppInitialization.supabase : null;

  String? get _userId {
    final user = _client?.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.id;
  }

  Future<AnganState> load() async {
    final local = await _loadLocal();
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
      if (raw is! Map) {
        if (local.setup) await _push(local);
        return local;
      }
      final cloud = AnganState.fromJson(Map<String, dynamic>.from(raw));
      final merged = mergeAngan(local, cloud);
      final mergedJson = jsonEncode(merged.toJson());
      if (mergedJson != jsonEncode(local.toJson())) await _saveLocal(merged);
      if (mergedJson != jsonEncode(cloud.toJson())) await _push(merged);
      return merged;
    } catch (error, stack) {
      debugPrint('Angan download skipped: $error');
      Telemetry.recordError(error, stack, reason: 'angan_pull');
      return local;
    }
  }

  Future<void> save(AnganState state) async {
    await _saveLocal(state);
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

  Future<void> _saveLocal(AnganState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, jsonEncode(state.toJson()));
    } catch (error) {
      debugPrint('Angan save failed: $error');
    }
  }
}
