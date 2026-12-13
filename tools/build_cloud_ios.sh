#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
sdk="${FLUTTER_BIN:-$HOME/Developer/playtocode-flutter/bin/flutter}"
if [[ ! -x "$sdk" ]]; then sdk=flutter; fi
team="$(cat .local/cloud-team)"
[[ "$team" =~ ^[A-Z0-9]{10}$ ]]
case "${1:-}" in
  "") bundle=org.playtocode.cloud.playtocode; registration=Cloud ;;
  --replace-lab) bundle=org.playtocode.lab.playtocode; registration=Lab ;;
  *) echo "Usage: $0 [--replace-lab]" >&2; exit 2 ;;
esac
target="$(mktemp -d /private/tmp/ptcloud.XXXXXX)"
echo "Building in $target"
rsync -a --exclude ephemeral --exclude xcuserdata --exclude Generated.xcconfig --exclude flutter_export_environment.sh lib assets ios pubspec.yaml pubspec.lock "$target/"
cp ".local/GoogleService-Info-$registration.plist" "$target/ios/Runner/GoogleService-Info.plist"
sed "s/CLOUD_TEAM_ID/$team/g" tools/cloud-ios.patch | (cd "$target"; patch -p1 --batch)
cd "$target"
python3 - "$bundle" <<'PY'
import json,plistlib,pathlib,sys
bundle=sys.argv[1]
project=pathlib.Path('ios/Runner.xcodeproj/project.pbxproj')
project.write_text(project.read_text().replace('org.playtocode.cloud.playtocode',bundle))
runner=pathlib.Path('ios/Runner')
c=plistlib.loads((runner/'GoogleService-Info.plist').read_bytes())
if c['BUNDLE_ID']!=bundle:raise SystemExit('Wrong bundle identifier')
p=runner/'Info.plist'
i=plistlib.loads(p.read_bytes())
i['CFBundleDisplayName']='PlayToCode Cloud'
if 'REVERSED_CLIENT_ID' in c:i['CFBundleURLTypes']=[dict(CFBundleURLSchemes=[c['REVERSED_CLIENT_ID']])]
p.write_bytes(plistlib.dumps(i))
pathlib.Path('cloud-ios.json').write_text(json.dumps(dict(USE_FIREBASE_EMULATORS=False,FIREBASE_PROJECT_ID=c['PROJECT_ID'],FIREBASE_API_KEY=c['API_KEY'],FIREBASE_APP_ID=c['GOOGLE_APP_ID'],FIREBASE_SENDER_ID=c['GCM_SENDER_ID'],FIREBASE_IOS_BUNDLE_ID=c['BUNDLE_ID'])))
PY
"$sdk" pub get
"$sdk" build ios --release --no-pub -t lib/cloud_main.dart --dart-define-from-file=cloud-ios.json
app="$target/build/ios/iphoneos/Runner.app"
[[ "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" == "$bundle" ]]
echo "$app"
