import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/core/storage/device_owner.dart';
import 'package:rv_astro_vastu/features/daily_loop/data/daily_loop_storage.dart';
import 'package:rv_astro_vastu/features/daily_loop/domain/daily_loop.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const personal = {
    'birth_profiles': '[]',
    'sadhana_log_v1': '{"2026-12-20":["diya"]}',
    'family_dates_v1': '[]',
    'tulsi_angan_v1': '{"setup":true}',
    'game_plays_tara_path': '{}',
    'daily_loop_check_ins': '{}',
  };
  const settings = {'app_language': 'hi', 'japa_mantra': 'om'};

  Future<SharedPreferences> start(String? owner) async {
    SharedPreferences.setMockInitialValues({
      ...personal,
      ...settings,
      'device_data_owner': ?owner,
    });
    return SharedPreferences.getInstance();
  }

  test('a guest\'s data joins the first account signed in to', () async {
    final prefs = await start(null);
    await DeviceDataOwner.claimFor('me');
    for (final k in personal.keys) {
      expect(prefs.containsKey(k), isTrue, reason: k);
    }
    expect(prefs.getString(DeviceDataOwner.key), 'me');
  });

  test('signing out and back in keeps everything', () async {
    final prefs = await start('me');
    await DeviceDataOwner.claimFor('me');
    for (final k in personal.keys) {
      expect(prefs.containsKey(k), isTrue, reason: k);
    }
  });

  test('another account on this phone never gets the last person\'s data',
      () async {
    final prefs = await start('someone-else');
    await Future.wait([
      DeviceDataOwner.claimFor('me'),
      DeviceDataOwner.claimFor('me'),
    ]);
    for (final k in personal.keys) {
      expect(prefs.containsKey(k), isFalse, reason: k);
    }
    // Device settings stay.
    for (final e in settings.entries) {
      expect(prefs.getString(e.key), e.value);
    }
    expect(prefs.getString(DeviceDataOwner.key), 'me');
  });

  test('remedy days and check-ins merge, nothing lost', () {
    const phone = DailyLoopRecord(
      remedyDays: {'2026-12-21'},
      checkIns: {'2026-12-21': CheckIn.values.first},
    );
    final cloud = DailyLoopRecord.fromJson({
      'remedy': ['2026-12-19', '2026-12-20'],
      'checkIns': {'2026-12-20': CheckIn.values.last.name},
    });
    final merged = DailyLoopRecord.merge(phone, cloud);
    expect(merged.remedyDays, {'2026-12-19', '2026-12-20', '2026-12-21'});
    expect(merged.checkIns.length, 2);
    final back = DailyLoopRecord.fromJson(merged.toJson());
    expect(back.remedyDays, merged.remedyDays);
    expect(back.checkIns, merged.checkIns);
  });
}
