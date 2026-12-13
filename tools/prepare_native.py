"""Create an atomic native-build snapshot outside iCloud and paths with spaces.
Run from any directory: python3 tools/prepare_native.py
This prepares files only; it does not install, sign or deploy an app.
"""
from pathlib import Path
import shutil, os, sys, hashlib, json
root = Path(__file__).resolve().parents[1]
destination = Path(sys.argv[1] if len(sys.argv)>1 else '/private/tmp/playtocode-ios').resolve()
if ' ' in str(destination) or '%' in str(destination):
    raise SystemExit('Choose a destination path without spaces or percent signs for Firebase Swift packages.')
if shutil.disk_usage(destination.parent).free < 3 * 1024**3:
    raise SystemExit('Free at least 3 GB before preparing the iOS build; 8 GB is recommended. No source files changed.')
if destination == root or root in destination.parents:
    raise SystemExit('Use a separate build folder outside the source project.')
destination.mkdir(parents=True, exist_ok=True)
hashes = {}
for folder in ['lib','assets','ios','test']:
    for source in (root/folder).rglob('*'):
        if not source.is_file() or any(v in source.parts for v in ['ephemeral','Pods','xcuserdata']):
            continue
        if source.name in ['.DS_Store','Generated.xcconfig','flutter_export_environment.sh']:
            continue
        relative = source.relative_to(root)
        data = source.read_bytes()
        target = destination/relative
        target.parent.mkdir(parents=True, exist_ok=True)
        stage = target.with_name(target.name+'.stage')
        stage.write_bytes(data)
        os.replace(stage, target)
        hashes[str(relative)] = hashlib.sha256(data).hexdigest()
for name in ['pubspec.yaml','pubspec.lock','analysis_options.yaml']:
    data=(root/name).read_bytes(); (destination/name).write_bytes(data)
    hashes[name]=hashlib.sha256(data).hexdigest()
(destination/'snapshot-hashes.json').write_text(json.dumps(hashes,indent=2)+'\n')
print(f'Snapshot prepared: {destination}')
print('In that folder, run flutter pub get, then flutter build ios --simulator --debug.')
print('For a production build use real platform Firebase settings and appropriate signing.')
