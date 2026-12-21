import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// The three AI guides. Each reads the user's chart and answers in its own
/// manner; the server gives each its focus (see ask-astrologer).
enum AiGuide {
  /// Direction: career, studies, money, the running dasha and timing.
  disha,

  /// A blessed sign: marriage timing, love, matching and family.
  shagun,

  /// A loving home: Vastu for the home and workplace.
  aashiyana;

  /// The id the server knows this guide by, and the one in `/ask?guide=`.
  String get id => name;

  static AiGuide fromId(String? id) =>
      AiGuide.values.firstWhere((g) => g.id == id, orElse: () => disha);

  IconData get icon => switch (this) {
    disha => Icons.explore_rounded,
    shagun => Icons.favorite_rounded,
    aashiyana => Icons.home_rounded,
  };

  /// The guide's colour, used for its avatar ring and accents.
  Color get color => switch (this) {
    disha => const Color(0xFFF0B43C),
    shagun => const Color(0xFFE08AA6),
    aashiyana => const Color(0xFF6FC79A),
  };

  /// A dark ink that reads on [color].
  Color get ink => switch (this) {
    disha => const Color(0xFF2A1A00),
    shagun => const Color(0xFF2A0A16),
    aashiyana => const Color(0xFF06281A),
  };

  String label(AppLocalizations l10n) => switch (this) {
    disha => l10n.aiDisha,
    shagun => l10n.aiShagun,
    aashiyana => l10n.aiAashiyana,
  };

  String focus(AppLocalizations l10n) => switch (this) {
    disha => l10n.aiDishaFocus,
    shagun => l10n.aiShagunFocus,
    aashiyana => l10n.aiAashiyanaFocus,
  };

  String about(AppLocalizations l10n) => switch (this) {
    disha => l10n.aiDishaAbout,
    shagun => l10n.aiShagunAbout,
    aashiyana => l10n.aiAashiyanaAbout,
  };

  /// Three starter questions in this guide's area.
  List<String> suggestions(AppLocalizations l10n) => switch (this) {
    disha => [l10n.aiDishaQ1, l10n.aiDishaQ2, l10n.aiDishaQ3],
    shagun => [l10n.aiShagunQ1, l10n.aiShagunQ2, l10n.aiShagunQ3],
    aashiyana => [l10n.aiAashiyanaQ1, l10n.aiAashiyanaQ2, l10n.aiAashiyanaQ3],
  };
}
