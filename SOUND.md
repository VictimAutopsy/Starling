# Starling • Voyage sound design

## Listening guide

Press M at any point to open the mixer. W and S choose a channel, A and D change its volume, and Space auditions a short effect. Each press cycles to the next example. M or Esc saves the mix in the Godot user directory. The five controls affect the ship, world, wildlife, actions and cabin. The master limiter sits after those channels. Cave reverb returns through Actions.

The easiest comparison is a launch from Pippin. Board with E and hold Space. Listen for the hatch, rising power, ignition and the turbulence passing over the hull. Above 35 m, face a clear stretch of space. Accelerate with W and Shift, switch between cockpit and exterior with Z, release the controls and engage J. L takes you into the cabin. X brakes, then L returns you to the helm. Press E above 18 m for a spacewalk. The suit and maneuvering jets take over.

## Research and implementation

- In [Bethesda’s Starfield audio interview](https://www.asoundeffect.com/starfield-game-audio/), designers discuss the character of individual engines, the transitions into and out of boost, and room-specific rattles and ventilation. Starling uses a combustion layer, a filtered hull transmission, reactor idle, a variable-speed drive, atmospheric wind and a booster layer. Separate short effects mark startup, launch, brake, landing, hatch movement and pressure release. Twin boosters change the boost texture. Ship sounds in space are a stylized pilot perspective. The cabin attenuates the engine and adds fans and structural rattles.
- [Paul Weir on No Man’s Sky](https://www.asoundeffect.com/no-mans-sky-sound-procedural-audio/) distinguishes reactive synthesis from arranged variations. For Starling, each animal has a synthesized vocal contour, syllable density and vibrato, rendered offline with a separate feeding response. Godot selects the caller, positions it in 3D, varies playback speed and animates the head. The position is sampled at the start of each short call.
- [Ross Tregenza’s footstep tutorial outline](https://www.asoundeffect.com/game-audio-footstep-sound-effects-tutorial/) identifies material tagging, tuning and layering as separate implementation steps. Here material selection comes from the current world, dig depth, standing module or interior. Twelve contact families each have three variants. Consecutive steps avoid repeating the same variant. The suit rustle is a separate layer.

## Palette

| Planet | Ground | Local plants | Wildlife voice | Ore |
| --- | --- | --- | --- | --- |
| Pippin | Leafy grass | Soft leaf flutter | Pufftail double whoop | Copper knock |
| Sorbet | Loose sand | Dry fans | Sunskip rapid descending chirps | Cobalt ping |
| Cirrus | Snow | Ice crackle | Snowbell sustained rounded coo | Frost tinkle |
| Lyric | Moss | Rounded cap pops | Moonwing rising trills | Prism chime |
| Ember | Ash | Vent sputter | Cinderhorn low rasp | Titanium clang |
| Tide | Coral | Glassy branches | Tidefin rippling whistle | Opal shimmer |

Each planet also has a separate ambient loop, tree strike, plant brush, mineral hit and fracture. The six other contact families are exposed soil, bark, stone, station metal, habitat rubber and ship plating. A low level warning, fruit, construction, the scanner, the workbench and the relay have their own feedback. Handling sounds distinguish paint, glass and control panels. Audible identities belong to physical materials and events. Color variations and the albedo, normal and roughness maps of a single surface share that surface's sound.

## Rebuild and verification

The four original source recordings in tools are the rocket, reactor, hatch and shoes. They were created with Sound. The effects bank uses original synthesis, filtering, envelopes, crossfades and edited sections of those recordings. No sounds were extracted from other games. The Python build tools need NumPy and SciPy. The packaged game needs neither.

1. Run `python tools/design.py` to regenerate the WAV bank and `python tools/audit.py` to check file uniqueness and surface, ore and creature coverage. This also renders a comparison reel in /tmp, with four seconds per world in table order.
2. Run `godot --headless --import` to prepare the resources.
3. Run `godot --headless --max-fps 60 --script res://tools/listen.gd` to record a scripted sequence through the Godot master bus into /tmp/voyage-mix.wav. The route uses test supplies and simulated controls. Timing and pitch vary slightly between takes.

The supplied gameplay recording captures the engine mix. The separate six-world comparison is a studio arrangement of the individual assets. Neither file is a background track in the game.
