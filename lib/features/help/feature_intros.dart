import 'package:flutter/material.dart';

import '../../core/widgets/feature_intro.dart';
import '../../l10n/app_localizations.dart';

/// The "How it works" for each newer feature.

FeatureIntro taraIntro(BuildContext context) {
  final l = AppLocalizations.of(context);
  return FeatureIntro(
    id: 'tara',
    icon: Icons.auto_awesome_rounded,
    color: const Color(0xFFFFE29A),
    title: l.taraIntroTitle,
    steps: [l.taraIntro1, l.taraIntro2, l.taraIntro3],
    faqs: [
      (l.taraFaq1Q, l.taraFaq1A),
      (l.taraFaq2Q, l.taraFaq2A),
      (l.taraFaq3Q, l.taraFaq3A),
    ],
  );
}

FeatureIntro circlesIntro(BuildContext context) {
  final l = AppLocalizations.of(context);
  return FeatureIntro(
    id: 'circles',
    icon: Icons.groups_rounded,
    color: const Color(0xFF6FC79A),
    title: l.circIntroTitle,
    steps: [l.circIntro1, l.circIntro2, l.circIntro3],
    faqs: [
      (l.circFaq1Q, l.circFaq1A),
      (l.circFaq2Q, l.circFaq2A),
      (l.circFaq3Q, l.circFaq3A),
    ],
  );
}

FeatureIntro guidesIntro(BuildContext context) {
  final l = AppLocalizations.of(context);
  return FeatureIntro(
    id: 'ai',
    icon: Icons.forum_rounded,
    color: const Color(0xFFF0B43C),
    title: l.aiIntroTitle,
    steps: [l.aiIntro1, l.aiIntro2, l.aiIntro3],
    faqs: [
      (l.aiFaq1Q, l.aiFaq1A),
      (l.aiFaq2Q, l.aiFaq2A),
      (l.aiFaq3Q, l.aiFaq3A),
    ],
  );
}

FeatureIntro familyIntro(BuildContext context) {
  final l = AppLocalizations.of(context);
  return FeatureIntro(
    id: 'family',
    icon: Icons.event_note_rounded,
    color: const Color(0xFFE08AA6),
    title: l.famIntroTitle,
    steps: [l.famIntro1, l.famIntro2, l.famIntro3],
    faqs: [
      (l.famFaq1Q, l.famFaq1A),
      (l.famFaq2Q, l.famFaq2A),
      (l.famFaq3Q, l.famFaq3A),
    ],
  );
}
