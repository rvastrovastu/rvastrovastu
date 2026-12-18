import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'install_app.dart';

JSObject? get _holder => globalContext.getProperty<JSObject?>('rvInstall'.toJS);

JSObject? get _deferredPrompt => _holder?.getProperty<JSObject?>('prompt'.toJS);

bool get _runningInstalled {
  if (web.window.matchMedia('(display-mode: standalone)').matches) {
    return true;
  }
  // Safari on iPhone and iPad reports a home-screen launch this way.
  final standalone = web.window.navigator.getProperty<JSAny?>(
    'standalone'.toJS,
  );
  return standalone.dartify() == true;
}

/// Offered in the browser, never inside the installed app itself.
bool get canOfferInstall => !_runningInstalled;

bool get canPromptInstall => _deferredPrompt != null;

InstallPlatform get installPlatform {
  final agent = web.window.navigator.userAgent;
  if (RegExp('iPhone|iPad|iPod').hasMatch(agent)) return InstallPlatform.iOS;
  // iPadOS reports itself as a Mac but has a touch screen.
  if (agent.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1) {
    return InstallPlatform.iOS;
  }
  if (agent.contains('Android')) return InstallPlatform.android;
  return InstallPlatform.desktop;
}

Future<bool> promptInstall() async {
  final prompt = _deferredPrompt;
  if (prompt == null) return false;
  try {
    await prompt.callMethod<JSPromise<JSAny?>>('prompt'.toJS).toDart;
    final choice = await prompt
        .getProperty<JSPromise<JSObject>>('userChoice'.toJS)
        .toDart;
    // The event can only be used once.
    _holder?.setProperty('prompt'.toJS, null);
    return choice.getProperty<JSString?>('outcome'.toJS)?.toDart == 'accepted';
  } catch (_) {
    return false;
  }
}
