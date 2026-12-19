# EXILE · Zero Frontier 0.8

Resonance is an offline development build for Windows x64 with an Android debug package. The [player guide](playing-resonance.txt) covers controls, the opening and travel. The [41-second preview](../evidence/resonance/reel.mp4) uses staged starting positions, menu callbacks and time jumps. It does not measure playtime.

## Inside Nacre

Register a stop by arriving on a campaign trip. At Haven choose **Dispatch → Inside Nacre**. These optional interiors are a design addition. Each uses the same three-deck service structure, with alternating ramp direction, distinct machinery and a different task. The game builds the selected structure above its district and moves the player to a safe landing. Transfers are discrete. Walking from outdoors through a continuous portal remains open.

| Stop | Station | Task |
| --- | --- | --- |
| Iron Wasteland | The counterweight | Balance three lift loads with four weights |
| Echo City | Last tram exchange | Repeat visual bell sequences with low and high tones |
| Deepcore Mines | Deepcore air shaft | Operate linked vent switches across three decks |
| Flooded District | Saltwater works | Transfer water between the 8, 5 and 3 litre tanks |
| Frost Peaks | Polar observatory | Calculate bearings and turn the lens |

Solved consoles power the corresponding machinery, save a message and advance recovery to the next deck. The last one in a district grants one supply. The fifth station unlocks Iri’s dedication. Text carries the puzzle state in addition to diagrams. The bell tones are synthesized. Spoken playback uses optional installed speech. Partial inputs survive stepping away but reset on reload or leaving. Reduced motion stops the station rotors and suppresses incidental suit gestures.

## Character and controls

Eight original suit modules attach to the existing articulated joints. The shell and accents use shared player colours. The visor and face options, specialist accessories and existing gait and reach solvers remain in use. The new drone banks and pitches with flight. The [editable source](../tools/resonance.blend) contains overlapping parts at their attachment origins. Select individual objects to inspect them. [The Blender generator](../tools/resonance_models.py) exports the nine GLBs into game/resonance. The individual models are rigid pieces. A final deforming character rig, facial acting and the full authored motion inventory remain open.

A stationary, level rover can launch the drone with Q. Flight locks the parking brake and recall returns control to the seat. Inside Nacre uses the pulse binding for hints, and keeps the drone docked. Iri now responds to low air, cold, storm fronts, tool work and scans. Waiting survivors signal to the player.

## Verification scope

The [original backlog mapping](campaign-coverage.md), [asset mapping](campaign-assets.md) and [previous delta](afterlight.md) describe earlier milestones. The following checks use local test directories and the editor. They cover parts of the corresponding blueprint cases. No row implies blanket approval of the listed cases.

| Cases | Evidence and remaining limits |
| --- | --- |
| Q01–04 | [Story replay](../evidence/resonance/story.txt), [restart route](../evidence/resonance/route.txt), [contacts](../evidence/resonance/contacts.txt) and motor runs at [30](../evidence/resonance/motor_30.txt), [60](../evidence/resonance/motor_60.txt) and [120](../evidence/resonance/motor_120.txt). Human motion review remains open. |
| Q05–09 | [Braking, parking and recovery](../evidence/resonance/rover.txt), [parked launch and recall](../evidence/resonance/resonance.txt), [inspector memory and traversal](../evidence/resonance/production.txt) and [outer routes](../evidence/resonance/frontier.txt). Blocked docks and the full surface and agent matrix need further coverage. |
| Q10–14 | [Cut and escort recovery](../evidence/resonance/recovery.txt), [transitions and weather](../evidence/resonance/endurance.txt), [0.7 upgrade](../evidence/resonance/upgrade.txt) and [corrupt checkpoint tests](../evidence/resonance/faults.txt). The fault suite alters only generated files. Live disk exhaustion, crash injection, complete density editing and delayed portal handoff remain open. |
| Q15–20 | [Expedition](../evidence/resonance/expedition.txt) and [continuation](../evidence/resonance/continuation.txt) exercise movement through the story and elective objectives. [Pilot](../evidence/resonance/pilot.txt) uses direct setup. [Ending and conversation tests](../evidence/resonance/afterlight.txt) cover both decisions. ATLAS failure checks use a mock. |
| Q21–23 | [Virtual controls](../evidence/resonance/campaign_controls.txt), [graphical gallery](../evidence/resonance/gallery.txt) and [local profiling](../evidence/resonance/profile.txt). Accessibility testing with players, repeated cold starts, heat, power and the target device matrix remain open. |
| Q24–28 | See the build checks below. Clean-machine installs, physical Android and controller testing, signed distribution, independent release review and real-world restore tests remain open. |

The [station test](../game/tests/resonance.gd) supplies registered stops, then exercises the actual catalog and all 15 puzzles. It walks both ramp layouts in Iron and Echo. The other stations use direct placement. It checks a failed rhythm, upper-deck reload, one-time salvage, the final log and return to Haven. The [checkpoint test](../tools/checkpoint_faults.gd) separately checks a bit flip, nine truncations, pending writes, invalid station flags, non-contiguous progress and a future schema. The upgrade rehearsal generates a 0.7 campaign with a Quay ending, loads it under 0.8, writes separately, restores the earlier choice and commits Ridge. Five archived save file hashes stayed unchanged. Back up profiles before switching builds. Older builds do not understand these stations.

## Build and test

Open game/project.godot in standard Godot 4.7.2. The project imports the supplied GLBs. The packaged source includes tools, guides and licenses. Local evidence, build outputs, editor, signing keys, SDKs and profiles are excluded. In the prepared workspace use PowerShell 7 and run tools/build.ps1 with -Android, then tools/package.ps1. The Windows executables embed their game data. Android uses the debug preset. Use tools/upgrade.ps1 for the cross-version rehearsal with the preserved 0.7 source ZIP. Run tools/checkpoint_faults.gd headlessly with the editor pointed at game. Render tools/resonance_reel.gd at 30 FPS for the staged footage. Use tools/profile_resonance.gd separately with VSync disabled, native timing, no capture and a writable evidence/resonance directory.

## Local performance

The editor ran at 1280 × 720 on an Intel Core i5-1235U with Intel UHD Graphics using the Compatibility renderer. Seed 8061. Three passes of six scenarios each used 24 warm-up frames followed by 120 samples. This is an uncapped diagnostic without movie capture. It excludes activation intervals and uses wall time per frame. The [frame log](../evidence/resonance/frames.csv) and [setup intervals](../evidence/resonance/activation.csv) are separate. The setup interval includes scripted flight preparation in Flood.

| Sample | Median | P95 | P99 | Max | Within 17.67 ms |
| --- | --- | --- | --- | --- | --- |
| [Initial 2,160 frames](../evidence/resonance/baseline/summary.csv) | 12.05 ms | 18.02 ms | 24.85 ms | 45.89 ms | 94.07% |
| [Revised 2,160 frames](../evidence/resonance/summary.csv) | 11.16 ms | 16.40 ms | 19.64 ms | 61.65 ms | 97.22% |

The revised build hides outdoor geometry inside the sealed stations and uses two outdoor shadow cascades. Peak draws dropped from 264 to 128 in the air shaft and from 866 to 687 during Flood flight. Both changes were measured together, so the timing difference cannot be attributed to either change alone. Flood flight produced the longest individual hitch. This brief editor sample does not certify sustained 60 FPS, the 1080p desktop target, 25-minute heat tolerance or any phone. The staged video predates the rendering optimization. The final gallery uses the updated settings.

## Artifact checks

The complete headless suite ran before the rendering change. Station, recovery, campaign controls, production, relay and ending tests ran again after it. The local [debug](../evidence/resonance/EXILE-debug-launch.txt) and [release](../evidence/resonance/EXILE-launch.txt) Windows checks launch the main scene with isolated test data and quit after 100 frames. The [APK verification](../evidence/resonance/android.txt) checks the debug package signature and metadata only. The [source verification](../evidence/resonance/fresh_production.txt) uses an extracted archive with a fresh import. The [package hashes](../build/Resonance/SHA256SUMS.txt) identify the final outputs. Earlier build folders remain available. The source package excludes the local evidence files, so their links only resolve in the original workspace.

## Commercial release status

The compact campaign, shared station architecture, generated outdoor scenery and system narration do not establish the requested six-to-ten-hour production experience. Final work includes authored district density and variety, seamless streaming and navigation ownership, excavation parity, the remaining asset and motion specifications, recorded performances, localization, sound mastering, accessibility and blind pacing review. The project still needs hardware qualification, licensing clearance, production signing and release sign-off. No store delivery or support certification is claimed.

