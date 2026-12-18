// Guards the App Store pooja app (lib/main_pooja.dart) against chart and
// reading features creeping in. Run by tools/build_ios.sh and the tests:
//
//   dart run tool/check_pooja_routes.dart
//
// Fails when a file under lib/pooja (or lib/main_pooja.dart) imports one of
// the astrology features, or when the pooja router names one of their
// routes. The shared screens it does use guard their chart parts with
// AppEdition.pooja, which the compiler removes from the pooja build.
import 'dart:io';

/// Feature folders that must never be imported by the pooja app's own code.
const forbiddenFeatures = [
  'ai_astrologer',
  'astrology',
  'baby_names',
  'compatibility',
  'consultation',
  'daily_loop',
  'dasha',
  'dosha',
  'gochar',
  'home',
  'horoscope',
  'kp',
  'kundali',
  'numerology',
  'rashifal',
  'remedies',
  'strength',
  'varshphal',
  'your_day',
  'yogas',
];

/// Files inside forbidden folders that the pooja app may use: widgets of
/// the full app's Today that show only the Panchang and festivals.
const allowedFiles = [
  'features/home/presentation/widgets/panchang_section.dart',
  'features/home/presentation/widgets/home_festival_card.dart',
  // Planet names only (Sun, Venus…) for the Hora on Today.
  'features/astrology/presentation/utils/astrology_localization.dart',
];

/// Routes of the full app that the pooja router must not have.
const forbiddenRoutes = [
  "'/kundali'",
  "'/consult'",
  "'/ask'",
  "'/dosha'",
  "'/rashifal'",
  "'/gochar'",
  "'/numerology'",
  "'/remedies'",
  "'/compatibility'",
  "'/varshphal'",
  "'/strength'",
  "'/kp'",
  "'/week-ahead'",
  "'/past-days'",
  "'/plan-days'",
  "'/baby-names'",
  "'/saved-profiles'",
  "'/muhurat-finder'",
];

void main() {
  final problems = <String>[];
  final files = [
    File('lib/main_pooja.dart'),
    ...Directory('lib/pooja')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart')),
  ];
  final importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');
  for (final file in files) {
    for (final line in file.readAsLinesSync()) {
      final m = importPattern.firstMatch(line);
      if (m == null) continue;
      final path = m.group(1)!;
      if (allowedFiles.any(path.endsWith)) continue;
      for (final feature in forbiddenFeatures) {
        if (path.contains('features/$feature/')) {
          problems.add('${file.path}: imports $path');
        }
      }
    }
  }
  final router = File('lib/pooja/pooja_router.dart').readAsStringSync();
  for (final route in forbiddenRoutes) {
    if (router.contains("path: $route")) {
      problems.add('lib/pooja/pooja_router.dart: has route $route');
    }
  }
  if (problems.isEmpty) {
    stdout.writeln('Pooja app check: OK (${files.length} files).');
    return;
  }
  stderr.writeln('Pooja app check failed:');
  for (final p in problems) {
    stderr.writeln('  $p');
  }
  exitCode = 1;
}
