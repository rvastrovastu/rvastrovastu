/// Off the web there is no browser speech: the phone's own voice is used.
class BrowserSpeech {
  static bool get available => false;

  /// Call straight from the tap, before anything waits.
  static void unlock() {}

  static Future<List<Map<String, String>>> voices() async => const [];

  static Future<void> say(
    String text, {
    Map<String, String>? voice,
    required String language,
    required double rate,
    required double pitch,
    required Duration timeout,
  }) async {}

  static void cancel() {}
}
