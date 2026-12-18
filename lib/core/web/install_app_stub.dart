import 'install_app.dart';

/// The phone apps are already installed.
bool get canOfferInstall => false;

/// Whether the browser's own install dialog can be shown.
bool get canPromptInstall => false;

InstallPlatform get installPlatform => InstallPlatform.desktop;

/// Shows the browser's install dialog; true if the user accepted.
Future<bool> promptInstall() async => false;
