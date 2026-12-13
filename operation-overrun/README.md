# Operation Overrun | 0.5.2 — Preview and articulated asset pass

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
The game loads the generated articulated soldier groups and armored wreck when imported; otherwise it uses the procedural fallback.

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

## Version 0.2 art and validation

- Layered soldier armor, squad identification rings, and visible weapon attachments.
- Procedural asphalt, concrete barriers, scattered debris, bridge supports, shipping containers, armored wrecks, gantry signage, smoke and improved warm/cool lighting.
- Revised HUD and brighter combat effects.
- Blender pipeline now exports a beveled armored wreck, automatically used when its GLB is imported. The game has a procedural fallback for source-only checkout.
- GitHub Actions produces a graphical screenshot and downloadable source package with generated Blender/GLB assets. The preview is a staged gameplay scene, not a proof of normal gameplay balance.
- Static Blender soldier models are still not used by the articulated runtime soldiers. Full skinning, animation, textures and performance tuning are future work.

## Version 0.3

Blender now generates editable rigid-part soldier models, with separate torso and left/right leg groups attached to the existing Godot animation pivots. These are articulated object meshes, not a fully skinned skeletal rig. The visual preview is deliberately independent of Blender installation, so it captures the fallback runtime when generated assets are absent. A separate asset job tests the generated models. A separate Windows export job packages an executable that can be launched without Godot. See Actions for actual build status and artifacts.

## Version 0.4

Adjusted the lighting after inspecting the actual v0.3 screenshot, added facade details, dark animated water, a ground aiming guide, a more compact HUD, enemy hit sparks, a more accessible first recruitment lane, and formation clamping so large squads do not stack at the road edges. The Windows job now includes the generated Blender assets after their validation succeeds. The latest visual capture should be reviewed before calling this art pass complete.

## Version 0.5 — Alien Invasion

Select Recruit, Veteran, Nightmare or Apocalypse. Steer with A/D, arrow keys or drag. Auto-fire is unchanged. Arsenal crates and timed field requisitions offer choices that pause combat. Eight selectable weapon families include scatter, rocket area damage, burning, chain arcs, piercing and slowing. Red ground markers warn of imminent attacks; move out of the radius. Eight original creature silhouettes plus the siege machine, recurring bosses, armor resistance and increasing enemy pressure. Recruitment and damage stacking now have diminishing returns. Weapon selection currently applies to the whole squad. Monster models are articulated procedural meshes, not fully skinned Blender models. Visuals, difficulty and end-to-end progression require playtesting.

Combat QA: `godot --headless --path . -- --combat-test` tests large-squad casualties, recruitment scaling, weapon switching, enemy creation, freezing, and damage limits. Smoke tests alone are not proof of game balance.

## 0.5.1

Red attack warnings are now unshaded to preserve color. Simultaneous arsenal crate rewards no longer change the selected weapon while the player is choosing an upgrade. Editable Blender source goes into assets/blender_source/ (ignored by Godot), and GLB runtime models into assets/generated/. Windows builds can use procedural fallbacks if Blender generation fails; the packaged runtime has a separate startup check.

## 0.5.2 — Arsenal hotfix

Fixes the upgrade choice array type mismatch that could leave combat paused without a choice menu. Explicitly populates the typed array, binds button indices, and enters the paused choice state only after the menu is created. Regression test `--arsenal-test` shoots real arsenal crates, presses the actual upgrade buttons, checks combat resumes and exercises timed requisitions over eight cycles. Runs on source, generated-asset source, and the packaged Windows executable.
