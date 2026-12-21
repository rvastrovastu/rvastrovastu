import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_initialization.dart';
import 'personal_data_reset.dart';

/// Whose account the personal data kept on this phone belongs to.
///
/// Signing out keeps everything on the phone, so the same person signing
/// back in finds it all, and the phone's copy merges with the account's.
/// Before any feature merges the phone's copy into an account, it calls
/// [claimFor]: if the phone's data was last saved for a different account,
/// it is cleared from the phone first (it is safe in that account), so it
/// never mixes into this one. A guest's data has no owner yet, so it joins
/// the first account signed in to.
class DeviceDataOwner {
  static const key = 'device_data_owner';

  static Future<void> _queue = Future.value();

  /// The signed-in email account's id; null for a guest or offline setup.
  static String? get signedInId {
    if (!AppInitialization.supabaseAvailable) return null;
    final User? user = AppInitialization.supabase.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return user.id;
  }

  /// Makes this phone's personal data [uid]'s, clearing another account's
  /// first. Safe to call from many features at once: they run in turn.
  static Future<void> claimFor(String uid) {
    final next = _queue.then((_) => _claim(uid));
    _queue = next.catchError((Object error) {
      debugPrint('[DEVICE OWNER] claim failed: $error');
    });
    return _queue;
  }

  static Future<void> _claim(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString(key);
    if (owner == uid) return;
    if (owner != null) await clearPersonalDeviceData();
    await prefs.setString(key, uid);
  }
}
