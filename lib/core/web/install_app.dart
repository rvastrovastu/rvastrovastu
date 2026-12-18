/// Installing the web app to the home screen (a Progressive Web App).
///
/// On the web, `web/index.html` keeps Chrome's `beforeinstallprompt` event
/// so the menu can show the browser's own install dialog. Safari and
/// Firefox have no such event; there the menu shows the steps instead.
/// Elsewhere (the phone apps) nothing is offered.
library;

export 'install_app_stub.dart'
    if (dart.library.js_interop) 'install_app_web.dart';

/// Where the installable app is opened from, for the right instructions.
enum InstallPlatform { iOS, android, desktop }

/// Google Play listing of the phone app.
const googlePlayUrl =
    'https://play.google.com/store/apps/details?id=com.rvastrovastu.app';
