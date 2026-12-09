#!/usr/bin/env bash
# Builds the iPhone app on a Mac and opens the archive in Xcode's Organizer for upload to TestFlight.
# Usage: scripts/ios-testflight.sh [https://server-address]
# The address is only the one the app starts with; testers can change it on the sign-in screen.
set -euo pipefail
cd "$(dirname "$0")/../app"

# Build number = number of commits, so every upload is higher than the last (App Store Connect requires it).
BUILD=$(git rev-list --count HEAD)

flutter pub get
flutter gen-l10n
flutter analyze
flutter test

if [ -n "${1:-}" ]; then
  flutter build ipa --release --build-number="$BUILD" --dart-define=API_BASE="${1%/}"
else
  flutter build ipa --release --build-number="$BUILD"
fi

echo "Build $BUILD archived. In the Organizer: Distribute App > App Store Connect > Distribute."
open build/ios/archive/Runner.xcarchive
