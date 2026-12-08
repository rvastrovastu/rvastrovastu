import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_edition.dart';
import 'core/config/app_initialization.dart';
import 'core/telemetry/telemetry.dart';
import 'pooja/pooja_app.dart';

/// Entry point of the App Store app "RV Vastu: Pandit & Pooja".
///
/// Build it with tools/build_ios.sh, which passes
/// `-t lib/main_pooja.dart --dart-define=APP_EDITION=pooja`. Without that
/// define the shared screens would still carry the full app's chart
/// features, so this entry point refuses to start.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!AppEdition.pooja) {
    throw StateError(
      'lib/main_pooja.dart needs --dart-define=APP_EDITION=pooja '
      '(use tools/build_ios.sh).',
    );
  }

  // Release builds print only store and payment diagnostics (no personal
  // data).
  if (kReleaseMode) {
    final printToConsole = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && _releaseLogTags.any(message.startsWith)) {
        printToConsole(message, wrapWidth: wrapWidth);
      }
    };
  }

  // Place search uses GeoNames data (CC BY 4.0).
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

  await Telemetry.init();
  Telemetry.captureUncaughtErrors();

  await AppInitialization.initialize();

  runApp(const ProviderScope(child: PoojaApp()));
}

const _releaseLogTags = ['[PURCHASE]', '[STORE]', '[PAYWALL]', '[MEMBERSHIP]'];
