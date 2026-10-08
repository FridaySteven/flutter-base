#!/bin/sh
# Verify the signed app extracted from an App Store IPA export.
set -eu

fail() {
  echo "error: iOS distribution verification: $*" >&2
  exit 1
}

[ "$#" -ge 2 ] && [ "$#" -le 3 ] \
  || fail "Usage: sh ios/scripts/verify_distribution_app.sh /path/to/Runner.app expected.bundle.id [expected-team-id]"
distribution_app="$1"
expected_bundle_id="$2"
expected_team_id="${3:-}"
[ -n "$expected_bundle_id" ] || fail "Pass this app's expected bundle ID."
[ -d "$distribution_app" ] && [ -f "$distribution_app/Info.plist" ] \
  || fail "Pass the signed .app directory from the exported IPA."

bundle_id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$distribution_app/Info.plist")
[ "$bundle_id" = "$expected_bundle_id" ] || fail "Expected $expected_bundle_id; found $bundle_id."
codesign --verify --deep --strict "$distribution_app" \
  || fail "The application signature is invalid."
[ -f "$distribution_app/embedded.mobileprovision" ] \
  || fail "The app has no embedded provisioning profile."

verification_dir=$(mktemp -d)
trap 'rm -rf "$verification_dir"' EXIT HUP INT TERM
codesign -d --entitlements :- "$distribution_app" > "$verification_dir/app.plist" 2>/dev/null \
  || fail "The app has no readable code-signing entitlements."
security cms -D -i "$distribution_app/embedded.mobileprovision" > "$verification_dir/profile.plist" \
  || fail "The provisioning profile could not be decoded."

python3 - "$verification_dir" "$expected_bundle_id" "$expected_team_id" <<'PY'
from datetime import datetime, timezone
from pathlib import Path
import plistlib
import sys


def fail(message):
    sys.exit(f"error: iOS distribution verification: {message}")


directory = Path(sys.argv[1])
bundle_id, expected_team = sys.argv[2:4]
try:
    app = plistlib.loads((directory / "app.plist").read_bytes())
    profile = plistlib.loads((directory / "profile.plist").read_bytes())
    entitlements = profile["Entitlements"]
    expiry = profile["ExpirationDate"].replace(tzinfo=timezone.utc)
except (KeyError, ValueError, TypeError, AttributeError, plistlib.InvalidFileException):
    fail("Signing entitlements or the provisioning profile are invalid.")
if not isinstance(app, dict) or not isinstance(entitlements, dict):
    fail("Signing entitlements are not property-list dictionaries.")
for label, values in (("Signed app", app), ("Provisioning profile", entitlements)):
    if values.get("get-task-allow", False):
        fail(f"{label} permits development debugging.")
app_id = app.get("application-identifier", "")
if not isinstance(app_id, str) or not app_id.endswith(f".{bundle_id}"):
    fail("Signed application identifier does not match the app's bundle ID.")
if entitlements.get("application-identifier") != app_id:
    fail("Provisioning profile does not match the signed application identifier.")
team = app.get("com.apple.developer.team-identifier")
if not team or team != entitlements.get("com.apple.developer.team-identifier"):
    fail("Signed app and provisioning profile have different signing teams.")
if expected_team and team != expected_team:
    fail("The signing team does not match the expected Apple Developer team.")
if expiry <= datetime.now(timezone.utc):
    fail("The provisioning profile has expired.")
if profile.get("ProvisionedDevices") or profile.get("ProvisionsAllDevices"):
    fail("Use an App Store distribution profile for a store export.")
print(f"Verified {bundle_id}: valid signature, matching team, and App Store provisioning.")
PY
