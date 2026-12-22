import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/angan/domain/angan.dart';
import 'package:rv_astro_vastu/features/angan/presentation/angan_providers.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/presentation/providers/birth_profile_provider.dart';
import 'package:rv_astro_vastu/features/circles/presentation/circles_providers.dart';
import 'package:rv_astro_vastu/features/games/data/game_plays_repository.dart';
import 'package:rv_astro_vastu/features/games/presentation/tara_path_providers.dart';
import 'package:rv_astro_vastu/features/help/getting_started_card.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:rv_astro_vastu/pooja/family/family_date.dart';
import 'package:rv_astro_vastu/pooja/family/family_dates_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoBirth extends BirthProfileNotifier {
  @override
  BirthProfileModel? build() => null;
}

class _Angan extends AnganNotifier {
  _Angan(this.setup);
  final bool setup;
  @override
  Future<AnganState> build() async => AnganState(setup: setup);
}

class _Plays extends TaraPlaysNotifier {
  _Plays(this.played);
  final bool played;
  @override
  Future<Map<String, GamePlay>> build() async {
    if (!played) return {};
    final play = GamePlay(day: DateTime(2026, 12, 20), seconds: 40);
    return {play.key: play};
  }
}

class _Dates extends FamilyDatesNotifier {
  @override
  Future<List<FamilyDate>> build() async => const [];
}

void main() {
  setUp(() => GettingStartedCard.enabled = true);
  tearDown(() => GettingStartedCard.enabled = false);

  Future<void> pump(
    WidgetTester tester, {
    required bool planted,
    required bool played,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          birthProfileProvider.overrideWith(_NoBirth.new),
          anganProvider.overrideWith(() => _Angan(planted)),
          taraPlaysProvider.overrideWith(() => _Plays(played)),
          familyDatesProvider.overrideWith(_Dates.new),
          myCirclesProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en')],
          home: Scaffold(
            body: SingleChildScrollView(child: GettingStartedCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final card = find.byKey(const ValueKey('gettingStarted'));

  testWidgets('shows for someone new, and Hide puts it away for good', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pump(tester, planted: false, played: false);

    expect(card, findsOneWidget);
    expect(find.text('0 of 5 done'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('gettingStartedHide')));
    await tester.pumpAndSettle();
    expect(card, findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(GettingStartedCard.hiddenKey), isTrue);
  });

  testWidgets('stays away for someone who already uses the app', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pump(tester, planted: true, played: true);

    expect(card, findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(GettingStartedCard.hiddenKey), isTrue);
    expect(prefs.getBool(GettingStartedCard.checkedKey), isTrue);
  });

  testWidgets('keeps showing for someone new as they tick steps off', (
    tester,
  ) async {
    // Seen before as new, so later progress doesn't hide it.
    SharedPreferences.setMockInitialValues({
      GettingStartedCard.checkedKey: true,
    });
    await pump(tester, planted: true, played: true);

    expect(card, findsOneWidget);
    expect(find.text('2 of 5 done'), findsOneWidget);
  });
}
