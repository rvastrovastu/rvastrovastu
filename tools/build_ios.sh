#!/usr/bin/env bash
# Builds the iPhone app "RV Vastu: Pandit & Pooja" (bundle id
# com.rvastrovastu.pooja) for App Store Connect.
#
# This is the ONLY way to build iOS for release: it uses lib/main_pooja.dart
# and --dart-define=APP_EDITION=pooja, so the charts, horoscopes, Kundli,
# Dasha, matching, AI astrologer and consultations are not compiled in.
# (A release iOS build of lib/main.dart refuses to start.)
#
# Usage, on the Mac:
#   tools/build_ios.sh                 # uses release-ios.json
#   tools/build_ios.sh staging.json    # any --dart-define file
#
# release-ios.json (not committed) = release.json with this app's own
# RevenueCat Apple key:
#   {
#     "APP_ENV": "production",
#     "SUPABASE_URL": "...", "SUPABASE_PUBLISHABLE_KEY": "...",
#     "REVENUECAT_APPLE_KEY": "appl_... (the RV Vastu iOS app in RevenueCat)"
#   }
#
# Output: build/ios/ipa/*.ipa (upload with Transporter, or open
# build/ios/archive/Runner.xcarchive in Xcode > Window > Organizer).
set -euo pipefail
cd "$(dirname "$0")/.."

DEFINES="${1:-release-ios.json}"
if [[ ! -f "$DEFINES" ]]; then
  echo "Missing $DEFINES (see the comment at the top of this script)." >&2
  exit 1
fi

echo "== Packages"
flutter pub get
flutter gen-l10n

echo "== Checks"
flutter analyze lib/main_pooja.dart lib/pooja
dart run tool/check_pooja_routes.dart

echo "== iOS build: RV Vastu: Pandit & Pooja"
flutter build ipa --release \
  -t lib/main_pooja.dart \
  --dart-define=APP_EDITION=pooja \
  --dart-define-from-file="$DEFINES"

echo
echo "Done: build/ios/ipa/ (upload with Transporter or Xcode Organizer)."
