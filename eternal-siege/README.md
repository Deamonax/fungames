# Eternal Siege

Mobile-first 3D fantasy tower defense, Godot 4.4.1, GL Compatibility.

Open project.godot, F5. Tap a build pad, choose a tower, then start the wave. Tap a built tower to upgrade, specialize, change targeting or sell. Use the hero and meteor/frost abilities during waves. Two routes, twenty designed waves, two bosses, six towers with two branching specializations, relic choices, elemental reactions, three difficulties, speed/pause, local records.

The first release is one complete campaign battle, not the entire long-term game specification. Art is original procedural 3D using shared meshes and materials; Blender source generator is included separately. The game has no external runtime dependencies.

Web export is single-threaded and static-host friendly. Deploy the contents of the web artifact (including index.html and accompanying wasm/pck/js) to Netlify or GitHub Pages. On mobile use landscape. Device/browser testing is not implied by a successful export.

Godot tests: godot --headless --path . -- --test-siege

## 0.2

Wave-boundary checkpoint saves, enemy health bars, synthesized audio with mute control, improved targeting, fixed material color alpha, bounded tracer meshes, and a full-campaign bot simulation. The saved checkpoint replays the last wave from its beginning if the browser is closed mid-wave. The bot result is a balance observation, not proof of enjoyment or difficulty.

## 0.3

Added three mastery ranks after tower specialization, boss health indicators, revised late-wave difficulty and gold rewards, and a final-boss escape defeat condition. Darker cinematic lighting, procedural stone paving and textured grass. Mastery is saved in checkpoints. The campaign simulation now spends excess gold on mastery.
