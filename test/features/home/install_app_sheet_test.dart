import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/core/web/install_app.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/install_app_sheet.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';

void main() {
  Future<AppLocalizations> pump(
    WidgetTester tester,
    InstallPlatform platform,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: InstallAppSheet(platform: platform)),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(InstallAppSheet)));
  }

  testWidgets('Android shows the steps and the Google Play app', (
    tester,
  ) async {
    final l10n = await pump(tester, InstallPlatform.android);
    expect(find.text(l10n.installAppStepsAndroid), findsOneWidget);
    expect(find.byKey(const ValueKey('installGooglePlay')), findsOneWidget);
  });

  testWidgets('iPhone shows Add to Home Screen and no Play button', (
    tester,
  ) async {
    final l10n = await pump(tester, InstallPlatform.iOS);
    expect(find.text(l10n.installAppStepsIos), findsOneWidget);
    expect(find.byKey(const ValueKey('installGooglePlay')), findsNothing);
  });

  test('phone apps never offer installing the web app', () {
    expect(canOfferInstall, isFalse);
    expect(canPromptInstall, isFalse);
  });
}
