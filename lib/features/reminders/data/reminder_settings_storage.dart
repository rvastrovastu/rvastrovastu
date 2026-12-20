import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/reminder_settings.dart';

class ReminderSettingsStorage {
  static const _configured = 'reminders_configured';
  static const _morning = 'reminders_morning';
  static const _hour = 'reminders_morning_hour';
  static const _minute = 'reminders_morning_minute';
  static const _festivals = 'reminders_festivals';
  static const _vrats = 'reminders_vrats';
  static const _transits = 'reminders_transits';
  static const _checkIn = 'reminders_check_in';
  static const _dasha = 'reminders_dasha';
  static const _angan = 'reminders_angan';

  /// Set once the old 7:00 default has been moved to 8:00.
  static const _eightAm = 'reminders_default_8am';

  const ReminderSettingsStorage();

  Future<ReminderSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    const defaults = ReminderSettings();

    // The morning briefing moved from 7:00 to 8:00. Anyone still on the
    // old default moves with it, once; a time the user picked is kept.
    if (!(prefs.getBool(_eightAm) ?? false)) {
      if (prefs.getInt(_hour) == 7 && (prefs.getInt(_minute) ?? 0) == 0) {
        await prefs.setInt(_hour, defaults.morningHour);
      }
      await prefs.setBool(_eightAm, true);
    }

    return ReminderSettings(
      configured: prefs.getBool(_configured) ?? defaults.configured,
      morningEnabled: prefs.getBool(_morning) ?? defaults.morningEnabled,
      morningHour: prefs.getInt(_hour) ?? defaults.morningHour,
      morningMinute: prefs.getInt(_minute) ?? defaults.morningMinute,
      festivalsEnabled: prefs.getBool(_festivals) ?? defaults.festivalsEnabled,
      vratsEnabled: prefs.getBool(_vrats) ?? defaults.vratsEnabled,
      transitsEnabled: prefs.getBool(_transits) ?? defaults.transitsEnabled,
      checkInEnabled: prefs.getBool(_checkIn) ?? defaults.checkInEnabled,
      dashaEnabled: prefs.getBool(_dasha) ?? defaults.dashaEnabled,
      anganEnabled: prefs.getBool(_angan) ?? defaults.anganEnabled,
    );
  }

  Future<void> save(ReminderSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_configured, settings.configured);
    await prefs.setBool(_morning, settings.morningEnabled);
    await prefs.setInt(_hour, settings.morningHour);
    await prefs.setInt(_minute, settings.morningMinute);
    await prefs.setBool(_festivals, settings.festivalsEnabled);
    await prefs.setBool(_vrats, settings.vratsEnabled);
    await prefs.setBool(_transits, settings.transitsEnabled);
    await prefs.setBool(_checkIn, settings.checkInEnabled);
    await prefs.setBool(_dasha, settings.dashaEnabled);
    await prefs.setBool(_angan, settings.anganEnabled);
  }
}
