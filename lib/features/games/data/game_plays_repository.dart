import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_initialization.dart';
import '../../../core/storage/device_owner.dart';
import '../../../core/telemetry/telemetry.dart';

/// One finished daily puzzle.
class GamePlay {
  final DateTime day;
  final int seconds;
  final int hints;

  const GamePlay({required this.day, required this.seconds, this.hints = 0});

  String get key => dayKey(day);

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime? parseDay(String key) {
    final parts = key.split('-').map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    return DateTime(parts[0]!, parts[1]!, parts[2]!);
  }
}

/// Daily game results: kept on the phone first, and for email accounts
/// also in `game_plays`, so the streak follows them to a new phone.
/// Guests and phones without the backend keep results on the phone only.
/// Cloud failures never reach the player.
class GamePlaysRepository {
  final String game;

  const GamePlaysRepository({this.game = 'tara_path'});

  static const table = 'game_plays';

  /// Older results are dropped; the streak only looks back this far.
  static const keepDays = 400;

  String get _prefsKey => 'game_plays_$game';

  SupabaseClient? get _client =>
      AppInitialization.supabaseAvailable ? AppInitialization.supabase : null;

  String? get _userId {
    final user = _client?.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.id;
  }

  /// Every saved result, phone and cloud together (the phone's wins a tie).
  Future<Map<String, GamePlay>> load() async {
    final uid = _userId;
    if (uid != null) await DeviceDataOwner.claimFor(uid);
    final plays = await _loadLocal();
    final client = _client;
    if (client == null || uid == null) return plays;
    try {
      final rows = await client
          .from(table)
          .select('day, seconds, hints')
          .eq('game', game)
          .order('day', ascending: false)
          .limit(keepDays);
      var added = false;
      final inAccount = <String>{};
      for (final row in rows) {
        final day = GamePlay.parseDay(row['day'] as String);
        if (day == null) continue;
        final key = GamePlay.dayKey(day);
        inAccount.add(key);
        if (plays.containsKey(key)) continue;
        plays[key] = GamePlay(
          day: day,
          seconds: (row['seconds'] as num).toInt(),
          hints: (row['hints'] as num?)?.toInt() ?? 0,
        );
        added = true;
      }
      if (added) await _saveLocal(plays);
      // Today's play saved on this phone before signing in joins the
      // account, so circle boards have it too. The server takes only the
      // current puzzle (a day either side), so older ones stay on the phone,
      // where they still count for the streak.
      final now = DateTime.now();
      final from = GamePlay.dayKey(
        DateTime(now.year, now.month, now.day - 1),
      );
      final missing = [
        for (final p in plays.values)
          if (!inAccount.contains(p.key) && p.key.compareTo(from) >= 0) p,
      ];
      if (missing.isNotEmpty) {
        await client.from(table).upsert([
          for (final p in missing)
            {
              'user_id': uid,
              'game': game,
              'day': p.key,
              'seconds': p.seconds.clamp(1, 86400),
              'hints': p.hints.clamp(0, 100),
            },
        ], ignoreDuplicates: true);
      }
    } catch (error, stack) {
      debugPrint('Game plays download skipped: $error');
      Telemetry.recordError(error, stack, reason: 'game_plays_pull');
    }
    return plays;
  }

  /// Saves today's result on the phone, then in the account.
  Future<void> record(GamePlay play) async {
    final plays = await _loadLocal();
    if (plays.containsKey(play.key)) return;
    plays[play.key] = play;
    await _saveLocal(plays);
    final client = _client;
    final uid = _userId;
    if (client == null || uid == null) return;
    try {
      await client.from(table).upsert({
        'user_id': uid,
        'game': game,
        'day': play.key,
        'seconds': play.seconds.clamp(1, 86400),
        'hints': play.hints.clamp(0, 100),
      }, ignoreDuplicates: true);
    } catch (error, stack) {
      debugPrint('Game play upload skipped: $error');
      Telemetry.recordError(error, stack, reason: 'game_plays_push');
    }
  }

  Future<Map<String, GamePlay>> _loadLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return {};
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in map.entries)
          if (GamePlay.parseDay(e.key) case final day?)
            e.key: GamePlay(
              day: day,
              seconds: ((e.value as Map)['s'] as num).toInt(),
              hints: ((e.value as Map)['h'] as num?)?.toInt() ?? 0,
            ),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveLocal(Map<String, GamePlay> plays) async {
    final keys = plays.keys.toList()..sort();
    final kept = keys.length > keepDays
        ? keys.sublist(keys.length - keepDays)
        : keys;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        for (final k in kept) k: {'s': plays[k]!.seconds, 'h': plays[k]!.hints},
      }),
    );
  }
}
