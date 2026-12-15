#!/usr/bin/env bash
# Runs the iPhone app (RV Vastu: Pandit & Pooja) on a simulator or a
# connected iPhone, with the same settings as the release build: the
# RevenueCat key from release-ios.json and Firebase from the plist.
#
#   tools/run_ios.sh                      # pick a device when asked
#   tools/run_ios.sh -d "iPhone 17 Pro"   # any extra flutter run options
#   tools/run_ios.sh --release -d "Ritesh's iPhone"
set -euo pipefail
cd "$(dirname "$0")/.."

DEFINES=release-ios.json
[[ -f "$DEFINES" ]] || { echo "Missing $DEFINES (see tools/build_ios.sh)." >&2; exit 1; }

PLIST="ios/Runner/GoogleService-Info.plist"
FIREBASE_DEFINES=()
if [[ -f "$PLIST" ]]; then
  pb() { /usr/libexec/PlistBuddy -c "Print :$1" "$PLIST" 2>/dev/null || true; }
  FIREBASE_DEFINES=(
    "--dart-define=FIREBASE_IOS_API_KEY=$(pb API_KEY)"
    "--dart-define=FIREBASE_IOS_APP_ID=$(pb GOOGLE_APP_ID)"
    "--dart-define=FIREBASE_IOS_SENDER_ID=$(pb GCM_SENDER_ID)"
    "--dart-define=FIREBASE_IOS_PROJECT_ID=$(pb PROJECT_ID)"
    "--dart-define=FIREBASE_IOS_STORAGE_BUCKET=$(pb STORAGE_BUCKET)"
    "--dart-define=FIREBASE_IOS_BUNDLE_ID=$(pb BUNDLE_ID)"
  )
fi

flutter run -t lib/main_pooja.dart \
  --dart-define=APP_EDITION=pooja \
  --dart-define-from-file="$DEFINES" \
  ${FIREBASE_DEFINES[@]+"${FIREBASE_DEFINES[@]}"} \
  "$@"
