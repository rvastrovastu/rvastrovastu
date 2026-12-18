import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rv_astro_vastu/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // Each language's theme uses its own Noto family, for the body text and
  // the headings alike.
  for (final code in [
    'en', 'es', 'hi', 'mr', 'gu', 'bn', 'pa', 'ta', 'te', 'kn', 'ml', //
  ]) {
    test('$code uses ${AppTheme.familyFor(code)}', () {
      final theme = AppTheme.dark(code);
      final family = AppTheme.familyFor(code).replaceAll(' ', '');
      expect(theme.textTheme.bodyMedium!.fontFamily, startsWith(family));
      expect(theme.textTheme.headlineSmall!.fontFamily, startsWith(family));
      // Not a different family whose name only starts the same way.
      expect(
        theme.textTheme.bodyMedium!.fontFamily,
        matches(RegExp('^${family}_')),
      );
    });
  }
}
