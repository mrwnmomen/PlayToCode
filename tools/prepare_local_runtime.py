"""Prepare a coherent local-service snapshot outside iCloud, preserving a verified cached snapshot."""
from pathlib import Path
import os, hashlib, json, sys
root = Path(__file__).resolve().parents[1]
destination = Path(os.environ.get('PLAYTOCODE_RUNTIME_DIR', str(Path.home()/'Developer/PlayToCodeLocalRuntime'))).resolve()
if destination == root or root in destination.parents:
    raise SystemExit('PLAYTOCODE_RUNTIME_DIR must be outside the source project.')
destination.mkdir(parents=True,exist_ok=True)
manifest = destination/'source-hashes.json'
files=[Path(n)for n in ['firebase.json','.firebaserc','firestore.rules','firestore.indexes.json','storage.rules','backend/package.json','backend/package-lock.json']]
for folder in ['backend/src','backend/content','instructor']:
    files += [p.relative_to(root) for p in (root/folder).rglob('*') if p.is_file()]
# Read the whole snapshot before modifying the runtime, avoiding a mixture of versions.
try:
    data_by_name={str(name):(root/name).read_bytes() for name in files}
except OSError as error:
    if not manifest.exists():
        raise SystemExit('Source files are unavailable in iCloud. Download this project locally and retry.') from error
    expected=json.loads(manifest.read_text())
    for name,digest in expected.items():
        p=destination/name
        if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest()!=digest:
            raise SystemExit('Cached runtime is incomplete. Download this project locally and retry.') from error
    print('Some source files are unavailable in iCloud; using the last complete saved runtime. New edits are not synchronized.',file=sys.stderr)
    print(destination)
    raise SystemExit(0)
hashes={}
for name,data in data_by_name.items():
    target=destination/name;target.parent.mkdir(parents=True,exist_ok=True)
    stage=target.with_name(target.name+'.stage');stage.write_bytes(data);os.replace(stage,target)
    hashes[name]=hashlib.sha256(data).hexdigest()
manifest.write_text(json.dumps(hashes,indent=2)+'\n')
print(destination)
