import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:swisseph/swisseph.dart';
import 'package:rv_astro_vastu/core/telemetry/telemetry.dart';

/// Keeps the Swiss Ephemeris library to one user at a time.
///
/// The C library keeps global state (ephemeris files, observer position,
/// sidereal mode), so a calculation on a background isolate running at the
/// same moment as one on the main isolate corrupts both (NaN sunrise
/// times: "Infinity or NaN toInt"). Background jobs go through
/// [runExclusive], one after another, and [loadSwissEph] waits until none
/// is running before main-isolate code uses the library.
abstract final class SwissEphGate {
  static Future<void> _tail = Future.value();

  /// Runs [job], which uses the library on another isolate, after any
  /// earlier job has finished.
  static Future<T> runExclusive<T>(Future<T> Function() job) {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    return previous.then((_) => job()).whenComplete(done.complete);
  }

  /// Completes when no background job is running or waiting.
  static Future<void> idle() async {
    while (true) {
      final tail = _tail;
      await tail;
      if (identical(tail, _tail)) return;
    }
  }
}

/// Where the web build serves the package's WebAssembly module
/// (swisseph.js + swisseph.wasm), relative to the app's base href. Null is
/// the package default, `swisseph` next to index.html, which is where
/// tools/build_web.sh puts both files; the others are fallbacks.
@visibleForTesting
const webEphemerisPaths = <String?>[null, 'swisseph', 'assets/swisseph'];

/// Opens the bundled Swiss Ephemeris library for this platform. Callers
/// close it when done.
///
/// On the web this is the package's WebAssembly build, which uses the
/// Moshier ephemeris, the same as the phone builds (no .se1 files are
/// bundled), so charts match across platforms.
Future<SwissEph> loadSwissEph() async {
  await SwissEphGate.idle();
  if (kIsWeb) return _loadWeb();
  if (Platform.isIOS) {
    final appDirectory = File(Platform.resolvedExecutable).parent;
    final framework =
        '${appDirectory.path}/Frameworks/swisseph.framework/swisseph';
    if (File(framework).existsSync()) return SwissEph(framework);
    throw StateError('Swiss Ephemeris framework not found at: $framework');
  }
  if (Platform.isMacOS) {
    final contents = File(Platform.resolvedExecutable).parent.parent;
    final framework = '${contents.path}/Frameworks/swisseph.framework/swisseph';
    if (File(framework).existsSync()) return SwissEph(framework);
  }
  // Android: Flutter bundles the library inside the app as
  // libswisseph.so, which opens by name.
  if (Platform.isAndroid) {
    try {
      return SwissEph('libswisseph.so');
    } catch (error, stack) {
      Telemetry.recordError(error, stack, reason: 'ephemeris_android_load');
    }
  }
  return SwissEph.load();
}

/// The one WebAssembly instance every caller shares on the web.
///
/// Each `SwissEph.load` on the web instantiates a new module and makes its
/// memory the global one (`GlobalMemory.yes`). A calculation that was
/// already running against an earlier instance then reads its results from
/// the new instance's memory and gets zeros. Today opens several
/// calculations at once, which left the festival card empty. Sharing one
/// instance avoids that; `close()` on it only resets Swiss Ephemeris state,
/// which every caller sets up again before use.
Future<SwissEph>? _webShared;

Future<SwissEph> _loadWeb() async {
  final shared = _webShared ??= _openWeb();
  try {
    return await shared;
  } catch (_) {
    // Let a failed load be retried next time.
    if (identical(_webShared, shared)) _webShared = null;
    rethrow;
  }
}

Future<SwissEph> _openWeb() async {
  Object? lastError;
  StackTrace? lastStack;
  for (final path in webEphemerisPaths) {
    try {
      return await _open(path);
    } catch (error, stack) {
      lastError = error;
      lastStack = stack;
      debugPrint(
        '[EPHEMERIS] web load failed for ${path ?? 'default'}: $error',
      );
    }
  }
  Telemetry.recordError(lastError!, lastStack, reason: 'ephemeris_web_load');
  throw StateError('Swiss Ephemeris WebAssembly module not found: $lastError');
}

/// [SwissEph.load] with the package's default location when [path] is null.
Future<SwissEph> _open(String? path) =>
    path == null ? SwissEph.load() : SwissEph.load(path);
