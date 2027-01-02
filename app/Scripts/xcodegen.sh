#!/bin/bash
# Generates app/Atlas.xcodeproj with a pinned XcodeGen release. Homebrew no longer has a
# ready-built Intel package, so `brew install` compiles it on the build machines.
set -euo pipefail
version=2.49.1
sha256=""
dir="${RUNNER_TEMP:-/tmp}/xcodegen-$version"
curl -sSfL --retry 3 --connect-timeout 20 --max-time 300 -o "$dir.zip" \
  "https://github.com/yonaskolb/XcodeGen/releases/download/$version/xcodegen.zip"
actual=$(shasum -a 256 "$dir.zip" | cut -d' ' -f1)
echo "::notice::XcodeGen $version checksum $actual"
if [ -n "$sha256" ] && [ "$actual" != "$sha256" ]; then echo "::error::XcodeGen checksum mismatch"; exit 1; fi
unzip -q -o "$dir.zip" -d "$dir"
"$dir/xcodegen/bin/xcodegen" --spec app/project.yml
