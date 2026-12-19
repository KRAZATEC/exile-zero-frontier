# EXILE · Zero Frontier 0.7

Afterlight is an offline development build. See the [player guide](playing-afterlight.txt) for controls and [the recorded preview](../evidence/dawn/reel.mp4) for the new opening and field systems. The 62-second video uses staged locations and compressed transitions. It is unsuitable for estimating player completion times.

The [80-task baseline](campaign-coverage.md), [asset manifest](campaign-assets.md) and [0.6 changes](quiet-line.md) remain available. This report updates the affected areas. Test and image links resolve in the workspace. The source archive excludes binaries, evidence files, user profiles, SDKs and keys.

## What changed

| Blueprint area | Implemented work | Evidence |
| --- | --- | --- |
| P01, P02 and P17 | A 55-second skippable cockpit sequence with moving shutters, tap waveform, descent, broken fork, ramp and handoff. Replay from Campaign leaves saves alone. | [Opening](../evidence/dawn/arrival18.png) · [handoff and restart](../evidence/dawn/route.txt) |
| P03, P06 and P07 | Original beveled rover body, independent treaded wheels and transit case. Existing force and contact model. Camera obstruction check, bearing and speed dial, painted road edges, surface and flight reserve displays. | [Driving](../evidence/dawn/road.png) · [handling](../evidence/dawn/rover.txt) |
| P04, P08 and P16 | Larger contiguous ground meshes within each district, a moving 64 m scenery grid, relief, roadside settlements, graded relay roads and twenty named posts. Ground and key posts remain loaded. The scenery ring has at most 9 mobile or 25 desktop cells. | [Terrain and station checks](../evidence/dawn/frontier.txt) · [transitions](../evidence/dawn/endurance.txt) |
| P05, P10 and P14 | Echo ridge or spillway guidance, grip from actual position, early roof signal on the wet approach, light-first and warmth-first rescue paths. | [Route and order checks](../evidence/dawn/afterlight.txt) · [expedition](../evidence/dawn/expedition.txt) |
| P11–P13 and P15–P17 | Relay recordings, scanner or cable, coil choice, timing puzzles and supplies. Four Haven conversations with physical workbench changes. Both final broadcasts acknowledge Iri's role. | [Conversation](../evidence/dawn/resident.png) · [settlement](../evidence/dawn/finale.png) |
| P17–P19 | Right or left touch movement, temporary full-screen trial with 15-second revert on Windows, upgrade fixture, two Windows exports and an Android debug package. | [Touch inputs](../evidence/dawn/controls.txt) · [save transfer](../evidence/dawn/upgrade.txt) |

## Playable areas

The generated ground limits below include the boundary slopes. They measure terrain extent, not the density of authored content. Vehicle access is easiest along the paired cyan posts. The story still uses the short central roads. The side circuits are available once the relevant stop is registered.

| District | Terrain width × depth | First relay | Last relay |
| --- | --- | --- | --- |
| Haven | 320 × 240 m | Home yard | Home yard |
| Iron | 1,800 × 1,200 m | Kiln Six | Whistle stop |
| Echo | 750 × 1,080 m | East platform | The night tram |
| Deepcore | 520 × 520 m | Copper mouth | Pressure gallery |
| Flood | 800 × 650 m | Kite landing | Low tide depot |
| Frost | 1,500 × 1,000 m | Knotted flag | Last weather post |

## Verification

The field test samples all twenty approach legs at 91 positions each, drives the first Echo leg with simulated controls and uses staged arrivals for the other terminal interactions. It checks ground presence, pulse acquisition, duplicate requests, saved progress and scenery eviction. The campaign [continuation](../evidence/dawn/continuation.txt) begins at the earlier automated expedition's Echo hand-in and uses fast travel for registered stops. [State replay](../evidence/dawn/story.txt) exercises both branches. [Recovery](../evidence/dawn/recovery.txt) tests interruption, late obstruction, a loaded passenger and both endings.

Both Windows exports loaded the main scene and exited with code zero under isolated data paths. The [APK report](../evidence/dawn/android.txt) confirms Android version code 7, minimum API 24, target API 36, ARM64 and x86-64 libraries and v2/v3 signatures. The installed Android build tools were 34.0.0. No device install was performed.

The [main tour](../evidence/dawn/tour.txt) returned to title. The separate [gallery capture](../evidence/dawn/dawn.txt) ended after the mirrored touch view with two live objects reported and no final title frame. The [headless replay](../evidence/dawn/return.txt) completed that sequence and checked the title, scene, input mode and camera. The cause of the graphical interruption is unresolved. A diagnostic graphics run remains outstanding.

The 0.6 upgrade rehearsal imports the archived 0.6 project into an isolated folder, runs its own recovery fixture and loads that profile and decision checkpoint in 0.7. It saves to a separate destination and compares the five earlier files by SHA-256. Back up personal saves before switching versions. To roll back, close the game, keep the newer folder separately, restore the earlier backup and use the matching executable.

The [local benchmark](../evidence/dawn/benchmark.txt) sampled 96 frames per view at 1280 × 720 on Windows with Intel UHD graphics. Medians were 12.52–15.70 ms, with 95th percentiles of 18.80–28.80 ms. The slowest measured frame was 49.20 ms. Scene peaks reached 346 draw calls and 178.8 MiB of engine static memory. This sample cannot certify sustained 60 FPS or the target PC or phone matrix.

## Build and edit

Open **game/project.godot** in standard Godot 4.7.2 and let it import the included sources. Run **game/tests/afterlight.gd** and **game/tests/frontier.gd** as headless scripts to exercise this version. The full workspace build uses PowerShell 7, the editor and templates in **.tools**, the pinned toolchain and the configured Android SDK. Run **tools/build.ps1 -Android**, then **tools/package.ps1**. The upgrade rehearsal also needs the previous source ZIP.

The editable vehicle scene is [nacre.blend](../tools/nacre.blend). The [Blender generator](../tools/afterlight_models.py) writes three separate GLBs for the hull, wheel and cargo. The [material and sound generator](../tools/author_quiet.py) uses Python and NumPy. The generated assets are included, so neither Blender nor Python is required to play.

## Release work still open

- The campaign and optional routes can be completed locally. The original 6–10 hour player duration, 20–30 minute rescue and human comprehension targets are unverified. The circuits share mechanics. Longer, distinct quests, full multi-deck interiors and a deeper set of resident routines remain outstanding.
- Only nearby scenery streams in the large terrain areas. District swaps still rebuild the zone. Full portal transfer and navigation registration, complete authored lighting, final rig and performance passes and the complete 157-item production asset specification remain open.
- English captions, optional installed speech and synthesized music are present. Final actor performances, localization, sound mastering and independent accessibility testing remain open.
- No sustained device qualification, physical phone or controller acceptance, independent clean-machine installation, production signing, store submission, commercial clearance or external release approval is claimed. The Android APK is for development testing.
