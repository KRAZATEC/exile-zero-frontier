# EXILE development record · 15 December 2026

## Service deck 0.4 · P02 in progress

[Play on Windows](../build/Ascent/EXILE.exe) · [Recorded expedition](../evidence/ascent/crossing.mp4) · [Tests](../evidence/ascent/README.md)

The Lost Beacon offers two paths at West Pass. The original Broken Bridge path remains open. The marked service lane includes a 0.94 m vault, two 4.8 m ladders and a catwalk over the north wing of the closed gate. Pickup opens the original ground-level return lane. This is an alternate route inside the existing mission.

The vault uses an approach, push, tuck and landing. On ladders, hands and feet alternate with the rung spacing in both directions. The camera turns toward the ladder independently of movement. Canceling traversal returns along the same swept path over time, with a physics release if an anchor vanishes or a new solid intervenes.

Haven Ascent tracks one local personal best and the five cumulative times from that run in the existing preferences file. The clock starts with movement or a jump. Medal targets of 14 and 20 seconds are provisional. The rig is procedural. Human animation review, production clips, physical device checks and later seating and rescue scenarios are outstanding.

## Haven Ascent 0.3 · Earlier P02 build

[Windows build](../build/P02/EXILE.exe) · [Recorded course](../evidence/p02/ascent.mp4) · [Staged animation review](../evidence/p02/motion.mp4) · [Checks and evidence](../evidence/p02/README.md)

This iteration adds a short optional course at the title screen. The existing expedition retains its shortcut and opening. The course teaches two marked vaults, three steps, a crouch passage and a reversible 3.3 m ladder. The summit ring ends the trial. No campaign progress is awarded.

| Work | Current implementation | Review still needed |
| --- | --- | --- |
| P02A | Input routing, saved keyboard and button mappings, fixed motor and camera rig are separate. Camera collision and gradual return are covered by a fixture. | Physical input devices and a range of aspect ratios |
| P02B | Walk, run, sprint, jump, crouch, step probes, tagged vault and ladder sweeps. Module use checks the target area, line of sight, grounded state and hand contact before committing. | Off-axis traversal and arbitrary obstacle arrangements outside the course |
| P02C | Articulated Iri with two-segment limb solvers, speed-based gait, foot contacts in the support frame, landing response, reaching, climbing and vault poses. | Full authored animation library, silhouette review and hand placement through the full ladder and vault sequence |
| P02D | Automated motor and interruption fixtures plus two full Beacon runs, timed trial, 60 fps graphical capture and a clean source boot. | Human play and animation review, device qualification and later vehicle and rescue scenarios |

The course is a separate activity so the user can reach the traversal features immediately. The player cannot vault arbitrary scenery. The staged ramp and moving deck are diagnostic fixtures. Vehicle seating belongs to the upcoming rover work. No P02 sign-off is recorded.

## First Light 0.2 · P01 iteration

[Windows executable](../build/FirstLight/EXILE.exe) · [Gameplay recording](../evidence/first_light/first_light.mp4) · [Verification](../evidence/first_light/README.md)

The original build opened directly at Haven. Its 1,096.5 m test route at 3.2 m/s took about 353 seconds. The player reported too much walking, no opening screen and no obvious character options. This revision keeps the same power-module objective and changes the introduction, the distances and the way back.

- The title presents a live view of Iri Sen. The locker previews four suit finishes. Apply saves locally and Cancel discards the preview. The settings file is `user://first_light.cfg`. It contains no mission state.
- A skippable 12.5-second camera move introduces Haven and Relay 07 with captions and two metallic taps eleven seconds apart. The longer campaign opening in the readiness review remains a proposal.
- The revised course starts at (30, 40), passes (69, 49), (93, 91) and (135, 64), then reaches the module at (167, 52). Pickup opens the direct gate at (102, 56.5) on the return. The test checks collision both before and after pickup.
- Default movement is 4.4 m/s and sprint is 6.6 m/s. The equivalent test now covers about 325 m and takes 82.80 seconds at the default pace or 61.57 seconds sprinting. That cuts the default test time by about 76%. Both versions include a short early return without the module.
- Jump, crouch and the blocked-stand check are playable. Full traversal, the production character rig, campaign missions, mission saves and the rescue are still outstanding.

The source and build hashes are in [the First Light record](../evidence/first_light/README.md). A clean source copy without the editor cache imported and started for 120 headless frames. Both Windows exports loaded the main scene on the Intel integrated GPU. Android signature verification passed. Android device testing, physical controller testing and human review of the new route are open. In particular, check whether a player can find home by the lit gate and beacon, and whether the return feels worthwhile. This remains a P01 prototype.

## Original 0.1 milestone · P00 and P01

The initial EXILE directory contained no project, repository, saves, setup scripts or history. Work started from the four design inputs in the parent directory. The design anchors are on blueprint pages 15, 36, 38 and 46. The initial asset group covers P01–P06, UI22 and UI25. The implementation covers the first playable return loop. P02 is awaiting human review. No Git commit or publication was made.

The [original route drawing](route.svg) uses the supplied east/north coordinates. East is +X and north is −Z. A 12 m disc means a 6 m radius. The ramp rises 4 m in 24 m, about 9.46 degrees. The capsule is 1.82 m high with a 0.34 m radius. The movement cap is 3.2 m/s. A run can leave the trail and cut corners. The marked route test deliberately includes an empty-handed return.

- `game/boot` composes a new session with one world, explorer, camera, mission, input router and interface.
- `game/core` validates the single module latch and completion, and collects keyboard, mouse and touch commands.
- `game/world` builds deterministic native meshes, static collision, a ringed planet, the ramp, signs, outpost, route markers and home pad. Seed 73019. The rock collision uses simplified boxes.
- `game/actors/player` contains the walking capsule, spring arm, and a temporary articulated suit. This is a procedural walk cycle. Full character rigs, traversal, vehicles, saves and subsequent expedition systems remain outside this prototype.
- `game/presentation` draws the objective, compass, touch controls and result screen, and synthesizes footsteps, ambience and relay tones. No network services or external game assets are used.
- `game/tests` holds the mission, control and integration fixtures, an isolated view probe and a license generator. Test scripts are excluded from the exported packs.

## Local inventory

Godot standard 4.7.2.stable.official.ed1daf0bf with built-in Jolt and the OpenGL Compatibility renderer. Native Windows x64, Intel UHD Graphics, OpenGL 3.3 driver 32.0.101.7088. The simpler renderer keeps the same baseline on the integrated GPU and Android. The Godot CLI is available in the project. No Godot MCP bridge was present. Blender 5.3.1 was found in `C:\Program Files\Blender Foundation\Blender 5.3`. The Blender bridge was available but unnecessary for generating the native meshes. Git 2.51.0.windows.1 is in `C:\Program Files\Git\cmd`.

The portable archives came from the [official 4.7.2 release](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable). The [lock](../tools/toolchain.lock.json) records the archive and executable digests. Two independent PowerShell sessions returned identical inventory results. See [exact paths and checksums](../evidence/inventory.txt). Relevant [Godot 4.7 command line guidance](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html) covers import, scripts and export.

Android uses the local SDK and OpenJDK under `C:\Program Files\Unity\Hub\Editor\6000.2.6f1\Editor\Data\PlaybackEngines\AndroidPlayer`. The portable Godot editor points to its `SDK` and `OpenJDK` directories. Java 17.0.9, platform tools 34.0.5, platforms 34–36, command-line tools 16.0 and NDK 27.2.12479018 were present. Stock template export selected installed build tools 34.0.0 for target 36 and logged the mismatch. No platform tools were installed system-wide. The debug key stays in the ignored portable editor directory.

## Reproduce 0.4 in PowerShell 7

```powershell
$g = (Resolve-Path .tools/godot/Godot_v4.7.2-stable_win64_console.exe).Path
pwsh -NoProfile -File tools/check.ps1
& $g --headless --path game --import
& $g --headless --path game --script res://tests/mission_test.gd
& $g --headless --path game --script res://tests/controls.gd
& $g --headless --path game --script res://tests/front_end.gd
& $g --headless --path game --fixed-fps 30 --script res://tests/run.gd
& $g --path game
```

The current build script checks the available tools, imports the game, repeats the automated tests, rebuilds the executables and records hashes. Omit `-Android` on a Windows-only build host. The graphical runs below replace the named screenshots in `evidence/ascent` and use separate movie filenames.

```powershell
pwsh -NoProfile -File tools/build.ps1 -Android
& $g --path game --windowed --disable-vsync --fixed-fps 30 --script res://tests/crossing.gd --write-movie "$PWD/evidence/ascent/crossing_review.avi" --max-physics-steps-per-frame 64 --quit-after 3600
& $g --path game --windowed --disable-vsync --fixed-fps 60 --script res://tests/ascent.gd --write-movie "$PWD/evidence/ascent/review.avi" --max-physics-steps-per-frame 64 --quit-after 2650
& $g --path game --windowed --disable-vsync --fixed-fps 60 --script "$PWD/tools/pose_review.gd" --write-movie "$PWD/evidence/ascent/pose_review.avi" --max-physics-steps-per-frame 64 --quit-after 990
```

On another Android build host, configure the SDK and Java paths in the local Godot editor first. The original Android attempt required enabling ETC2/ASTC. The initial cache access error was resolved by a self-contained editor. A test clock initially advanced simulation at an incorrect step. The runner now scales fixed tick frequency with elapsed time to preserve 1/60 s steps. The looping ambience initially outlived the test. The final session explicitly drains audio on exit and omits the ambient loop in headless mode.

## Review status

[Current results](../evidence/ascent/README.md) include controlled tests, both expedition routes and a recording of the new crossing. Synthetic touches cannot demonstrate physical touch ergonomics or safe areas on phones. No Android installation, physical audio check, mobile performance measurement, signing for distribution or release qualification has been performed.
