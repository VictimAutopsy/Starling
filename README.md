# Starling • Harbor

Explore 36 worlds across the Clover and Violet galaxies. Start on Pippin, build a rocket and survey the original six Hearth worlds to power the Aurora relay. The other 30 destinations are optional. Each has a fixed seed, a native species, a geode and resources compatible with the original crafting recipes. See [design research](DESIGN.md) for the survival and RPG references behind this update.

## Download for Steam Deck

[Full game](https://github.com/VictimAutopsy/Starling/releases/latest/download/Starling-SteamDeck.tar.gz) · [Launcher update for existing players](https://github.com/VictimAutopsy/Starling/releases/latest/download/Deck-updater.tar.gz)

Extract in Desktop Mode. Launch Play-Deck.sh to check for new versions automatically. No sign-in is required. See [installation and recovery](UPDATES.md).

## Start

- **Steam Deck** — Follow [the Deck setup and station guide](DECK.md). Launch Play-Deck.sh using the standard Gamepad controller layout.

- **Linux x86-64 bundle** — Extract the archive into a folder, open a terminal there, and run `./Play.sh`. If your extractor removed permissions, run `chmod +x Play.sh godot-runtime` first. The bundle includes the full Godot 4.7.2 Linux binary, a game pack and license notices. A desktop with OpenGL 3.3 support is required.
- **Source** — Import `project.godot` into Godot 4.7.2, wait for texture import, and press F6 with main.tscn open or F5 from the editor. The game constructs the scene at runtime. No add-ons required. From a terminal in the source folder, run `godot --headless --import` once and then `godot`.

## Sunrise • visual update

To see the instruments, board with E and press Z. The left dial tracks speed up to 200 m/s. The right dial shows terrain clearance up to 180 m. The digital speed display and flight HUD continue above those limits. The colored cockpit switches are decorative. Use the keyboard to control the ship. Press L to walk to the cargo locker, navigation display, bunk and fabricator.

The rocket now has a turned hull, inset windows, a recessed engine and animated exhaust. The cockpit, deck, habitat and cabin use rounded housings, lit controls and new signage. Nunito is included under the SIL Open Font License in OFL.txt in the Linux bundle and visual/OFL.txt in the source.

Terrain, rock, bark, fabric, painted panels and alloy have separate color, normal and roughness maps. The renderer uses four-sample antialiasing, cascaded sun shadows and a screen pass for glow and color. Harbor expands the viewport for 16∶10 displays. A hardware OpenGL driver is recommended.

The chase camera checks the ground between the focal point and the lens. Objects that would block the view can temporarily disappear. Intersections are still possible when flying directly through structures or placing modules close to other objects. These visibility adjustments do not implement rigid-body collisions.

## Voyage • crew cabin and audio

M opens the audio mixer. Select one of five channels with W or S. Change its level with A or D and press Space to audition examples. M or Esc saves the settings. See [the sound design guide](SOUND.md) for the recordings, material palettes and references.

### Leave the pilot seat

Board with E. L switches between the helm and the walkable cabin while landed or in flight. At the helm, Z still alternates between cockpit and exterior views. Press L from anywhere in the cabin to return to the helm.

To travel while walking around, climb above 35 m, point the ship in a clear direction and press J before L. Cruise holds the heading you chose. It does not steer toward a selected marker. Cruise starts at 52 m/s or 76 m/s with twin boosters and accelerates as you clear nearby planets and stations. The Aurora engine bonus still applies. Cruise brakes before an approaching planet or station. Press X to stop from either view. Manual movement at the helm also cancels cruise. Without cruise, stepping into the cabin stops the ship.

### Use the cabin

Face the front windshield. The locker is on the left near the front, with the fabricator behind it. The navigation display and bunk are on the right. Walk toward a station until its action appears. Use E to interact or close its panel. The cabin windows show the live world.

- **Locker** — W and S select a material. D stows one unit, A takes one back. Hold Shift for a stack. The locker protects 24 units from rescue losses. Stored goods must be withdrawn for ordinary builds and workshop purchases.
- **Fabricator** — W and S select an upgrade. Space installs it using the locker first and the pack second. Jump jets cost three Copper and three Cobalt and give one extra Space jump per airtime. A power pick costs three Frost and three Prism and reduces the tool cycle from 0.51 to 0.39 seconds. Three Titanium and three Opal expand cargo capacity to 72.
- **Navigation display** — E cycles destinations. Changing the selected planet keeps the original cruise heading.
- **Bunk** — E restores missing life in exchange for one fruit.

F5 saves from the cabin. Return to the helm before F8 or F9. Loading starts at the controls with cruise off. The locker and installed equipment are saved. Older expeditions start with an empty locker.

## Wilds field guide

A good first outing starts beside the orange Pufftails on Pippin. Keep one fruit in reserve for yourself.

| Action | Control | Result |
| --- | --- | --- |
| Feed a nearby creature | N within 4.6 m on foot | Spend one fruit to record the species and equip its ship markings. Each species needs feeding once. |
| Select markings | C at the rocket, then 7 | Cycle recorded species and the plain hull. Colors and fins remain independently adjustable. |
| Open a geode | Hold right mouse for three strikes without moving, then Z near the pit | Descend into the planet's mineral passage. |
| Wake a Lantern Bloom | Mine all three clusters with E or gamepad X | Follow the glowing roots to the end of the tunnel. Stand near the open flower to restore life. Each planet remembers its bloom. |
| Explore underground | WASD and mouse | Follow the winding passage. The small glowing caps mark the edges of the path. |
| Collect a deposit | E within 2.8 m of a large cluster | Gain four local ore, or six with Rich geodes. Hearth worlds register an Aurora sample. Each planet has three finite clusters. |
| Surface | Z anywhere underground | Return to the entry point. Life drains underground. Q eats fruit. |
| Fly from the pilot seat | Z while piloting | Toggle the first-person cockpit and exterior chase camera. Both use the same manual flight controls. |
| Enter a habitat | Z within 4.5 m, on foot or during a spacewalk | Walk around, look through the windows and restore 15 life per second. |
| Harvest hydroponics | E inside a habitat | Pick two fruit. The shared crop regrows in 55 seconds of active play. |
| Leave the habitat | Z | Return to the surface or spacewalk. |

Exit a geode or habitat before saving, building or opening the chart. A nearby habitat takes priority over a geode entrance. The I screen tracks the species count and current region. The workshop displays the selected marking. Older saves retain recorded wildlife. The game translates old station groups together to preserve connections. Check ground clearances after migrating a save.

## Atlas and field guide

Press I. Up and down change sector, left and right select a world. On a gamepad press View, use D-pad up/down to change sector and right to cycle worlds. The chart shows travel distance, diameter and the selected animal’s benefits. Rise above 35 m, aim with F and engage cruise with J when the path is clear. If your destination is below the horizon, fly around your current planet first.

Feed an animal once with N or gamepad Y. Its benefits apply on its home world and persist after departure. Ship markings can be worn anywhere.

| Hearth world | Diameter | Wildlife | Local benefit |
| --- | ---: | --- | --- |
| Pippin | 198 m | Pufftail, orchard hopper | Two fruit per tree |
| Sorbet | 146 m | Sunskip, long-legged runner | Sprint at 9.5 m/s |
| Cirrus | 286 m | Snowbell, six-legged grazer | 35% less surface suit drain |
| Lyric | 204 m | Moonwing, four-winged pollinator | Higher jumps |
| Ember | 248 m | Cinderhorn, plated grazer | Four ore per surface deposit |
| Tide | 192 m | Tidefin, ribbon ray | Crops mature twice as fast |

Each outer sector adds a second adaptation to the six families. Fan species in Lantern yield an extra wood per tree. Spire species in Shoals double clay. Crest species in Veil halve cave drain. Quill species in Crown improve fruit from 35 to 55 life. Lantern species in Drift increase geode yields from four to six.

Run `godot --headless -s tools/atlas_test.gd` after importing to exercise travel, wildlife, streaming and save recovery. The flight timings use simulated game time. Detailed surfaces generate synchronously on approach and can cause a brief pause.

## First flight

1. Move with WASD. Turn with the mouse. Shift sprints and Space jumps. Approach a resource until a label appears. Hold the left mouse button for three strikes. Chop two trees and mine two orange deposits to collect six wood and six copper. Hold right mouse to dig three clay from the ground ahead.
   Press V to scan for ore or Shift + V for trees. The marker lasts 12 seconds.
2. Face a clearing and press R to build the rocket. Press C nearby to open the workshop. Keys 1 and 2 cycle six hull and trim colors independently. Key 3 swaps the fins. Changes apply immediately. Close with C.
3. Press E within six meters to board. Hold Space to rise clear of the trees. Keep rising until the sky darkens. Aim with the mouse and use W to fly. S reverses, A and D strafe, Ctrl descends, Shift boosts and X brakes. Release movement keys to slow down. Space and Ctrl move along the local vertical near the surface and the pilot's vertical in space.
4. Open I for the cargo and star chart. Tab cycles destinations. Close I, steer toward the marker, or hold F to face the selection while you provide thrust. F does not avoid obstacles. Fly clear of your current world before turning toward a destination behind it.
5. Aim for the planet and throttle forward. Speed limits drop near the surface. Contact sets the ship upright. Press E to disembark. Each world has its own ore.
6. F5 manually saves your expedition. F9 loads the current save. F8 restores the previous valid slot after a second save. There is no autosave. The chart and field guide pause survival and movement. H shows controls. Esc closes overlays or pauses and releases the mouse.

## Workshop

Press C while aboard or near the rocket. Each upgrade consumes three of both listed ores. Numbers in the workshop show your current supply.

| Key | Upgrade | Materials | Effect |
| --- | --- | --- | --- |
| 4 | Twin boosters | Cobalt from Sorbet and Frost from Cirrus | Adds side engines and raises maximum boost from 125 to 208 m/s |
| 5 | Rebreather | Prism from Lyric and Titanium from Ember | Halves life drain |
| 6 | Med bay | Opal from Tide and Copper from Pippin | Restores five life per second aboard |

## Survival and construction

Chopping trees also supplies fruit. Q eats one to restore 35 life. Life drains faster away from home. Boarding stops drain. Running out triggers rescue to the rocket or the original landing site and costs half your wood, clay and ore, rounded up.

Carry extra wood and clay before leaving a planet. Brake above 18 m and press E to begin a spacewalk. WASD, Space and Ctrl move the suit. Approach the rocket and press E to return. Press B on foot to browse parts.

| Key | Module | Wood + clay | Use |
| --- | --- | --- | --- |
| 1 | Deck | 1 + 1 | Start a platform |
| 2 | Habitat | 2 + 2 | Restores life within seven meters |
| 3 | Solar array | 3 + 3 | Reduces life drain by 28% per array |
| 4 | Lantern | 1 + 1 | Light a path |
| 5 | Canopy | 2 + 2 | Cover a walkway |
| 6 | Planter | 2 + 2 | Press E nearby for fruit on the shared harvest timer |

Click a card or select with the arrows and press Enter. Walk and turn to aim. Left and right rotate, up and down change reach and F toggles snapping. Click or press Enter to place a cyan preview. Esc returns to the catalog.

Y opens removal mode. Cycle with left and right, check the selected part and refund, then press Enter to remove or Esc to cancel. Range is 10 m on land and 14 m during a spacewalk. Disconnecting Aurora requires a second confirmation. Reconnect the station and transmit again to restore power.

### Orbital construction

Press B during a spacewalk to open plans. Use left and right to pick a part and up and down to change ports. Press Enter to pin the hologram. Esc cancels the preview. Fly within 5.45 m and hold the left mouse button to weld. Press Z to enter any completed room, B to extend it, E to operate its equipment and Z again to go outside. Outside, Y selects a projection or room for removal. Only committed materials are returned. G cycles station targets. See [room costs and functions](DECK.md). Old orbital platforms remain usable as independent sites.

## The Aurora expedition

1. Finish mining one deposit on each world. Check I for Sampled status. The log survives spending ore and losing supplies during rescue. Older saves infer discoveries from existing cargo, the rocket and fitted upgrades.
2. Take six wood and six clay into orbit. Above 18 m, press X and E to brake and exit. Leave some extra height so every part is above 18 m.
3. Weld an airlock and connect a greenhouse and power plant. You can do this before completing the survey.
4. Press T while spacewalking within six meters of the connected airlock after surveying all six planets. On a controller use Menu → Transmit. Aurora lights up and restores your life.
5. Press P aboard to switch between half life drain and 40% more speed in deep space. The speed benefit ramps in from 40 to 100 meters altitude. Only one Aurora benefit runs at a time. Workshop upgrades still apply.

## Scope

The two spiral galaxies are compressed for short manual journeys. All 36 planets share one scene. The six Hearth planets load at startup. The others use distant spheres and generate detailed terrain on approach. There are no travel loading screens. Digging deforms the surface. A deep pit connects to one generated geode per world with a direct camera transition. These passages have fixed paths and cannot be excavated freely. Trees and ores are finite. Plants and wildlife territories have fixed locations on each world. Distant details still fade or cull. Individual animals are not persistently simulated. Habitats have walkable interiors with a shared harvest timer. Flight uses assisted braking and touchdown, with simplified collision against terrain. Spacewalks use free movement. New orbital room hulls use approximate collision checks. Tubes, foliage, rings and older modules can still intersect the spacecraft. The cabin uses a scaled interior with a seated pilot view and a separate walking view. There is no orbital simulation or combat. Software rendering can be slow.

## Research and design

- [Pixar's Luca production notes](https://www.pixar.com/luca) describe heightened summer color from a child's viewpoint. The green home world uses cool mint foliage, bright fruit and warm copper against a clear sky.
- [Pixar's WALL·E production notes](https://www.pixar.com/wall-e) discuss shape and purpose in spaceship design, environmental storytelling and lighting. The original rocket uses a rounded pressure vessel, portholes, contrasting fins and visible booster pods. The explorer has a large helmet and a small articulated body to make movement readable at camera distance.
- [Animation Mentor on anticipation](https://www.animationmentor.com/blog/anticipation-the-12-basic-principles-of-animation/) informed the windup before a tool strike and the delay between input and impact. Hits produce chips, recoil and a final fall or collapse.
- [Astroneer's official gameplay overview](https://astroneer.space/) informed the relationship between collecting, terrain shaping and building. Starling connects exploration to paired ore recipes and a manually controlled takeoff.
- [Godot's StandardMaterial3D documentation](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html) informed the roughness, metallic and normal settings. The included procedural PBR maps use separate albedo, roughness and tangent-space normal images for foliage/terrain, bark and painted surfaces. The optional textures.py generator uses Python, NumPy and Pillow. No film or game assets are included.

## Verification

After import, run `godot --headless --quit-after 12 -- test` or `./Play.sh --headless --quit-after 12 -- test` in the Linux bundle. Look for CHECKS COMPLETE and no script errors. This deterministic smoke test calls gameplay methods, simulates lift and aiming input, and supplies extra test inventory for upgrades and orbital building. It checks harvesting, digging, crafting, workshop purchases, launch, EVA placement, two landings, save/restore and rescue. It uses a separate checks.save file. The rendered variant uses `-- shots` instead of `-- test` and writes three PNGs under /tmp on Linux.

Run a second test with `godot --headless --quit-after 18 -- relay test` to check the six sample records, station construction, recycling, activation and backup recovery. It simulates resource interactions and supplies building materials. The test does not manually fly all six routes. Use `godot --headless --script benchmark.gd` to time 16 terrain edits without rendering.

For the Wilds checks use `godot --headless --quit-after 25 -- wild test` or `./Play.sh --headless --quit-after 25 -- wild test`. This visits six test locations, feeds each species, enters each cave and collects ore. It also checks the habitat crop, seat camera, launch, and save restoration. Test locations and materials are set directly for coverage. The Linux screenshot run uses `-- wild shots` with a graphical display.

The Voyage suite runs with `godot --headless --quit-after 25 -- test voyage` or `./Play.sh --headless --quit-after 25 -- test voyage`. It covers heading lock, automatic braking, cabin interactions, protected cargo, upgrades, persistence and audio resource lookup.

The Sunrise camera suite runs from the source with `godot --headless --quit-after 10 --script res://tools/visual_checks.gd`. It checks 864 ground camera poses and 80 cockpit and chase views. For nine staged gameplay screenshots, run `godot --audio-driver Dummy --resolution 1280x720 --script res://tools/gallery.gd` in a Linux graphical session. It writes PNGs to /tmp. The gallery sets up inventory and locations directly and uses the in-game camera and HUD.

Run `godot --headless --quit-after 10 --script res://tools/port_test.gd` to exercise the Harbor planner, gamepad button routing, assembly, traversal, recycling and persistence. The test uses simulated input, staged positions and supplied resources. It directly places four of the six rooms for the gallery.

See [automatic updates](UPDATES.md) for Steam Deck setup and rollback.
