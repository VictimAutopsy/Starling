# Starling • Harbor

## Atlas preview

Open the chart with View. D-pad up and down switch between six sectors. Right cycles destinations. B closes the chart. Climb above 35 m and use D-pad up to cruise along your heading. Cruise accelerates in open space and brakes near a planet. Feed each new species with Y to unlock local benefits. The six original worlds in Hearth count toward Aurora.

## Harbor 1.2 construction and walking update

For automatic updates, follow the one-time setup in UPDATES.md. Existing saves and controller mappings stay in place.

## Building on land

Press D-pad up. Choose a part and press A to preview. Walk and look with the sticks, rotate with left or right, change distance with up or down and toggle snapping with Y. Cyan means ready. Red shows why placement is blocked. Press A to build another copy at each valid location. B returns to the catalog, then B closes it.

Press D-pad right on foot or X in the catalog or preview. Cycle through pieces within 10 m with left and right. Check the framed piece and refund, then press A to dismantle it or B to cancel. Removing an essential relay part in orbit requires a second confirmation and turns Aurora off until you reconnect and transmit again.

## Steam Deck setup

1. In Desktop Mode, extract Starling-SteamDeck.tar.gz into your home folder. Keep the Starling-Harbor folder together.
2. In Steam, choose Games → Add a Non-Steam Game → Browse. Set the filter to All Files, select Play-Deck.sh and add it. Leave compatibility forcing off. This launcher runs native Linux code.
3. Select the standard **Gamepad** Steam Input layout. Switch to Gaming Mode and launch the shortcut. The Deck launcher requests 1280 × 800 fullscreen, 2× antialiasing and a refresh-matched frame cap (30 FPS at 60 Hz, 40 at 40 Hz and 45 at 90 Hz). Actual performance depends on hardware and scene.
4. If the launcher lost its executable flag during transfer, open a terminal in the extracted folder and run `chmod +x Play-Deck.sh Play.sh godot-runtime`.

**Save manually before quitting.** Press Menu, choose Save with the D-pad and confirm with A. Load and Backup save are on the same menu. Leave interiors first. The launcher uses Godot's local Starling save folder. Copy an existing Starling save to the Deck separately if you want to continue an expedition from another machine.

## Controller

| Control | On foot | Piloting | Spacewalk |
| --- | --- | --- | --- |
| Left and right sticks | Walk and look | Thrust and aim | Drift and aim |
| A / B | Jump | Rise / descend | Rise / descend |
| X | Craft rocket, then board | Exit after landing or above 18 m | Board within 6 m |
| Y | Feed wildlife or enter | Cockpit view | Enter a finished room within 5.6 m |
| RT / LT | Harvest / dig | LT aims at target | Hold RT to weld |
| LB / RB | Sprint | Boost / brake | RB brakes |
| D-pad up | Open build catalog | Cruise | Station plans |
| D-pad down | Eat fruit | Crew cabin | Eat fruit |
| D-pad left / right | Scan ore / remove part | Station / planet | Station / planet |
| View / Menu | Chart / tools | Chart / tools | Chart / tools |

Hold LB while scanning to find trees. In rooms, X interacts, Y leaves and the sticks move and turn. Use D-pad directions in menus. A confirms and B backs out. In the cargo locker, left takes and right stores. Hold LB to transfer a stack.

## First orbital station

1. Gather 6 wood, 3 clay and 6 copper to craft a rocket. Bring at least 6 extra wood and 6 extra clay for the first three rooms. Take off and climb to about 60 m. Brake with RB and exit with X.
2. Face clear space. Press D-pad up to open Station plans. Left and right select a part. Start with the airlock. A pins its blue hologram seven meters ahead. Red means the site is obstructed. B closes the planner.
3. Fly within 5.45 m of the projection and hold RT for about 3.5 seconds. The suit fits the frame, welds the hull and seals the roof. Supplies come from your pack when welding starts. You can release RT and resume. Outside, choose Menu → Recycle to select a plan or completed room within 14 m. Confirm to reclaim spent materials.
4. Press Y to enter. From the room you want to extend, press D-pad up. Pick a part with left or right and a port with up or down. Confirm with A. Turn toward the desired exit, press Y to spacewalk, then fly over and weld the addition. The pressure tunnel opens when both rooms are sealed. Walk through it with the left stick.
5. Add a greenhouse and power plant to qualify the airlock for Aurora. For a separate station, start more than 10 m from any finished room. Open the chart with View. Use Menu → Target base to find a station again.

| Room | Wood + clay | Function |
| --- | --- | --- |
| Airlock | 1 + 1 | Crew access and Aurora transmitter |
| Greenhouse | 2 + 2 | Pick two fruit on a shared 90 second timer |
| Power plant | 3 + 3 | Solar wings reduce suit drain |
| Observatory | 2 + 2 | Change navigation target |
| Junction | 1 + 1 | Extend a branch |
| Fabricator | 3 + 3 | Convert one wood and one clay to one copper |

All rooms refill life support and have four lateral ports. Press X in the greenhouse, observatory or fabricator to use its equipment. The station planner is also available from an EVA suit near a finished room. Connectors form on a six-meter grid. The older surface buildings and structures from previous saves remain separate.
