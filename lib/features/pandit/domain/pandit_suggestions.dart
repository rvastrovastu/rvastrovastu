/// "For you" on the Pandit tab: poojas suggested by the rest of the app
/// (the chart's doshas, coming festivals, Vastu plans, family milestones).
library;

import '../../birth_profile/data/models/birth_profile_model.dart';
import '../../festivals/domain/entities/calendar_observance.dart';
import 'pandit.dart';

enum SuggestionSource { kundali, calendar, vastu, family }

enum SuggestionReason {
  manglik,
  kaalSarp,
  sadeSati,
  pitra,
  festival,
  purnima,
  vastu,
  namkaran,
  annaprashan,
  mundan,
  upanayana,
}

class PanditSuggestion {
  final SuggestionSource source;
  final SuggestionReason reason;
  final Pooja pooja;

  /// Whose chart or which child, or the Vastu plan's name.
  final String? subject;
  final ObservanceId? observance;
  final DateTime? date;

  const PanditSuggestion({
    required this.source,
    required this.reason,
    required this.pooja,
    this.subject,
    this.observance,
    this.date,
  });
}

/// What the chart shows, for [panditSuggestions].
typedef ChartFlags = ({
  String name,
  bool manglik,
  bool kaalSarp,
  bool sadeSati,
  bool pitra,
});

/// How long after a birth profile is added before "For you" suggests
/// poojas for its doshas. Someone who has just joined shouldn't be met by
/// a dosha and a pandit to book; the Dosha page still shows everything.
const chartSuggestionsAfter = Duration(days: 7);

/// Whether a profile added at [profileCreatedAt] is past that first week.
bool chartSuggestionsReady(DateTime profileCreatedAt, DateTime now) =>
    now.difference(profileCreatedAt) >= chartSuggestionsAfter;

/// A saved Vastu plan and how many major issues it has.
typedef PlanIssues = ({String name, int majorIssues});

/// The pooja usually done for an observance, or null.
Pooja? poojaForObservance(ObservanceId id) => switch (id) {
  ObservanceId.purnima ||
  ObservanceId.guruPurnima ||
  ObservanceId.buddhaPurnima => Pooja.satyanarayan,
  ObservanceId.ganeshChaturthi || ObservanceId.sankashti => Pooja.ganesh,
  ObservanceId.diwali ||
  ObservanceId.dhanteras ||
  ObservanceId.kojagariLakshmiPuja => Pooja.lakshmi,
  ObservanceId.mahaShivaratri ||
  ObservanceId.masikShivaratri ||
  ObservanceId.pradosh => Pooja.rudrabhishek,
  ObservanceId.navratri || ObservanceId.durgaPuja => Pooja.havan,
  ObservanceId.hanumanJayanti => Pooja.sundarkand,
  ObservanceId.mahalaya || ObservanceId.amavasya => Pooja.shraddh,
  _ => null,
};

/// Up to six suggestions, most useful first: the chart, the next festival
/// and Purnima within six weeks, Vastu plans with major issues, and
/// children's samskaras by age.
List<PanditSuggestion> panditSuggestions({
  required DateTime today,
  ChartFlags? chart,
  List<CalendarObservance> upcoming = const [],
  List<PlanIssues> plans = const [],
  List<BirthProfileModel> family = const [],
}) {
  final day = DateTime(today.year, today.month, today.day);
  final out = <PanditSuggestion>[];

  if (chart != null) {
    PanditSuggestion fromChart(SuggestionReason r, Pooja p) => PanditSuggestion(
      source: SuggestionSource.kundali,
      reason: r,
      pooja: p,
      subject: chart.name,
    );
    if (chart.manglik) {
      out.add(fromChart(SuggestionReason.manglik, Pooja.navgraha));
    }
    if (chart.kaalSarp) {
      out.add(fromChart(SuggestionReason.kaalSarp, Pooja.kaalSarp));
    }
    if (chart.sadeSati) {
      out.add(fromChart(SuggestionReason.sadeSati, Pooja.navgraha));
    }
    if (chart.pitra) {
      out.add(fromChart(SuggestionReason.pitra, Pooja.shraddh));
    }
  }

  // The next festival with a pooja, and the next Purnima, within 6 weeks.
  final soon = [
    for (final o in upcoming)
      if (!o.date.isBefore(day) &&
          o.date.difference(day).inDays <= 42 &&
          poojaForObservance(o.id) != null)
        o,
  ]..sort((a, b) => a.date.compareTo(b.date));
  final festival = soon
      .where(
        (o) => !const {
          ObservanceId.purnima,
          ObservanceId.amavasya,
          ObservanceId.pradosh,
          ObservanceId.sankashti,
          ObservanceId.masikShivaratri,
        }.contains(o.id),
      )
      .firstOrNull;
  final purnima = soon.where((o) => o.id == ObservanceId.purnima).firstOrNull;
  for (final (o, reason) in [
    (festival, SuggestionReason.festival),
    (purnima, SuggestionReason.purnima),
  ]) {
    if (o == null) continue;
    out.add(
      PanditSuggestion(
        source: SuggestionSource.calendar,
        reason: reason,
        pooja: poojaForObservance(o.id)!,
        observance: o.id,
        date: o.date,
      ),
    );
  }

  for (final plan in plans.where((p) => p.majorIssues > 0).take(1)) {
    out.add(
      PanditSuggestion(
        source: SuggestionSource.vastu,
        reason: SuggestionReason.vastu,
        pooja: Pooja.vastuShanti,
        subject: plan.name,
      ),
    );
  }

  for (final p in family) {
    final days = day.difference(p.dateOfBirth).inDays;
    if (days < 0) continue;
    final months = days / 30.44;
    final (reason, pooja) = switch (months) {
      < 1 => (SuggestionReason.namkaran, Pooja.namkaran),
      >= 4 && < 9 => (SuggestionReason.annaprashan, Pooja.annaprashan),
      >= 11 && < 37 => (SuggestionReason.mundan, Pooja.mundan),
      >= 84 && < 192 when p.gender == 'Male' => (
        SuggestionReason.upanayana,
        Pooja.upanayana,
      ),
      _ => (null, null),
    };
    if (reason == null || pooja == null) continue;
    out.add(
      PanditSuggestion(
        source: SuggestionSource.family,
        reason: reason,
        pooja: pooja,
        subject: p.name,
      ),
    );
  }

  return out.take(6).toList();
}
