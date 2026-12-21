import 'package:flutter/material.dart';

/// What a group calls itself; its maker picks one.
enum CircleKind {
  /// Family.
  parivaar,

  /// Friends, a satsang or a community.
  mandali,

  /// Office or anything else.
  circle;

  static CircleKind fromId(String? id) =>
      CircleKind.values.firstWhere((k) => k.name == id, orElse: () => circle);

  IconData get icon => switch (this) {
    parivaar => Icons.family_restroom_rounded,
    mandali => Icons.diversity_3_rounded,
    circle => Icons.groups_rounded,
  };

  Color get color => switch (this) {
    parivaar => const Color(0xFF6FC79A),
    mandali => const Color(0xFFE08AA6),
    circle => const Color(0xFF7FB0E8),
  };
}

class Circle {
  final String id;
  final String name;
  final CircleKind kind;
  final String inviteCode;
  final bool isOwner;

  const Circle({
    required this.id,
    required this.name,
    required this.kind,
    required this.inviteCode,
    required this.isOwner,
  });

  factory Circle.fromJson(Map<String, dynamic> json, {required String me}) =>
      Circle(
        id: json['id'] as String,
        name: json['name'] as String,
        kind: CircleKind.fromId(json['kind'] as String?),
        inviteCode: json['invite_code'] as String,
        isOwner: json['owner'] == me,
      );
}

class CircleMember {
  final String userId;
  final String name;
  final bool hidden;
  final bool isMe;

  const CircleMember({
    required this.userId,
    required this.name,
    required this.hidden,
    required this.isMe,
  });
}

/// One row of a day's Tara Path board.
class DayRow {
  final String userId;
  final String name;
  final int seconds;
  final int hints;

  /// Seconds plus 10 for each hint: what the board is ordered by.
  final int score;
  final bool isMe;

  const DayRow({
    required this.userId,
    required this.name,
    required this.seconds,
    required this.hints,
    required this.score,
    required this.isMe,
  });

  factory DayRow.fromJson(Map<String, dynamic> json) => DayRow(
    userId: json['user_id'] as String,
    name: json['display_name'] as String,
    seconds: (json['seconds'] as num).toInt(),
    hints: (json['hints'] as num).toInt(),
    score: (json['score'] as num).toInt(),
    isMe: json['is_me'] == true,
  );
}

/// One row of a week's board.
class WeekRow {
  final String userId;
  final String name;
  final int playedDays;
  final int purnaDays;
  final int podiumPoints;
  final int points;
  final bool isMe;

  const WeekRow({
    required this.userId,
    required this.name,
    required this.playedDays,
    required this.purnaDays,
    required this.podiumPoints,
    required this.points,
    required this.isMe,
  });

  factory WeekRow.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return WeekRow(
      userId: json['user_id'] as String,
      name: json['display_name'] as String,
      playedDays: read('played_days'),
      purnaDays: read('purna_days'),
      podiumPoints: read('podium_points'),
      points: read('points'),
      isMe: json['is_me'] == true,
    );
  }
}

/// A blessing or a nudge someone sent me today.
class CircleNote {
  final String fromUser;
  final String fromName;
  final bool blessing;

  const CircleNote({
    required this.fromUser,
    required this.fromName,
    required this.blessing,
  });
}

/// Someone's Moon sign (0 Aries … 11 Pisces) and nakshatra (0 Ashwini …
/// 26 Revati), shared for a chart comparison.
class MoonShare {
  final String owner;
  final String viewer;
  final String ownerName;
  final int rashi;
  final int nakshatra;

  const MoonShare({
    required this.owner,
    required this.viewer,
    required this.ownerName,
    required this.rashi,
    required this.nakshatra,
  });

  factory MoonShare.fromJson(Map<String, dynamic> json) => MoonShare(
    owner: json['owner'] as String,
    viewer: json['viewer'] as String,
    ownerName: json['owner_name'] as String,
    rashi: (json['moon_rashi'] as num).toInt(),
    nakshatra: (json['nakshatra'] as num).toInt(),
  );
}

/// The Monday that starts [day]'s week.
DateTime weekStartOf(DateTime day) {
  final d = DateTime(day.year, day.month, day.day);
  return d.subtract(Duration(days: d.weekday - DateTime.monday));
}

/// yyyy-MM-dd, as the database's date columns take it.
String sqlDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The web link that opens the join screen for [code].
String circleInviteLink(String code) =>
    'https://www.rvastrovastu.com/app/#/join/$code';

/// Moon sign and nakshatra from the Moon's sidereal longitude.
({int rashi, int nakshatra}) moonPlace(double moonLongitude) {
  final lon = moonLongitude % 360;
  return (
    rashi: (lon / 30).floor().clamp(0, 11),
    nakshatra: (lon / (360 / 27)).floor().clamp(0, 26),
  );
}

/// How a friendship looks from two Moon signs and nakshatras.
class FriendshipMatch {
  /// 1 to 10.
  final int score;

  /// Signs apart, counted from the first to the second: 1 (same) to 7
  /// (opposite), the smaller way round.
  final int signsApart;

  /// Tara Bala both ways: 1 good both ways, 0 mixed, -1 testing.
  final int tara;

  const FriendshipMatch(this.score, this.signsApart, this.tara);
}

/// Moon signs carry most of it: 5th/9th apart is the warmest, 3rd/11th
/// supportive, 6th/8th the hardest. Tara Bala (counting nakshatras in
/// nines) adds or takes a little.
FriendshipMatch friendshipMatch(
  ({int rashi, int nakshatra}) a,
  ({int rashi, int nakshatra}) b,
) {
  final forward = (b.rashi - a.rashi) % 12 + 1; // 1..12
  final apart = forward <= 7 ? forward : 14 - forward; // 1..7
  const signScore = {1: 7, 2: 5, 3: 8, 4: 7, 5: 9, 6: 4, 7: 7};

  int taraOf(int from, int to) {
    final count = (to - from) % 27 + 1; // 1..27
    final tara = (count - 1) % 9 + 1; // 1..9
    if (const {2, 4, 6, 8, 9}.contains(tara)) return 1;
    if (const {3, 5, 7}.contains(tara)) return -1;
    return 0; // Janma: neutral
  }

  final t1 = taraOf(a.nakshatra, b.nakshatra);
  final t2 = taraOf(b.nakshatra, a.nakshatra);
  final taraSum = t1 + t2; // -2..2
  final tara = taraSum > 0
      ? 1
      : taraSum < 0
      ? -1
      : 0;
  final score = (signScore[apart]! + taraSum).clamp(1, 10);
  return FriendshipMatch(score, apart, tara);
}
