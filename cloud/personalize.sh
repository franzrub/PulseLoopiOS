#!/bin/bash
# Swaps the author's Apple identifiers for ours. Runs on the build machine only,
# so the committed sources stay identical to upstream and merge cleanly.
set -euo pipefail
cd "$(dirname "$0")/.."

OLD="xyz.sakshambhutani.pulseloop2"
NEW="com.franzrub.pulseloop"

grep -rlF "$OLD" PulseLoop.xcodeproj/project.pbxproj ./*.entitlements \
  PulseLoop PulseLoopWidgets PulseLoopLiveActivity | while IFS= read -r f; do
  sed -i '' "s/${OLD//./\\.}/$NEW/g" "$f"
done

# WeatherKit is only used by the optional AI Coach, which copes without it.
/usr/libexec/PlistBuddy -c "Delete :com.apple.developer.weatherkit" PulseLoop/PulseLoop.entitlements

if grep -rqF "$OLD" PulseLoop.xcodeproj/project.pbxproj ./*.entitlements PulseLoop PulseLoopWidgets PulseLoopLiveActivity; then
  echo "error: upstream identifiers left behind" >&2; exit 1
fi
