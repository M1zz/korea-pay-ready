#!/bin/sh
# Gate before deploy: if this fails, DeployBar does not archive.
# String Catalog checks are built into DeployBar; this runs the app's own tests.
#
# Do not set CODE_SIGNING_ALLOWED=NO to speed this up: missing entitlements
# would only surface on the real deploy path.
set -e
# The Xcode project lives in ios/, next to this scripts/ folder.
cd "$(dirname "$0")/.."

SCHEME="KoreaPayReady"
PROJECT="KoreaPayReady.xcodeproj"

# Newest iOS runtime's iPhone; an older runtime picked first fails with exit 70.
DEST_ID="$(xcrun simctl list devices available --json | python3 -c '
import json, re, sys
best = None
for runtime, devices in json.load(sys.stdin)["devices"].items():
    m = re.search(r"iOS-(\d+)-(\d+)", runtime)
    if not m:
        continue
    version = (int(m.group(1)), int(m.group(2)))
    for d in devices:
        if d.get("isAvailable") and "iPhone" in d.get("name", ""):
            if best is None or version > best[0]:
                best = (version, d["udid"])
print(best[1] if best else "")
')"
if [ -z "$DEST_ID" ]; then
  echo "❌ No available iPhone simulator"
  xcrun simctl list devices available | head -30
  exit 1
fi

echo "🧪 Running all tests ($SCHEME)"
xcodebuild test \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,id=$DEST_ID" \
  -quiet

echo ""
echo "✅ Gate passed"
