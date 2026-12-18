/// Which app this build is.
///
/// The App Store app "RV Vastu: Pandit & Pooja" is built from the same code
/// with `--dart-define=APP_EDITION=pooja` (see tools/build_ios.sh). It is a
/// family rituals app: book a pandit, follow the pooja live, family dates
/// by tithi, Vastu for the home, Panchang and festivals. It has no charts,
/// horoscopes, readings or predictions.
///
/// [AppEdition.pooja] is a compile-time constant: code behind
/// `if (!AppEdition.pooja)` is removed from the pooja build by the compiler,
/// so it is not in the app at all (nothing hidden that a server could turn
/// on later). Android and the website are the full app.
abstract final class AppEdition {
  static const String name = String.fromEnvironment('APP_EDITION');

  /// True only in the App Store "RV Vastu: Pandit & Pooja" build.
  static const bool pooja = name == 'pooja';

  /// The full RV Astro Vastu app (Android and the web).
  static const bool full = !pooja;

  /// The app's name as people see it.
  static const String displayName = pooja
      ? 'RV Vastu: Pandit & Pooja'
      : 'RV Astro Vastu';
}
