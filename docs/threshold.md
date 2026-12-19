# EXILE · Threshold 0.18

[Controls](playing-threshold.txt) · [Previous preview](strata.md)

## Station lifts

Registered free-travel districts now have paired lift pads. Iron Wasteland, Echo City, Flooded District and Frost Peaks connect to their Inside Nacre stations. The Deepcore lift serves both the air shaft and Breakline. The existing Haven shortcuts remain available.

A transfer keeps the exterior district, player and rover in memory. The local room kit is staged behind the lift doors. The controller waits for physics synchronization, checks floor samples and sweeps a standing capsule along the first metre of the route. It checks again before writing the destination checkpoint. Only a successful write changes control and camera. A blocked landing, failed write or eight-second timeout leaves the origin available. Pausing during preparation cancels the trip. Reduced motion replaces sliding doors with a fade.

The profile stores the rover position and yaw while inside. On reload, a body clearance check and four ground probes guard restoration. Unsafe poses fall back to the district bay. Only the active station is retained. The exterior ground stays resident and optional scenery continues to use the district streaming ring after returning.

## Verification

Run Godot 4.7.2 with isolated application data using `--headless --path game --fixed-fps 30 --script res://tests/threshold.gd`. The [test](../game/tests/threshold.gd) runs 50 crossings across five districts, including both Deepcore destinations. It checks a locked stop, pause, simulated timeout, obstruction, failed writes on both sides, archive proximity, vehicle identity, restoration of the ferry and shelters, invalid parked data and a displaced rover across an interior reload. The test places the pilot at approach points. It does not measure travel time. The graphics capture uses two round trips per district.

The [failure test](../tools/transfer_matrix.gd) sets Ridge for ascending district order and Quay for descending order. It disables staged static collision, checks the source and revision, retries using a fresh room and checks the saved ending on both sides. These are staged ending flags. The fixture does not replay either full campaign.

The bounded transition log contains epoch, state, elapsed milliseconds, global static memory and reason. The memory sample covers the process, not a per-cell allocation. The workspace keeps traces in evidence/threshold. Build with tools/build.ps1 -Android. Rehearse migration with tools/upgrade.ps1 and the retained 0.17 source archive. Run tools/package.ps1 and tools/verify_threshold.ps1 to package and verify the builds.

## Commercial scope

These lifts connect local interiors. Long-distance district changes still rebuild the destination. The controller uses local room kits and swept physics probes. Full region streaming, navigation-map synchronization, low-memory eviction and physical-device qualification remain open. Additional work includes campaign pacing, final environment and character assets, animation coverage, voice performances and audio mastering, localization, accessibility verification, independent QA, rights review and release signing. Android is a debug build.

