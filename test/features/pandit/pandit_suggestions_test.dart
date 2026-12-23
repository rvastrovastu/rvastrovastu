import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/domain/entities/birth_location.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/calendar_observance.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit_suggestions.dart';

BirthProfileModel _child(
  String name,
  DateTime born, {
  String gender = 'Male',
}) => BirthProfileModel(
  id: name,
  name: name,
  gender: gender,
  relationship: 'Child',
  dateOfBirth: born,
  birthTime: '06:00',
  location: const BirthLocation(
    city: 'Dallas',
    latitude: 32.77,
    longitude: -96.79,
    timezone: 'America/Chicago',
  ),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  final today = DateTime(2026, 12, 1);

  test('dosha poojas wait until a new profile is a week old', () {
    final added = DateTime(2026, 12, 1, 9);
    expect(chartSuggestionsReady(added, added), isFalse);
    expect(chartSuggestionsReady(added, DateTime(2026, 12, 8, 8)), isFalse);
    expect(chartSuggestionsReady(added, DateTime(2026, 12, 8, 9)), isTrue);
  });

  test('the chart suggests remedy poojas for each dosha present', () {
    final out = panditSuggestions(
      today: today,
      chart: (
        name: 'Ritesh',
        manglik: true,
        kaalSarp: true,
        sadeSati: false,
        pitra: true,
      ),
    );
    expect(
      [for (final s in out) (s.reason, s.pooja)],
      [
        (SuggestionReason.manglik, Pooja.navgraha),
        (SuggestionReason.kaalSarp, Pooja.kaalSarp),
        (SuggestionReason.pitra, Pooja.shraddh),
      ],
    );
    expect(out.every((s) => s.subject == 'Ritesh'), isTrue);
  });

  test('the next festival and Purnima within six weeks, not past or far', () {
    final out = panditSuggestions(
      today: today,
      upcoming: [
        CalendarObservance(
          date: DateTime(2026, 11, 20),
          id: ObservanceId.diwali,
        ),
        CalendarObservance(
          date: DateTime(2026, 12, 3),
          id: ObservanceId.pradosh,
        ),
        CalendarObservance(
          date: DateTime(2026, 12, 23),
          id: ObservanceId.purnima,
        ),
        CalendarObservance(
          date: DateTime(2027, 1, 14),
          id: ObservanceId.makarSankranti,
        ),
        CalendarObservance(
          date: DateTime(2027, 2, 15),
          id: ObservanceId.mahaShivaratri,
        ),
      ],
    );
    // Makar Sankranti has no pooja here; Shivaratri is too far; Pradosh is
    // a monthly vrat, not the "next festival".
    expect(
      [for (final s in out) (s.reason, s.pooja, s.date)],
      [(SuggestionReason.purnima, Pooja.satyanarayan, DateTime(2026, 12, 23))],
    );
  });

  test('a Vastu plan with major issues suggests Vastu Shanti', () {
    final out = panditSuggestions(
      today: today,
      plans: [
        (name: 'Flat', majorIssues: 0),
        (name: 'Oak Lawn home', majorIssues: 2),
      ],
    );
    expect(out.single.pooja, Pooja.vastuShanti);
    expect(out.single.subject, 'Oak Lawn home');
  });

  test('children get the samskara for their age', () {
    final out = panditSuggestions(
      today: today,
      family: [
        _child('Newborn', DateTime(2026, 11, 20)),
        _child('Aarav', DateTime(2026, 6, 1)),
        _child('Meera', DateTime(2025, 6, 1), gender: 'Female'),
        _child('Rohan', DateTime(2017, 3, 1)),
        _child('Grown', DateTime(1990, 1, 1)),
      ],
    );
    expect(
      [for (final s in out) (s.subject, s.pooja)],
      [
        ('Newborn', Pooja.namkaran),
        ('Aarav', Pooja.annaprashan),
        ('Meera', Pooja.mundan),
        ('Rohan', Pooja.upanayana),
      ],
    );
  });

  test('at most six suggestions', () {
    final out = panditSuggestions(
      today: today,
      chart: (
        name: 'R',
        manglik: true,
        kaalSarp: true,
        sadeSati: true,
        pitra: true,
      ),
      plans: [(name: 'Home', majorIssues: 1)],
      family: [
        _child('A', DateTime(2026, 11, 25)),
        _child('B', DateTime(2026, 6, 1)),
      ],
    );
    expect(out, hasLength(6));
  });
}
