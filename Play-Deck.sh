#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ -f update.py ] && [ ! -e updates.off ] && command -v python3 >/dev/null; then
    timeout 45 python3 -I update.py > update.log 2>&1 || :
fi
exec ./godot-runtime --main-pack Starling.pck --fullscreen --resolution 1280x800 "$@" -- deck
