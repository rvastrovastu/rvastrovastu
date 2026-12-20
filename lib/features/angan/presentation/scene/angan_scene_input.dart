import '../../../../l10n/app_localizations.dart';
import '../../../your_day/domain/day_strength.dart' show nakshatraNames;
import '../../domain/angan.dart';
import 'angan_scene.dart';

/// The l10n key of a nakshatra (spaces become underscores).
String nakshatraKey(int index) =>
    nakshatraNames[index.clamp(0, nakshatraNames.length - 1)].replaceAll(' ', '_');

/// The scene for [state] on [today].
AnganSceneInput anganSceneInput({
  required AnganState state,
  required DateTime today,
  required AnganSky sky,
  required bool morning,
  required AppLocalizations l10n,
  bool drops = false,
  String? home,
  int? growth,
}) {
  final colour = luckyColourOf(today);
  return AnganSceneInput(
    plant: state.plant,
    home: home ?? state.home,
    growth: growth ?? state.sadhana,
    blossoms: state.purna,
    morning: morning,
    watered: state.did(today, AnganAct.read),
    diyaLit: state.did(today, AnganAct.diya),
    purnaToday: state.purnaOn(today),
    droop: state.awayOn(today),
    drops: drops,
    tithi: sky.tithi,
    phase: sky.phase,
    nakshatra: sky.nakshatra,
    nakshatraLabel: l10n.nakshatraName(nakshatraKey(sky.nakshatra)),
    luckyColour: colour.hex,
    luckyIsWhite: colour == LuckyColour.white,
    festival: sky.festival,
    decor: state.decor.toSet(),
    visitor: state.visitorOn(today),
  );
}
