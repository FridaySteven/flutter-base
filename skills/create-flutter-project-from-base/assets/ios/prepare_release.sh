#!/bin/sh
# Refresh Flutter's generated settings before a CLI or Xcode GUI archive.
set -eu

fail() {
  echo "error: iOS release preparation: $*" >&2
  exit 1
}

release_flavor="${1:-production}"
case "$release_flavor" in
  production|staging) ;;
  *) fail "Usage: sh ios/scripts/prepare_release.sh [production|staging]" ;;
esac
[ "$#" -le 1 ] || fail "Only the release flavor is accepted."

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$project_root"
[ -f "config/$release_flavor.json" ] || fail "Missing config/$release_flavor.json."
[ -f pubspec.yaml ] || fail "Run this helper from a Flutter app with pubspec.yaml."

fvm flutter build ios --config-only --release --no-codesign \
  --flavor "$release_flavor" \
  --dart-define-from-file="config/$release_flavor.json"

python3 - "$release_flavor" <<'PY'
import base64
import binascii
import json
from pathlib import Path
import re
import sys


def fail(message):
    sys.exit(f"error: iOS release preparation: {message}")


# Keep this value aligned with the app's selected iOS minimum.
required_minimum = (15, 0)
flavor = sys.argv[1]
generated_path = Path("ios/Flutter/Generated.xcconfig")
package_path = Path(
    "ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift"
)
if not generated_path.is_file() or not package_path.is_file():
    fail("Flutter did not generate its configuration and Swift package.")
generated = dict(
    line.split("=", 1) for line in generated_path.read_text().splitlines()
    if "=" in line and not line.startswith("//")
)
minimum_match = re.search(r'\.iOS\("([\d.]+)"\)', package_path.read_text())
minimum = minimum_match.group(1) if minimum_match else ""
try:
    minimum_parts = tuple(map(int, minimum.split("."))) if minimum else ()
except ValueError:
    fail("The generated Swift package has an invalid iOS minimum.")
minimum_parts += (0,) * max(0, 2 - len(minimum_parts))
if not minimum or minimum_parts < required_minimum:
    required = ".".join(map(str, required_minimum))
    fail(f"The generated Swift package must target iOS {required} or later (found: {minimum}).")
if generated.get("FLAVOR") != flavor:
    fail(f"Generated flavor does not match {flavor}.")

version_match = re.search(r"^version:\s*(\S+)", Path("pubspec.yaml").read_text(), re.M)
if not version_match:
    fail("pubspec.yaml has no version.")
version = version_match.group(1)
if f'{generated.get("FLUTTER_BUILD_NAME")}+{generated.get("FLUTTER_BUILD_NUMBER")}' != version:
    fail(f"Generated version does not match pubspec.yaml ({version}).")

try:
    defines = dict(
        base64.b64decode(item, validate=True).decode().split("=", 1)
        for item in generated.get("DART_DEFINES", "").split(",") if item
    )
except (binascii.Error, UnicodeError, ValueError):
    fail("Generated Dart defines could not be decoded.")
expected = json.loads(Path(f"config/{flavor}.json").read_text())
for key, value in expected.items():
    encoded_value = str(value).lower() if isinstance(value, bool) else str(value)
    if defines.get(key) != encoded_value:
        fail(f"Generated Dart define {key} does not match config/{flavor}.json.")

print(f"Prepared {flavor} {version} for iOS {minimum}+.")
print("Open ios/Runner.xcworkspace and choose the matching scheme to archive.")
PY
