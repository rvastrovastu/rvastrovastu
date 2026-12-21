import '../../../l10n/app_localizations.dart';
import '../../astrology/presentation/utils/astrology_localization.dart';
import '../../your_day/domain/day_strength.dart';
import '../domain/circle.dart';

const _rashis = [
  'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo', //
  'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces',
];

extension CircleLabels on AppLocalizations {
  String circleKindName(CircleKind kind) => switch (kind) {
    CircleKind.parivaar => circKindParivaar,
    CircleKind.mandali => circKindMandali,
    CircleKind.circle => circKindCircle,
  };

  String circleKindHint(CircleKind kind) => switch (kind) {
    CircleKind.parivaar => circKindParivaarHint,
    CircleKind.mandali => circKindMandaliHint,
    CircleKind.circle => circKindCircleHint,
  };

  String moonSignName(int rashi) => rashiName(_rashis[rashi.clamp(0, 11)]);

  String moonNakshatraName(int nakshatra) =>
      nakshatraName(nakshatraNames[nakshatra.clamp(0, 26)]);

  String matchLabel(int score) => score >= 8
      ? circMatchHigh
      : score >= 6
      ? circMatchGood
      : score >= 4
      ? circMatchMixed
      : circMatchLow;

  String matchSignsLine(int apart) => switch (apart) {
    1 => circSigns1,
    2 => circSigns2,
    3 => circSigns3,
    4 => circSigns4,
    5 => circSigns5,
    6 => circSigns6,
    _ => circSigns7,
  };

  String matchTaraLine(int tara) => tara > 0
      ? circTaraGood
      : tara < 0
      ? circTaraTesting
      : circTaraMixed;
}

/// Tara Path time as m:ss.
String circleTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
