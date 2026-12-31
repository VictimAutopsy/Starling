#!/usr/bin/env bash
# Include only files required for the installed game.
set -euo pipefail
out=$(realpath "${1:?directory containing verified pack}")
runtime=$(realpath "${2:?Godot 4.7.2 runtime}")
(cd "$out" && sha256sum -c Starling.pck.sha256)
echo "8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e  $runtime" | sha256sum -c -
game="$out/Starling-Harbor"
mkdir "$game"
install -m755 "$runtime" "$game/godot-runtime"
install -m755 Play.sh Play-Deck.sh "$game/"
install -m644 "$out/Starling.pck" update.py UPDATES.md Godot-LICENSE.txt visual/OFL.txt DECK.md "$game/"
tar -C "$game" -czf "$out/Deck-updater.tar.gz" Play.sh Play-Deck.sh update.py UPDATES.md
tar -C "$out" -czf "$out/Starling-SteamDeck.tar.gz" Starling-Harbor
(cd "$out" && sha256sum *.tar.gz > Downloads.sha256)
