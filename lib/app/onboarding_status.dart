import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that the first-run tour was finished or skipped, so the app
/// opens on Today next time even without a birth profile.
///
/// On the web, `webReturningKey` also tells the website's landing page to
/// send a returning visitor straight to the app (shared_preferences stores
/// it in localStorage as `flutter.web_returning`).
class OnboardingStatus {
  const OnboardingStatus._();

  static const _doneKey = 'onboarding_done';
  static const webReturningKey = 'web_returning';

  static Future<bool> isDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_doneKey) ?? false;
  }

  static Future<void> markDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey, true);
  }

  static bool _webReturningSaved = false;

  /// Called whenever the main tabs show on the web; saves the flag once
  /// per session.
  static Future<void> markWebReturning() async {
    if (_webReturningSaved) return;
    _webReturningSaved = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(webReturningKey, true);
  }
}
