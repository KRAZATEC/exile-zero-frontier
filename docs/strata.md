# EXILE · Strata 0.17

[Player guide](playing-strata.txt) · [Previous build](foothold.md)

## Play

Register the Deepcore stop, then select Breakline from Haven Dispatch. Inspect Low and Upper in the fracture survey. Front and depth projections show the proposed footprint and deposits. Each square spans half a metre. The numerical cell count and yield refer to the complete volume. The shift book offers a profile-specific detail switch with a confirmation and return to the lift.

## Excavation and saves

Both modes share the same 768 editable cells, six deposit identities and compressed generation data. Portable mode groups adjacent solid cells within each block into box colliders and uses a simpler rock shader. Sculpted mode builds irregular welded faces and matching triangle collision. The shared mask preserves cut progress across mode changes. The modes differ in local contact geometry.

A save now advances its revision and generation metadata only after the staged file validates and replaces its slot. Numbered campaign cuts require a clear ray to the correct section. They restore the old collision, inventory and objective on a failed write. Breakline validates protected margins, checks the exit and player clearance, and rejects stale work.

## Reproduce

Use Godot 4.7.2 with isolated application data. Run `--headless --path game --fixed-fps 30 --script res://tests/strata.gd` and repeat with `res://tests/breakline.gd`. The [new tests](../game/tests/strata.gd) compare all 768 cells against portable boxes after boundary edits, switch detail ten times, complete a mixed-mode passage, check a blocked emergency return and inject failed saves. The [delay fixture](../tools/late_seam.gd) holds generation for five seconds. Run it from the workspace with an absolute script path. Only one live cut is accepted per gallery.

The workspace keeps captures and test logs in evidence/strata. Build with tools/build.ps1 -Android. The upgrade rehearsal needs the retained 0.16 source archive. Package with tools/package.ps1 and check with tools/verify_strata.ps1.

## Release limits

The editable region is a bounded slab inside the mine. Freeform density edits across the whole pocket and authored precut GLB variants remain open. Both modes use procedural geometry. The campaign still needs content and pacing review, character and animation work, continuous world transitions, voice recording, mastering, localization, accessibility review and independent playtesting. The Android build uses a debug signature. Hardware performance, thermal testing, rights review and production signing remain outstanding.

