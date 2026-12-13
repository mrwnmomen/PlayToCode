#!/bin/zsh
set -e
cd "$(dirname "$0")/.."
FLUTTER_BIN="${FLUTTER_BIN:-/Users/marwan/Developer/playtocode-flutter/bin/flutter}"
if [[ ! -x "$FLUTTER_BIN" ]]; then FLUTTER_BIN="$(command -v flutter)"; fi
project_root="$PWD"
runtime_root="$(python3 tools/prepare_local_runtime.py)"
dependency_hash="$(shasum -a 256 "$runtime_root/backend/package-lock.json" | cut -d ' ' -f 1)"
installed_hash="$(cat "$runtime_root/.dependency-lock-sha256" 2>/dev/null || true)"
if [[ ! -f "$runtime_root/backend/node_modules/firebase-tools/lib/bin/firebase.js" || "$dependency_hash" != "$installed_hash" ]]; then
  (cd "$runtime_root/backend" && npm ci --no-audit --no-fund)
  echo "$dependency_hash" > "$runtime_root/.dependency-lock-sha256"
fi
python3 - <<'CACHE'
from pathlib import Path
p=Path('.dart_tool/flutter_build')
if p.is_symlink():p.resolve().mkdir(parents=True,exist_ok=True)
CACHE
if ! curl --silent --fail --max-time 2 http://127.0.0.1:5001/demo-playtocode/us-central1/api/health >/dev/null; then
  echo 'Starting Firebase emulators. Keep this window open.'
  emulator_state="$PWD/.local/emulator-state"
  mkdir -p .local
  emulator_args=(--export-on-exit "$emulator_state")
  if [[ -f "$emulator_state/firebase-export-metadata.json" ]]; then
    emulator_args+=(--import "$emulator_state")
  fi
  (cd "$runtime_root/backend" && node node_modules/firebase-tools/lib/bin/firebase.js emulators:start --project demo-playtocode --only auth,firestore,functions,hosting,storage "${emulator_args[@]}") &
  emulator_pid=$!
  trap 'kill "$emulator_pid" 2>/dev/null || true' EXIT INT TERM
  ready=false
  for attempt in {1..90}; do
    if curl --silent --fail --max-time 2 http://127.0.0.1:5001/demo-playtocode/us-central1/api/health >/dev/null; then ready=true; break; fi
    sleep 1
  done
  if [[ "$ready" != true ]]; then echo 'Emulators did not start. See the messages above.'; exit 1; fi
fi
(cd "$runtime_root/backend" && node src/seed-local.mjs)
echo 'Instructor: http://127.0.0.1:5055'
"$FLUTTER_BIN" run -d web-server --web-hostname 127.0.0.1 --web-port 8082
