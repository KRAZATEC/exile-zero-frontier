# Crosswind · EXILE 0.14

[Windows package](../build/Crosswind/EXILE-0.14-Windows.zip) · [Godot project](../build/Crosswind/EXILE-0.14-Godot.zip) · [Playing guide](playing-crosswind.txt)

## Travel and recovery

A registered destination allows direct departure from eligible mission briefings. The game reuses the district and rover already loaded for the drive. A transfer checks ownership, save revision, floor slope, chassis clearance and three capsule positions. A cancelled or obstructed landing leaves the party at its starting location. A rejected checkpoint prevents relocation. The destination must pass the probes within twelve physics frames. There is also an eight-second wall-clock cutoff.

Fourteen charging bays run along the five main roads. Each includes a wind vane, an illuminated parking ring and its own short written radio entry. Park on at least three wheels and hold below 0.5 m/s for 0.65 seconds. The battery fills to 100 or 140 with the battery module. Recovery compares registered, clear bays with the normal departure or winch point. The relay circuit retains its own recovery rules. The temporary navigation marker clears on connection. Discovery and recordings persist.

## Terrain and scenery

Six compressed district meshes preserve the existing canonical seed 8061 geometry. The loader checks district, seed, generator and a SHA-256 digest of vertex positions and triangle indices. Briefing and map views can request a background load. When a request is still pending, the existing generator supplies the surface. Other seeds use generation. To regenerate the sources run the pinned Godot console with `--headless --path game --script "$PWD/tools/bake_crosswind.gd"` in PowerShell from the project root.

Each moving view uses a 5 × 5 near ring on desktop and 3 × 3 on mobile, plus separate forward and actor reservations. Lookahead uses four seconds of speed and grip-dependent braking, capped at 320 m. A cell that leaves the ring can return without rebuilding. A one-cell margin and a three-second delay limit churn. Under pressure the oldest unpinned surplus expires first. The warm pool is capped at 32 on desktop and 16 on mobile. A 128-entry in-memory event log records plan changes. Instanced vegetation and mineral clusters use seeded placement and floor probes.

## Evidence

The [test](../game/tests/crosswind.gd) compares all six baked geometries with regeneration, rejects mismatched seeds, obstructs a landing, cancels a transfer, tests a successful shuttle, probes all fourteen bays and checks both ring sizes. The rover starts directly on the first Echo pad for the charging test. Ring stress uses simulated camera positions. [Headless run](../evidence/crosswind/crosswind.txt) · [Rendered run](../evidence/crosswind/graphics_final.txt) · [Upgrade](../evidence/crosswind/upgrade.txt)

The [ten-seed check](../evidence/crosswind/masks.txt) sampled 458,070 positions in the height function along the main center lanes, relay roads and charging bays. All samples were level. This check excludes the intentionally elevated Echo ridge and does not measure suspension motion or triangle seams.

Use tools/build.ps1 with -Android for the combined export, tools/upgrade.ps1 with the retained Homeward source package for migration, then tools/package.ps1 and tools/verify_crosswind.ps1 for archive verification.

## Release status

This preview keeps district ground and road collision resident. Optional scenery streams separately. It does not yet implement a fully tiled heightfield or continuous world handoffs between every region. The headless checks do not establish thermal, frame-rate, GPU memory or mobile performance targets. The target campaign length, final asset inventory, character performance, mastered audio, localization, accessibility review, physical device tests, independent playthroughs and commercial clearance remain open. Android is debug-signed.

