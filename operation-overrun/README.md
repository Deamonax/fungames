# Operation Overrun | 0.1.0

A playable-source vertical slice of a squad-building 3D arcade shooter.

## Run locally

1. Install Godot 4.4 or newer (standard edition).
2. Open `operation-overrun/project.godot` in the project manager.
3. Press F6 for the main scene or F5 to run the project.
4. Choose Deploy Squad.

Controls: A/D, arrow keys, or drag horizontally with mouse/touch. Fire is automatic.
Choose a lane to shoot supplies. Recruitment crates start negative and gain value
with each hit; collect positive crates by lining up with them or max them out.
Destroy weapon crates to evolve your entire squad's weapons. Damage crates
increase attack strength. Enemies advance continuously; contact costs soldiers.
At 75 seconds a siege vehicle arrives. Defeat it to continue endless survival.
High score is saved locally.

## Art

The first slice renders procedural 3D meshes, a water shader, a coastal highway
with skyline, directional lighting, muzzle flashes, tracers, sparks, articulated
leg motion, and a custom HUD. No external assets are required. The style is
stylized military, not photorealistic. The separate Blender script generates
editable .blend and .glb props and static soldiers for the next art pass.
The game does not yet load those generated models.

With Blender installed:

```sh
blender -b -t 2 -P blender/generate_assets.py
```

The generated files are placed in assets/generated/. Import and rig them as needed.
Current audio is synthesized in code, not studio-produced.

## Validation

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . -- --smoke-test
```

The smoke test starts a mission, steers automatically and exits after four
simulation seconds with O V E R R U N _ S M O K E _ O K (without spaces).
It is a boot/simulation check, not an end-to-end gameplay or visual quality test.
Target: desktop first. Mobile drag input is present but device QA is outstanding.

## Scope of this version

Implemented in source: one battlefield, automatic fire, four weapon tiers,
recruitment, damage upgrades, enemy waves, heavy enemies, siege boss, score,
local best score, menus/pause/restart, procedural sound and effects.

Not implemented yet: fully rigged Blender assets, cinematic animations,
additional environments, campaign progression, vehicles for the player,
music, performance benchmarking, polished production textures and device QA.
Squad cap is 48 for the initial prototype; increase only after profiling.
