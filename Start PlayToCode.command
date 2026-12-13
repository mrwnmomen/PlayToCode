#!/bin/zsh
cd "$(dirname "$0")" || exit 1
exec ./tools/start_local.sh
