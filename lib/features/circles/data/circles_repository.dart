import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_initialization.dart';
import '../domain/circle.dart';

/// Why a circle action didn't go through.
enum CircleProblem { accountNeeded, noSuchCircle, full, tooMany, failed }

class CircleException implements Exception {
  final CircleProblem problem;

  const CircleException(this.problem);
}

/// Circles live in Supabase; every change goes through its functions, which
/// check membership (see 20261223000000_circles.sql).
abstract class CirclesRepository {
  /// The signed-in user's id, or null for a guest or no account.
  String? get me;

  Future<List<Circle>> myCircles();
  Future<List<CircleMember>> members(String circleId);
  Future<Circle> create(String name, CircleKind kind, String myName);
  Future<Circle> join(String code, String myName);
  Future<void> leave(String circleId);
  Future<void> remove(String circleId, String userId);
  Future<void> setHidden(bool hidden);
  Future<List<DayRow>> dayBoard(String circleId, DateTime day);
  Future<List<WeekRow>> weekBoard(String circleId, DateTime weekStart);
  Future<Map<String, dynamic>?> friendAngan(String userId);
  Future<bool> bless(String userId, DateTime day);
  Future<bool> nudge(String userId, DateTime day);

  /// Blessings and nudges sent to me on [day].
  Future<List<CircleNote>> notesFor(DateTime day);

  /// My blessings to [userId]: how many in all, and whether one was sent
  /// on [day].
  Future<({int total, bool today})> myBlessingsTo(String userId, DateTime day);
  Future<void> shareChart(String userId, int rashi, int nakshatra);
  Future<void> unshareChart(String userId);

  /// Chart shares to and from me.
  Future<List<MoonShare>> chartShares();
}

class SupabaseCirclesRepository implements CirclesRepository {
  SupabaseClient? get _client =>
      AppInitialization.supabaseAvailable ? AppInitialization.supabase : null;

  @override
  String? get me {
    final user = _client?.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.id;
  }

  SupabaseClient _need() {
    final client = _client;
    if (client == null || me == null) {
      throw const CircleException(CircleProblem.accountNeeded);
    }
    return client;
  }

  Never _fail(Object error) {
    final text = error.toString();
    if (text.contains('account_needed')) {
      throw const CircleException(CircleProblem.accountNeeded);
    }
    if (text.contains('no_such_circle')) {
      throw const CircleException(CircleProblem.noSuchCircle);
    }
    if (text.contains('circle_full')) {
      throw const CircleException(CircleProblem.full);
    }
    if (text.contains('too_many_circles')) {
      throw const CircleException(CircleProblem.tooMany);
    }
    throw const CircleException(CircleProblem.failed);
  }

  Future<T> _call<T>(Future<T> Function(SupabaseClient client) run) async {
    final client = _need();
    try {
      return await run(client);
    } on CircleException {
      rethrow;
    } catch (error) {
      _fail(error);
    }
  }

  @override
  Future<List<Circle>> myCircles() => _call((c) async {
    final rows = await c
        .from('circles')
        .select('id, name, kind, invite_code, owner')
        .order('created_at');
    return [
      for (final r in rows)
        Circle.fromJson(Map<String, dynamic>.from(r), me: me!),
    ];
  });

  @override
  Future<List<CircleMember>> members(String circleId) => _call((c) async {
    final rows = await c
        .from('circle_members')
        .select('user_id, display_name, hidden')
        .eq('circle_id', circleId)
        .order('joined_at');
    return [
      for (final r in rows)
        CircleMember(
          userId: r['user_id'] as String,
          name: r['display_name'] as String,
          hidden: r['hidden'] == true,
          isMe: r['user_id'] == me,
        ),
    ];
  });

  @override
  Future<Circle> create(String name, CircleKind kind, String myName) =>
      _call((c) async {
        final row = await c.rpc(
          'create_circle',
          params: {
            'circle_name': name,
            'circle_kind': kind.name,
            'my_name': myName,
          },
        );
        return Circle.fromJson(Map<String, dynamic>.from(row as Map), me: me!);
      });

  @override
  Future<Circle> join(String code, String myName) => _call((c) async {
    final row = await c.rpc(
      'join_circle',
      params: {'code': code, 'my_name': myName},
    );
    return Circle.fromJson(Map<String, dynamic>.from(row as Map), me: me!);
  });

  @override
  Future<void> leave(String circleId) =>
      _call((c) => c.rpc('leave_circle', params: {'c': circleId}));

  @override
  Future<void> remove(String circleId, String userId) => _call(
    (c) => c.rpc(
      'remove_circle_member',
      params: {'c': circleId, 'member': userId},
    ),
  );

  @override
  Future<void> setHidden(bool hidden) =>
      _call((c) => c.rpc('set_circles_hidden', params: {'hide': hidden}));

  @override
  Future<List<DayRow>> dayBoard(String circleId, DateTime day) =>
      _call((c) async {
        final rows = await c.rpc(
          'circle_day_board',
          params: {'c': circleId, 'on_day': sqlDate(day)},
        );
        return [
          for (final r in rows as List)
            DayRow.fromJson(Map<String, dynamic>.from(r as Map)),
        ];
      });

  @override
  Future<List<WeekRow>> weekBoard(String circleId, DateTime weekStart) =>
      _call((c) async {
        final rows = await c.rpc(
          'circle_week_board',
          params: {'c': circleId, 'week_start': sqlDate(weekStart)},
        );
        return [
          for (final r in rows as List)
            WeekRow.fromJson(Map<String, dynamic>.from(r as Map)),
        ];
      });

  @override
  Future<Map<String, dynamic>?> friendAngan(String userId) =>
      _call((c) async {
        final state = await c.rpc(
          'friend_angan',
          params: {'friend': userId},
        );
        return state == null ? null : Map<String, dynamic>.from(state as Map);
      });

  @override
  Future<bool> bless(String userId, DateTime day) => _call(
    (c) async =>
        await c.rpc(
          'bless_friend',
          params: {'friend': userId, 'on_day': sqlDate(day)},
        ) ==
        true,
  );

  @override
  Future<bool> nudge(String userId, DateTime day) => _call(
    (c) async =>
        await c.rpc(
          'nudge_friend',
          params: {'friend': userId, 'on_day': sqlDate(day)},
        ) ==
        true,
  );

  @override
  Future<List<CircleNote>> notesFor(DateTime day) => _call((c) async {
    final d = sqlDate(day);
    final blessings = await c
        .from('circle_blessings')
        .select('from_user, from_name')
        .eq('to_user', me!)
        .eq('day', d);
    final nudges = await c
        .from('circle_nudges')
        .select('from_user, from_name')
        .eq('to_user', me!)
        .eq('day', d);
    return [
      for (final r in blessings)
        CircleNote(
          fromUser: r['from_user'] as String,
          fromName: r['from_name'] as String,
          blessing: true,
        ),
      for (final r in nudges)
        CircleNote(
          fromUser: r['from_user'] as String,
          fromName: r['from_name'] as String,
          blessing: false,
        ),
    ];
  });

  @override
  Future<({int total, bool today})> myBlessingsTo(
    String userId,
    DateTime day,
  ) => _call((c) async {
    final rows = await c
        .from('circle_blessings')
        .select('day')
        .eq('from_user', me!)
        .eq('to_user', userId);
    final d = sqlDate(day);
    return (total: rows.length, today: rows.any((r) => r['day'] == d));
  });

  @override
  Future<void> shareChart(String userId, int rashi, int nakshatra) => _call(
    (c) => c.rpc(
      'share_chart',
      params: {'friend': userId, 'rashi': rashi, 'nak': nakshatra},
    ),
  );

  @override
  Future<void> unshareChart(String userId) =>
      _call((c) => c.rpc('unshare_chart', params: {'friend': userId}));

  @override
  Future<List<MoonShare>> chartShares() => _call((c) async {
    final rows = await c
        .from('chart_shares')
        .select('owner, viewer, owner_name, moon_rashi, nakshatra');
    return [
      for (final r in rows) MoonShare.fromJson(Map<String, dynamic>.from(r)),
    ];
  });
}
