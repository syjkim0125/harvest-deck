#!/usr/bin/env bash
# Fetch pinned pixel-art tool checkouts into game/tools/vendor/ (git-ignored). See .claude/skills/README.md.
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p vendor; cd vendor
fetch() { [ -d "$1/.git" ] || git clone -q "$2" "$1"; git -C "$1" fetch -q origin "$3" 2>/dev/null || true; git -C "$1" checkout -q "$3"; echo "$1 @ $3"; }
fetch pixelfx https://github.com/patch-gg/pixelfx 5294518ce7c72e48b6100a744596e0acf57f2826
