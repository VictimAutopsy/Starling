# Starling on Steam Deck

## Existing game

Save and quit. In Desktop Mode, extract **Deck-updater.tar.gz** into the folder containing Play-Deck.sh, godot-runtime and Starling.pck. Allow replacement of Play.sh, Play-Deck.sh and update.py. Keep your Steam shortcut. If necessary, use Dolphin → Properties → Permissions → Is executable on Play-Deck.sh.

## First install

Extract **Starling-SteamDeck.tar.gz** in Desktop Mode. Open Steam → Add a Non-Steam Game → Browse and select Play-Deck.sh inside Starling-Harbor. Use the Gamepad layout and leave Proton off.

## Automatic updates

Both Play.sh and Play-Deck.sh check for a new public pack on launch. No setup command, account or token is required. If you used the previous private updater, revoke its token in GitHub settings and remove ~/.config/starling/updates.token. This version never reads it.

The launcher uses Python 3.9+ and GNU timeout, and continues offline if the check fails. It verifies the GitHub SHA-256 digest, size and Godot 4.7.2 header before replacing the pack. Check update.log for the result. Saves are stored separately. Updates to the engine or launcher require a new download.

To pause checks, create an empty file named updates.off in the game folder. Delete it to resume. Launch through either script. Starting godot-runtime directly bypasses updates. To roll back, close the game and run `python3 update.py --rollback` from the game folder. This restores the previous pack and pauses updates. Back up your saves before loading them in an older build.
