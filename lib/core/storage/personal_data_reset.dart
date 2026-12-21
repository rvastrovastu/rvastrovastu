import 'package:shared_preferences/shared_preferences.dart';

import '../../features/vastu/layout/data/vastu_layout_repository.dart';

/// Removes the personal data kept on this device: when an account is
/// deleted, or before a different account takes over the phone (see
/// device_owner.dart). Signing out does not call this, so nothing is lost.
/// Birth profiles, Vastu plans, daily check-ins and remedies, the ritual
/// log, family dates, Tara Path plays and the Tulsi Angan go; device
/// settings (language, chart style, reminders, AI consent) are kept.
Future<void> clearPersonalDeviceData() async {
  final preferences = await SharedPreferences.getInstance();
  const personalKeys = [
    'birth_profile',
    'birth_profiles',
    'active_birth_profile_id',
    'vastu_layouts',
    'vastu_report_assignments',
    'daily_loop_remedy_days',
    'daily_loop_check_ins',
    'sadhana_log_v1',
    'family_dates_v1',
    'tulsi_angan_v1',
    'tulsi_angan_owner',
  ];
  for (final key in personalKeys) {
    await preferences.remove(key);
  }
  for (final key in preferences.getKeys().toList()) {
    if (key.startsWith('game_plays_')) await preferences.remove(key);
  }
  try {
    await const VastuImageStore().deleteAll();
  } catch (_) {
    // Plan images are removed on a best-effort basis.
  }
}
