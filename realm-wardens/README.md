# Realm Wardens — The Emerald Pass

A new mobile-first 2.5D tower-defense game built with Phaser 3.90.0. Independent of Eternal Siege and Operation Overrun. The source of both previous projects is preserved.

## Play
The deployment at https://deamonax.github.io/fungames/ is intended to publish this game. Landscape is recommended; the portrait layout also exposes controls. Choose difficulty, select a stone foundation and build. Tap a tower to upgrade, specialize, sell or change targeting. Move your Storm Mage by tapping Mage and then a destination. Strike targets a circle; Storm activates when fully charged. Pause and speed controls are available.

## Implemented
One handcrafted map with two routes, 12 waves, four towers and eight specialization branches, eight regular enemy families, two bosses, three elemental reactions, three difficulties, hero targeting and spells, random relics and wave-boundary local saves. Final-boss escape ends the battle. Art uses original layered vector illustrations rendered as Phaser sprites (not generated photographs or 3D models). The visual assets are generated at build time from editable SVG construction code.

## Build and tests
npm install
npm test
npm run build
npx playwright install --with-deps chromium webkit
npm run test:browser

Host the contents of dist/ on any static host. Phaser is vendored into the build; the game requires no CDN, backend or native executable. Checkpoints replay the last started wave from the beginning. Browser QA uses actual clicks and mobile-sized WebKit, not physical iPhone hardware. Simulation outcomes are balance observations, not proof of enjoyment.

The current scope is one complete chapter, not an entire commercial campaign.

## Classic campaign update
36 pre-approved construction sites, winding roads with a second branch, 24 waves, six towers, 12 specializations, more tactical pressure, and longer encounters. The Storm and Arcane towers offer chain attacks and armor/shield breaking. The map and tower art are original SVG illustrations. Optional zoom and drag controls help smaller screens. Old checkpoint saves are deliberately kept separate because their tower indices refer to the former map.

## Classic balance polish
Increased upgrade investment and late-game pressure, adjusted wave income, strengthened higher difficulties, and added weapon-specific impact effects and tower recoil. Local deterministic simulations won Veteran with active spells, and lost the final encounter in Nightmare and one passive Veteran run. These outcomes do not replace human playtesting.
