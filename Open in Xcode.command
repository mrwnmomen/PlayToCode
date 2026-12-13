#!/bin/zsh
set -e
cd "$(dirname "$0")"
mkdir -p /tmp/playtocode-flutter-build-cache
if [[ ! -e .dart_tool/flutter_build ]]; then
  mkdir -p .dart_tool
  ln -s /tmp/playtocode-flutter-build-cache .dart_tool/flutter_build
fi
if [[ -x /Users/marwan/Developer/playtocode-flutter/bin/flutter ]]; then
  FLUTTER_BIN=/Users/marwan/Developer/playtocode-flutter/bin/flutter
elif [[ -x /tmp/playtocode-sdk/flutter/bin/flutter ]]; then
  FLUTTER_BIN=/tmp/playtocode-sdk/flutter/bin/flutter
else
  FLUTTER_BIN=$(command -v flutter)
fi
python3 tools/prepare_native.py /private/tmp/playtocode-ios
cd /private/tmp/playtocode-ios
"$FLUTTER_BIN" pub get
"$FLUTTER_BIN" build ios --simulator --config-only
open /private/tmp/playtocode-ios/ios/Runner.xcworkspace
