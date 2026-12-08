import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_initialization.dart';
import 'core/telemetry/telemetry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // On iPhone only the App Store app "RV Vastu: Pandit & Pooja" ships
  // (lib/main_pooja.dart, built with tools/build_ios.sh). A release build of
  // this full app for iOS stops here instead of reaching App Review.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS && kReleaseMode) {
    runApp(const _WrongIosBuild());
    return;
  }

  // Release builds: many logs print birth details, places and names. Keep
  // only the store and payment diagnostics, which hold no personal data.
  if (kReleaseMode) {
    final printToConsole = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && _releaseLogTags.any(message.startsWith)) {
        printToConsole(message, wrapWidth: wrapWidth);
      }
    };
  }

  // Place-of-birth search uses GeoNames data (CC BY 4.0).
  LicenseRegistry.addLicense(
    () => Stream.value(
      const LicenseEntryWithLineBreaks(
        ['GeoNames'],
        'City and region names and coordinates from GeoNames '
        '(https://www.geonames.org), licensed under Creative Commons '
        'Attribution 4.0 (https://creativecommons.org/licenses/by/4.0/).',
      ),
    ),
  );

  // Crash reports and product events (does nothing until Firebase is set up).
  await Telemetry.init();
  Telemetry.captureUncaughtErrors();

  await AppInitialization.initialize();

  runApp(const ProviderScope(child: RvAstroVastuApp()));
}

/// Log prefixes still printed in release builds (see main).
const _releaseLogTags = ['[PURCHASE]', '[STORE]', '[PAYWALL]', '[MEMBERSHIP]'];

/// Shown when the full app was built for iOS by mistake.
class _WrongIosBuild extends StatelessWidget {
  const _WrongIosBuild();

  @override
  Widget build(BuildContext context) => const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'This is the Android build. Build the iPhone app with '
            'tools/build_ios.sh.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
