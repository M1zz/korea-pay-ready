#!/bin/bash
# Captures the raw App Store screenshots for each language into docs/screenshots/raw/<lang>/.
# Usage: scripts/capture_screenshots.sh [lang ...]   (default: ko en ja zh-Hans)
# Fails (exit 1) and lists the scenes it could not capture; old files are not counted as success.
set -u
cd "$(dirname "$0")/.."
SIM="${SIM:-77F10E07-22CF-4CBC-B6DA-819D3D05387A}"   # iPhone 18 Pro Max (6.9")
LANGS=("${@:-ko en ja zh-Hans}"); [ $# -eq 0 ] && LANGS=(ko en ja zh-Hans)
DD="${DERIVED_DATA:-/tmp/kpr-shots-dd}"
SHOTS=(01-checklist 02-detail 03-fair-fare 04-meter)
FAILED=()

xcrun simctl boot "$SIM" 2>/dev/null; xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl status_bar "$SIM" override --time 9:41 --dataNetwork wifi --wifiBars 3 --cellularBars 4 --batteryState charged --batteryLevel 100
xcodebuild build-for-testing -project KoreaPayReady.xcodeproj -scheme KoreaPayReady \
  -destination "id=$SIM" -derivedDataPath "$DD" -quiet || exit 1
xcrun simctl privacy "$SIM" grant location com.ysoup.KoreaPayReady 2>/dev/null

for lang in "${LANGS[@]}"; do
  out="docs/screenshots/raw/$lang"; mkdir -p "$out"; rm -f "$out"/*.png
  log="$DD/shots-$lang.log"; : > "$log"
  xcrun simctl location "$SIM" set 37.5636,126.9826   # Myeong-dong
  TEST_RUNNER_SHOT_LANG="$lang" xcodebuild test-without-building -project KoreaPayReady.xcodeproj \
    -scheme KoreaPayReady -destination "id=$SIM" -derivedDataPath "$DD" \
    -only-testing:KoreaPayReadyUITests/ScreenshotUITests > "$log" 2>&1 &
  test_pid=$!
  for name in "${SHOTS[@]}"; do
    if [ "$name" = "04-meter" ]; then
      until grep -q "SHOT-RIDE-STARTED" "$log" || ! kill -0 $test_pid 2>/dev/null; do sleep 1; done
      # City speed (15 m/s, 54 km/h) toward Gangnam; 2.5 minutes passes the base distance
      xcrun simctl location "$SIM" start --speed=15 --interval=1 \
        37.5636,126.9826 37.5600,126.9950 37.5450,127.0100 37.5300,127.0200 37.5100,127.0270 37.4980,127.0280 &
    fi
    until grep -q "SHOT:$name" "$log" || ! kill -0 $test_pid 2>/dev/null; do sleep 1; done
    if grep -q "SHOT:$name" "$log"; then
      sleep 3
      xcrun simctl io "$SIM" screenshot "$out/$name.png" >/dev/null 2>&1 || FAILED+=("$lang/$name")
    else
      FAILED+=("$lang/$name")
    fi
  done
  wait $test_pid || true
  xcrun simctl location "$SIM" clear
done
xcrun simctl status_bar "$SIM" clear

if [ ${#FAILED[@]} -gt 0 ]; then
  echo "❌ Not captured: ${FAILED[*]}"; exit 1
fi
echo "✅ Captured ${#SHOTS[@]} scenes for: ${LANGS[*]}"
