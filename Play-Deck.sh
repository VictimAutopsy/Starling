#!/bin/sh
set -eu
cd "$(dirname "$0")"
check_update() {
    if [ -e updates.off ]; then
        echo "Updates paused by updates.off"
    elif [ ! -f update.py ]; then
        echo "Missing update.py. Reinstall the launcher."
    elif ! command -v python3 >/dev/null || ! command -v timeout >/dev/null; then
        echo "Install Python 3 and GNU timeout to check for updates."
    else
        echo "Checking Starling releases..."
        timeout 45 python3 -I update.py || echo "Check failed or timed out. Starting installed version."
    fi
}
check_update > update.log 2>&1 || :
exec ./godot-runtime --main-pack Starling.pck --fullscreen --resolution 1280x800 "$@" -- deck
