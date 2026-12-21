// Tulsi Angan: a plant that grows with the user's daily practice.
//
// Each day has three small acts: read the morning line (waters the plant),
// light the diya, and solve Tara Path. Any act makes it a day of sadhana
// (the plant grows); all three make it a Purna day (a blossom and a prasad
// box). The plant never dies: after time away it rests, and the next visit
// brings a welcome-back gift. Milestones follow tradition: 7, 21, 40 and
// 108 days.

import 'dart:math' as math;

const anganPlants = ['tulsi', 'bilva', 'shami', 'peepal', 'lotus'];
const anganHomes = ['house', 'balcony', 'village', 'porch'];
const anganFocuses = [
  'family',
  'career',
  'love',
  'studies',
  'devotion',
  'health',
];
const anganDecor = [
  'toran',
  'bell',
  'kalash',
  'mango',
  'lotusRangoli',
  'diyas',
];
const anganVisitors = [
  'peacock',
  'parrot',
  'cow',
  'butterfly',
  'squirrel',
  'koel',
];

/// Days of sadhana that unlock something: first leaves, a brass kot (21,
/// a full sadhana), flowers (a 40-day mandala), a golden angan (108, a mala).
const anganMilestones = [7, 21, 40, 108];

/// Blessing lines in the prasad box; the text lives in the translations.
const anganBlessingCount = 5;

/// Morning lines per focus area; the text lives in the translations.
const anganLinesPerFocus = 3;

/// Older days are dropped; nothing looks back further.
const anganKeepDays = 400;

int milestoneLevel(int days) => anganMilestones.where((m) => days >= m).length;

int? nextMilestone(int days) {
  for (final m in anganMilestones) {
    if (days < m) return m;
  }
  return null;
}

String anganDayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? parseAnganDay(String key) {
  final parts = key.split('-').map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return null;
  return DateTime(parts[0]!, parts[1]!, parts[2]!);
}

/// Whole calendar days from [a] to [b], ignoring clock changes.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

abstract final class AnganAct {
  static const read = 1;
  static const diya = 2;
  static const puzzle = 4;
  static const prasad = 8;
  static const allThree = read | diya | puzzle;
}

enum AnganFestival { ekadashi, purnima, amavasya, sankashti, vinayaka, pradosh }

/// The observance on a tithi (0 = Shukla Pratipada … 14 Purnima,
/// 29 Amavasya), if the angan marks it.
AnganFestival? festivalOf(int tithiIndex) => switch (tithiIndex) {
  10 || 25 => AnganFestival.ekadashi,
  14 => AnganFestival.purnima,
  29 => AnganFestival.amavasya,
  18 => AnganFestival.sankashti,
  3 => AnganFestival.vinayaka,
  12 || 27 => AnganFestival.pradosh,
  _ => null,
};

enum LuckyColour {
  orange('#f08a2b'),
  white('#f4f1e8'),
  red('#d9443a'),
  green('#3fae5a'),
  yellow('#f2c230'),
  pink('#ec7fb0'),
  blue('#4a6fe0');

  final String hex;
  const LuckyColour(this.hex);
}

/// The weekday's colour, as in the traditional planetary days.
LuckyColour luckyColourOf(DateTime day) => switch (day.weekday) {
  DateTime.sunday => LuckyColour.orange,
  DateTime.monday => LuckyColour.white,
  DateTime.tuesday => LuckyColour.red,
  DateTime.wednesday => LuckyColour.green,
  DateTime.thursday => LuckyColour.yellow,
  DateTime.friday => LuckyColour.pink,
  _ => LuckyColour.blue,
};

/// Tithi and nakshatra for a day.
class AnganSky {
  /// 0 = Shukla Pratipada … 14 Purnima … 29 Amavasya.
  final int tithiIndex;

  /// 0 = Ashwini … 26 Revati.
  final int nakshatra;

  const AnganSky(this.tithiIndex, this.nakshatra);

  int get tithi => tithiIndex + 1;
  double get phase => (tithiIndex + .5) / 30;
  AnganFestival? get festival => festivalOf(tithiIndex);

  @override
  bool operator ==(Object other) =>
      other is AnganSky &&
      other.tithiIndex == tithiIndex &&
      other.nakshatra == nakshatra;

  @override
  int get hashCode => Object.hash(tithiIndex, nakshatra);
}

/// A quick estimate of the sky at local noon, for when there is no place
/// to calculate the Panchang for. Good to about a tithi.
AnganSky approximateSky(DateTime day) {
  final t = DateTime.utc(day.year, day.month, day.day, 12).millisecondsSinceEpoch;
  const synodic = 29.530588853;
  final ref = DateTime.utc(2000, 1, 6, 18, 14).millisecondsSinceEpoch;
  var phase = ((t - ref) / 864e5 / synodic) % 1;
  if (phase < 0) phase += 1;
  final tithiIndex = (phase * 30).floor().clamp(0, 29);
  final d = (t - 946728000000) / 864e5;
  final l = 218.316 + 13.176396 * d;
  final m = (134.963 + 13.064993 * d) * math.pi / 180;
  var lon = (l + 6.289 * math.sin(m) - 24.2) % 360;
  if (lon < 0) lon += 360;
  return AnganSky(tithiIndex, (lon / (360 / 27)).floor().clamp(0, 26));
}

class AnganState {
  final bool setup;
  final String plant;
  final String home;
  final String name;
  final List<String> focus;

  /// Acts done, by day ('yyyy-mm-dd'): [AnganAct] flags.
  final Map<String, int> days;

  /// Nakshatra cards: index → how many times found.
  final Map<int, int> cards;
  final Set<int> gold;
  final List<String> decor;
  final List<String> visitors;

  /// Today's visitor, if any, and the day it came.
  final String? visitorDay;
  final String? visitor;

  /// The day the welcome-back gift was opened.
  final String? welcomeDay;

  /// When this was last changed (ms since epoch), for merging phones.
  final int updatedAt;

  /// Days of sadhana and Purna days older than the kept [days], so the
  /// counts keep adding up however long the plant has been grown.
  final int pastSadhana;
  final int pastPurna;

  /// The first kept day ('yyyy-mm-dd') once older days were dropped: days
  /// before it are already in the past counts.
  final String? since;

  const AnganState({
    this.setup = false,
    this.plant = 'tulsi',
    this.home = 'house',
    this.name = '',
    this.focus = const [],
    this.days = const {},
    this.cards = const {},
    this.gold = const {},
    this.decor = const [],
    this.visitors = const [],
    this.visitorDay,
    this.visitor,
    this.welcomeDay,
    this.updatedAt = 0,
    this.pastSadhana = 0,
    this.pastPurna = 0,
    this.since,
  });

  int flagsOn(DateTime day) => days[anganDayKey(day)] ?? 0;

  bool did(DateTime day, int act) => flagsOn(day) & act != 0;

  bool anyActOn(DateTime day) => flagsOn(day) & AnganAct.allThree != 0;

  bool purnaOn(DateTime day) =>
      flagsOn(day) & AnganAct.allThree == AnganAct.allThree;

  int actsDoneOn(DateTime day) {
    final f = flagsOn(day);
    return (f & AnganAct.read != 0 ? 1 : 0) +
        (f & AnganAct.diya != 0 ? 1 : 0) +
        (f & AnganAct.puzzle != 0 ? 1 : 0);
  }

  /// Days with at least one act: how much the plant has grown.
  int get sadhana =>
      pastSadhana + days.values.where((f) => f & AnganAct.allThree != 0).length;

  /// Days with all three acts.
  int get purna =>
      pastPurna +
      days.values
          .where((f) => f & AnganAct.allThree == AnganAct.allThree)
          .length;

  /// Days in a row up to today (or yesterday, while today is still open).
  int run(DateTime today) {
    var day = anyActOn(today)
        ? today
        : DateTime(today.year, today.month, today.day - 1);
    var count = 0;
    while (anyActOn(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
      if (count > anganKeepDays) break;
    }
    return count;
  }

  DateTime? lastActiveBefore(DateTime today) {
    final key = anganDayKey(today);
    String? best;
    for (final e in days.entries) {
      if (e.value & AnganAct.allThree == 0) continue;
      if (e.key.compareTo(key) >= 0) continue;
      if (best == null || e.key.compareTo(best) > 0) best = e.key;
    }
    return best == null ? null : parseAnganDay(best);
  }

  /// Back after a day or more away, nothing done yet today, gift unopened.
  bool awayOn(DateTime today) {
    if (anyActOn(today) || welcomeDay == anganDayKey(today)) return false;
    final last = lastActiveBefore(today);
    return last != null && daysBetween(last, today) >= 2;
  }

  String? visitorOn(DateTime today) =>
      visitorDay == anganDayKey(today) ? visitor : null;

  String displayName(String fallback) =>
      name.trim().isEmpty ? fallback : name.trim();

  AnganState copyWith({
    bool? setup,
    String? plant,
    String? home,
    String? name,
    List<String>? focus,
    Map<String, int>? days,
    Map<int, int>? cards,
    Set<int>? gold,
    List<String>? decor,
    List<String>? visitors,
    String? visitorDay,
    String? visitor,
    String? welcomeDay,
    int? updatedAt,
    int? pastSadhana,
    int? pastPurna,
    String? since,
  }) {
    return AnganState(
      setup: setup ?? this.setup,
      plant: plant ?? this.plant,
      home: home ?? this.home,
      name: name ?? this.name,
      focus: focus ?? this.focus,
      days: days ?? this.days,
      cards: cards ?? this.cards,
      gold: gold ?? this.gold,
      decor: decor ?? this.decor,
      visitors: visitors ?? this.visitors,
      visitorDay: visitorDay ?? this.visitorDay,
      visitor: visitor ?? this.visitor,
      welcomeDay: welcomeDay ?? this.welcomeDay,
      updatedAt: updatedAt ?? this.updatedAt,
      pastSadhana: pastSadhana ?? this.pastSadhana,
      pastPurna: pastPurna ?? this.pastPurna,
      since: since ?? this.since,
    );
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'setup': setup,
    'plant': plant,
    'home': home,
    'name': name,
    'focus': focus,
    'days': days,
    'cards': {for (final e in cards.entries) '${e.key}': e.value},
    'gold': gold.toList()..sort(),
    'decor': decor,
    'visitors': visitors,
    'vd': visitorDay,
    'vi': visitor,
    'wd': welcomeDay,
    'u': updatedAt,
    if (pastSadhana > 0) 'ps': pastSadhana,
    if (pastPurna > 0) 'pp': pastPurna,
    if (since != null) 'sn': since,
  };

  static AnganState fromJson(Map<String, dynamic> j) {
    List<String> strings(Object? v, List<String> allowed) => [
      if (v is List)
        for (final e in v)
          if (e is String && allowed.contains(e)) e,
    ];
    final plant = j['plant'];
    final home = j['home'];
    final days = <String, int>{};
    final rawDays = j['days'];
    if (rawDays is Map) {
      for (final e in rawDays.entries) {
        final k = e.key, v = e.value;
        if (k is String && parseAnganDay(k) != null && v is num) {
          days[k] = v.toInt() & 15;
        }
      }
    }
    final cards = <int, int>{};
    final rawCards = j['cards'];
    if (rawCards is Map) {
      for (final e in rawCards.entries) {
        final k = int.tryParse('${e.key}'), v = e.value;
        if (k != null && k >= 0 && k < 27 && v is num && v > 0) {
          cards[k] = v.toInt();
        }
      }
    }
    final gold = <int>{
      if (j['gold'] is List)
        for (final g in j['gold'] as List)
          if (g is num && g >= 0 && g < 27) g.toInt(),
    };
    final visitor = j['vi'];
    final name = j['name'];
    return AnganState(
      setup: j['setup'] == true,
      plant: anganPlants.contains(plant) ? plant as String : 'tulsi',
      home: anganHomes.contains(home) ? home as String : 'house',
      name: name is String
          ? name.substring(0, math.min(name.length, 24))
          : '',
      focus: strings(j['focus'], anganFocuses).take(3).toList(),
      days: days,
      cards: cards,
      gold: gold,
      decor: strings(j['decor'], anganDecor).toSet().toList(),
      visitors: strings(j['visitors'], anganVisitors).toSet().toList(),
      visitorDay: j['vd'] is String ? j['vd'] as String : null,
      visitor: anganVisitors.contains(visitor) ? visitor as String : null,
      welcomeDay: j['wd'] is String ? j['wd'] as String : null,
      updatedAt: j['u'] is num ? (j['u'] as num).toInt() : 0,
      pastSadhana: j['ps'] is num ? math.max(0, (j['ps'] as num).toInt()) : 0,
      pastPurna: j['pp'] is num ? math.max(0, (j['pp'] as num).toInt()) : 0,
      since: j['sn'] is String && parseAnganDay(j['sn'] as String) != null
          ? j['sn'] as String
          : null,
    );
  }
}

/// [s] with [days], keeping the latest [anganKeepDays]; the days dropped
/// are added to the past counts, so growth never goes backwards. Days
/// before [AnganState.since] are already counted and never added again.
AnganState _withDays(AnganState s, Map<String, int> days) {
  final since = s.since;
  final fresh = since == null
      ? days
      : {
          for (final e in days.entries)
            if (e.key.compareTo(since) >= 0) e.key: e.value,
        };
  if (fresh.length <= anganKeepDays) return s.copyWith(days: fresh);
  final keys = fresh.keys.toList()..sort();
  final cut = keys.length - anganKeepDays;
  var sadhana = 0, purna = 0;
  for (final k in keys.take(cut)) {
    final f = fresh[k]! & AnganAct.allThree;
    if (f != 0) sadhana++;
    if (f == AnganAct.allThree) purna++;
  }
  return s.copyWith(
    days: {for (final k in keys.skip(cut)) k: fresh[k]!},
    pastSadhana: s.pastSadhana + sadhana,
    pastPurna: s.pastPurna + purna,
    since: keys[cut],
  );
}

class AnganActResult {
  final AnganState state;

  /// The milestone reached by this act, if any.
  final int? milestone;

  /// True when this act completed today's three.
  final bool purnaNow;

  const AnganActResult(this.state, {this.milestone, this.purnaNow = false});
}

/// Records [act] for [today]. Doing it again changes nothing.
AnganActResult applyAct(
  AnganState s,
  DateTime today,
  int act, {
  required int nowMs,
}) {
  final key = anganDayKey(today);
  final before = s.days[key] ?? 0;
  if (before & act != 0) return AnganActResult(s);
  final after = before | act;
  final next = _withDays(s.copyWith(updatedAt: nowMs), {...s.days, key: after});
  final firstToday =
      before & AnganAct.allThree == 0 && after & AnganAct.allThree != 0;
  final milestone = firstToday && anganMilestones.contains(next.sadhana)
      ? next.sadhana
      : null;
  final purnaNow =
      before & AnganAct.allThree != AnganAct.allThree &&
      after & AnganAct.allThree == AnganAct.allThree;
  return AnganActResult(next, milestone: milestone, purnaNow: purnaNow);
}

enum PrasadKind { purna, welcome }

sealed class AnganReward {
  const AnganReward();
}

class CardReward extends AnganReward {
  final int nakshatra;
  final bool gold;
  const CardReward(this.nakshatra, {this.gold = false});
}

class DecorReward extends AnganReward {
  final String id;
  const DecorReward(this.id);
}

class VisitorReward extends AnganReward {
  final String id;
  const VisitorReward(this.id);
}

class BlessingReward extends AnganReward {
  final int index;
  const BlessingReward(this.index);
}

int _fnv(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// What today's box holds. Fixed for the day, so reopening the screen
/// doesn't change it.
AnganReward rollReward(
  AnganState s,
  DateTime today,
  int nakshatra,
  PrasadKind kind,
) {
  final rnd = math.Random(_fnv('${anganDayKey(today)}|${kind.name}|${s.plant}'));
  final missingDecor = [
    for (final d in anganDecor)
      if (!s.decor.contains(d)) d,
  ];
  if (kind == PrasadKind.welcome) {
    if (missingDecor.isNotEmpty && rnd.nextDouble() < .5) {
      return DecorReward(missingDecor[rnd.nextInt(missingDecor.length)]);
    }
    return VisitorReward(anganVisitors[rnd.nextInt(anganVisitors.length)]);
  }
  final r = rnd.nextDouble();
  if (r < .14) {
    return VisitorReward(anganVisitors[rnd.nextInt(anganVisitors.length)]);
  }
  if (r < .38 && missingDecor.isNotEmpty) {
    return DecorReward(missingDecor[rnd.nextInt(missingDecor.length)]);
  }
  if (r < .52) return BlessingReward(rnd.nextInt(anganBlessingCount));
  return CardReward(nakshatra.clamp(0, 26), gold: rnd.nextDouble() < .12);
}

/// Whether today's box (of [kind]) can still be opened.
bool prasadReady(AnganState s, DateTime today, PrasadKind kind) =>
    kind == PrasadKind.purna
    ? s.purnaOn(today) && !s.did(today, AnganAct.prasad)
    : s.awayOn(today);

AnganState applyReward(
  AnganState s,
  DateTime today,
  AnganReward reward,
  PrasadKind kind, {
  required int nowMs,
}) {
  final key = anganDayKey(today);
  var next = kind == PrasadKind.purna
      ? s.copyWith(
          days: {...s.days, key: (s.days[key] ?? 0) | AnganAct.prasad},
        )
      : s.copyWith(welcomeDay: key);
  switch (reward) {
    case CardReward(:final nakshatra, :final gold):
      next = next.copyWith(
        cards: {...next.cards, nakshatra: (next.cards[nakshatra] ?? 0) + 1},
        gold: gold ? {...next.gold, nakshatra} : next.gold,
      );
    case DecorReward(:final id):
      if (!next.decor.contains(id)) {
        next = next.copyWith(decor: [...next.decor, id]);
      }
    case VisitorReward(:final id):
      next = next.copyWith(
        visitorDay: key,
        visitor: id,
        visitors: next.visitors.contains(id)
            ? next.visitors
            : [...next.visitors, id],
      );
    case BlessingReward():
      break;
  }
  return next.copyWith(updatedAt: nowMs);
}

enum AnganSignKind { milestone, ekadashi, purnima, amavasya, chaturthi, weekday, moon }

/// A reason to come back tomorrow.
class AnganSign {
  final AnganSignKind kind;
  final int daysLeft;
  final int milestone;

  /// DateTime.weekday of tomorrow.
  final int weekday;
  final int nakshatra;

  const AnganSign(
    this.kind, {
    this.daysLeft = 0,
    this.milestone = 0,
    this.weekday = 1,
    this.nakshatra = 0,
  });
}

AnganSign tomorrowSign({
  required int sadhana,
  required DateTime tomorrow,
  required AnganSky sky,
}) {
  final next = nextMilestone(sadhana);
  if (next != null) {
    final left = next - sadhana;
    if (left >= 1 && left <= 2) {
      return AnganSign(
        AnganSignKind.milestone,
        daysLeft: left,
        milestone: next,
        nakshatra: sky.nakshatra,
      );
    }
  }
  final kind = switch (sky.festival) {
    AnganFestival.ekadashi => AnganSignKind.ekadashi,
    AnganFestival.purnima => AnganSignKind.purnima,
    AnganFestival.amavasya => AnganSignKind.amavasya,
    AnganFestival.sankashti ||
    AnganFestival.vinayaka => AnganSignKind.chaturthi,
    _ => null,
  };
  if (kind != null) {
    return AnganSign(kind, weekday: tomorrow.weekday, nakshatra: sky.nakshatra);
  }
  const special = {
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.thursday,
    DateTime.saturday,
  };
  return AnganSign(
    special.contains(tomorrow.weekday)
        ? AnganSignKind.weekday
        : AnganSignKind.moon,
    weekday: tomorrow.weekday,
    nakshatra: sky.nakshatra,
  );
}

/// Today's morning line: which focus area and which of its lines.
({String focus, int index}) pickLine(
  List<String> focus,
  DateTime day,
  int nakshatra,
) {
  final n = daysBetween(DateTime(2020), day);
  final areas = focus.isEmpty ? const ['family'] : focus;
  final f = areas[n % areas.length];
  return (focus: f, index: (n * 7 + nakshatra) % anganLinesPerFocus);
}

/// Combines the phone's and the account's copies: every act and find is
/// kept; the newer copy decides the plant, home, name and focus.
AnganState mergeAngan(AnganState a, AnganState b) {
  final newer = a.updatedAt >= b.updatedAt ? a : b;
  final older = identical(newer, a) ? b : a;
  final profile = newer.setup || !older.setup ? newer : older;
  final days = <String, int>{...older.days};
  for (final e in newer.days.entries) {
    days[e.key] = (days[e.key] ?? 0) | e.value;
  }
  final cards = <int, int>{...older.cards};
  for (final e in newer.cards.entries) {
    cards[e.key] = math.max(cards[e.key] ?? 0, e.value);
  }
  String? later(String? x, String? y) {
    if (x == null) return y;
    if (y == null) return x;
    return x.compareTo(y) >= 0 ? x : y;
  }

  final past = (a.since ?? '').compareTo(b.since ?? '') > 0
      ? a
      : (b.since ?? '').compareTo(a.since ?? '') > 0
      ? b
      : (a.pastSadhana >= b.pastSadhana ? a : b);
  final visitorFrom =
      later(newer.visitorDay, older.visitorDay) == newer.visitorDay
      ? newer
      : older;
  return _withDays(AnganState(
    setup: a.setup || b.setup,
    plant: profile.plant,
    home: profile.home,
    name: profile.name,
    focus: profile.focus,
    cards: cards,
    gold: {...older.gold, ...newer.gold},
    decor: {...older.decor, ...newer.decor}.toList(),
    visitors: {...older.visitors, ...newer.visitors}.toList(),
    visitorDay: visitorFrom.visitorDay,
    visitor: visitorFrom.visitor,
    welcomeDay: later(newer.welcomeDay, older.welcomeDay),
    updatedAt: math.max(a.updatedAt, b.updatedAt),
    // The copy that dropped the most days holds the fullest past counts.
    pastSadhana: past.pastSadhana,
    pastPurna: past.pastPurna,
    since: past.since,
  ), days);
}

/// What to show once signed in to account [uid], from this phone's copy
/// ([local], last saved for [localOwner]; null for a guest) and the
/// account's copy ([cloud]; null if it has none).
///
/// - The phone's copy is someone else's: keep it out of this account.
/// - A guest's progress joins the account, but a plant the account
///   already has keeps its kind, home and name.
/// - The same account: both copies merge, day by day, nothing lost.
AnganState anganOnSignIn({
  required String uid,
  required AnganState local,
  required String? localOwner,
  required AnganState? cloud,
}) {
  if (localOwner != null && localOwner != uid) {
    return cloud ?? const AnganState();
  }
  if (cloud == null) return local;
  final merged = mergeAngan(local, cloud);
  if (localOwner == null && cloud.setup) {
    return merged.copyWith(
      plant: cloud.plant,
      home: cloud.home,
      name: cloud.name,
      focus: cloud.focus,
    );
  }
  return merged;
}
