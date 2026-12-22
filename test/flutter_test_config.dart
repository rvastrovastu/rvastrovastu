import 'dart:async';

import 'package:rv_astro_vastu/core/widgets/feature_intro.dart';
import 'package:rv_astro_vastu/features/help/getting_started_card.dart';

/// Runs before every test file: first-time guidance stays out of the way
/// unless a test turns it on.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  FeatureIntroOnce.autoShow = false;
  GettingStartedCard.enabled = false;
  await testMain();
}
