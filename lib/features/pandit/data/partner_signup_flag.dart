import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that someone started creating a pandit account on this
/// device, so that when they come back signed in (for example from the
/// "confirm your email" link) the app opens registration, not Today.
class PartnerSignupFlag {
  static const key = 'partner_signup_pending';

  const PartnerSignupFlag._();

  static Future<void> set() async =>
      (await SharedPreferences.getInstance()).setBool(key, true);

  static Future<bool> isSet() async =>
      (await SharedPreferences.getInstance()).getBool(key) ?? false;

  static Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(key);
}
