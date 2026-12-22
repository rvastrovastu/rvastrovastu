/// The browser's own speech on the web; does nothing elsewhere.
export 'browser_speech_stub.dart'
    if (dart.library.js_interop) 'browser_speech_web.dart';
