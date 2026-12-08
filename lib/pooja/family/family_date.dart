import '../../features/festivals/domain/usecases/build_festival_calendar.dart'
    show LunarMonth;
import '../../features/festivals/month/hindu_month.dart';

/// What a family date is for.
enum FamilyDateKind { shraddh, birthday, anniversary, samskara, other }

/// A date the family keeps every year: by the Hindu calendar (a tithi in a
/// lunar month) or by an ordinary date. A samskara with a date happens once.
class FamilyDate {
  final String id;

  /// Who it is for, as the family calls them ("Dadaji", "Aarav").
  final String person;
  final FamilyDateKind kind;

  /// Amanta lunar month, when kept by the Hindu calendar.
  final LunarMonth? month;

  /// 0–29: Shukla Pratipada (0) … Purnima (14), Krishna Pratipada (15) …
  /// Amavasya (29). Set together with [month].
  final int? tithi;

  /// An ordinary date, when not kept by tithi.
  final DateTime? date;
  final String? note;
  final DateTime updatedAt;

  /// Removed on one phone; kept as a marker so other phones drop it too.
  final bool deleted;

  const FamilyDate({
    required this.id,
    required this.person,
    required this.kind,
    this.month,
    this.tithi,
    this.date,
    this.note,
    required this.updatedAt,
    this.deleted = false,
  });

  bool get byTithi => month != null && tithi != null;

  FamilyDate copyWith({bool? deleted, DateTime? updatedAt}) => FamilyDate(
    id: id,
    person: person,
    kind: kind,
    month: month,
    tithi: tithi,
    date: date,
    note: note,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'person': person,
    'kind': kind.name,
    if (month != null) 'month': month!.name,
    if (tithi != null) 'tithi': tithi,
    if (date != null) 'date': _ymd(date!),
    if (note != null && note!.isNotEmpty) 'note': note,
    'updated_at': updatedAt.toUtc().toIso8601String(),
    if (deleted) 'deleted': true,
  };

  static FamilyDate? fromJson(Map<String, dynamic> json) {
    try {
      final month = LunarMonth.values.asNameMap()[json['month']];
      final tithi = (json['tithi'] as num?)?.toInt();
      return FamilyDate(
        id: json['id'] as String,
        person: (json['person'] as String?) ?? '',
        kind:
            FamilyDateKind.values.asNameMap()[json['kind']] ??
            FamilyDateKind.other,
        month: month,
        tithi: tithi != null && tithi >= 0 && tithi < 30 ? tithi : null,
        date: DateTime.tryParse((json['date'] as String?) ?? ''),
        note: json['note'] as String?,
        updatedAt:
            DateTime.tryParse((json['updated_at'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        deleted: json['deleted'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// The next day on or after [today] for [entry]: for a tithi date, the
/// first day in [days] whose sunrise falls in that amanta month (not an
/// adhik month) and that tithi. When the tithi runs between two sunrises
/// (a kshaya tithi) the day it runs in is used. Null if [days] doesn't
/// reach it.
DateTime? nextFamilyDate(
  FamilyDate entry,
  DateTime today,
  List<HinduDay> days,
) {
  final start = DateTime(today.year, today.month, today.day);
  if (!entry.byTithi) {
    final d = entry.date;
    if (d == null) return null;
    if (entry.kind == FamilyDateKind.samskara) {
      final once = DateTime(d.year, d.month, d.day);
      return once.isBefore(start) ? null : once;
    }
    var next = DateTime(start.year, d.month, d.day);
    if (next.isBefore(start)) next = DateTime(start.year + 1, d.month, d.day);
    return next;
  }

  final month = entry.month!;
  final tithi = entry.tithi!;
  for (var i = 0; i < days.length; i++) {
    final day = days[i];
    if (day.date.isBefore(start)) continue;
    if (day.month != month || day.adhik || day.tithi == null) continue;
    if (day.tithi == tithi) return day.date;
    // A kshaya tithi never holds a sunrise: it runs within the day whose
    // sunrise has the tithi before it, and the next sunrise has the one
    // after it.
    if (day.tithi == (tithi + 1) % 30 && i > 0) {
      final before = days[i - 1];
      if (before.tithi == (tithi + 29) % 30 && !before.date.isBefore(start)) {
        return before.date;
      }
    }
  }
  return null;
}
