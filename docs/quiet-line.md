# EXILE · Zero Frontier 0.6

Quiet Line is a playable offline development build. Start with [the player guide](playing-quiet-line.txt). In the workspace, [the capture](../evidence/quiet/reel.mp4) shows 1,255 frames at 30 fps, with staged jumps between locations. Capture length says nothing about story duration.

## Scope and evidence

The [80-task baseline](campaign-coverage.md) and [157-asset crosswalk](campaign-assets.md) identify the supplied requirements. The changes here supersede the corresponding 0.5 descriptions. A local test demonstrates the named behavior only. The original blueprint, workbooks and review are unchanged. The evidence links resolve in the full workspace. The source archive contains the runtime inputs and tests, with captures and binaries distributed separately.

| Area | 0.6 implementation | Remaining work |
| --- | --- | --- |
| P00–P03 | Title, three profiles, first relay shuttle, field movement, vehicle and drone. The suit mirror now previews a callsign, four face presets, four hairstyles and helmet use in Haven. | Final character mesh, complete animation and device handling passes. |
| P04–P08 | Faceted rock formations, viaducts, animated water, five tiled surface sets, wet shading, colored iris, audible patrol cues and visual and hearing checks. Last known position drives investigation and search. | Larger regional terrain, navigation comparisons, more effect tiers, authored probes and color calibration. |
| P09 | A worker samples the Deepcore wall envelope across a 24 × 16 × 24 m area. Three fixed plugs each contain 36 half-metre cells behind a common collider. Committed facts drive reconstruction. Rejected cuts preserve power and suppress yields. | The playable implementation uses the blueprint’s portable volume approach. It has no arbitrary brush editing, per-block density deltas or continuous cave remeshing. |
| P10 | Clearance grid, route refresh after edits, swept flight return graph, dock, wired fallback and boarded passenger state. | Full navmesh and aircraft graph authoring, additional obstacle traces and boarding performances. |
| P11–P13 | New salvage crate at every district archive, matching supplies for modules, optional tool wear, protected stock, patch from Pack, repeatable freight income and saved local weather phases. | More detailed hazard presentation, storm audio and scanner timing, persistent dressing and economy tuning with players. |
| P14–P16 | Twelve main missions, six side calls and freight. Patrol signal, ferry and lookout rewards. Interactive pulse comparison in Paper Mountain. Ridge and Quay display separate network forecasts. Offline ATLAS remains deterministic. | Independent slice playtests, full-scale streamed regions and the 6–10 hour duration target remain open. No hosted dialogue service is enabled. |
| P17 | Five synchronized 24-second music loops, 16 foley clips, eight adjustable buses, night mix, English captions, optional system speech and scalable campaign text. | Studio voice performances, final mix, localization, large-type review across every screen and physical assistive input testing. |
| P18–P19 | Local rendering, restart and packaging checks. | Device thermals and memory, independent installations, upgrade testing, commercial asset and license clearance, release signing, store preparation and external acceptance. |

## Reproduction

Open **game/project.godot** with Godot 4.7.2 standard. Import assets before using a test script. For a quick check use `godot --headless --path game --fixed-fps 60 --script res://tests/production.gd`. A complete run ends with `PRODUCTION DONE 0`. Tests use separate profiles. Use a separate OS data directory for automated runs.

The Windows PowerShell 7 build uses the pinned local tools described by **tools/toolchain.lock.json**. With those and the Android SDK configured, run `./tools/build.ps1 -Android` then `./tools/package.ps1`. The editor, templates, SDK and signing keys are excluded from the source archive. The optional authoring utility **tools/author_quiet.py** uses Python with NumPy. The generated PNGs, WAVs and import settings are included.

## Test coverage

- [Expedition](../evidence/quiet/expedition.txt) uses automated movement and driving through Echo. [Continuation](../evidence/quiet/continuation.txt) resumes that save and uses the remaining routes including fast travel. [Pilot](../evidence/quiet/pilot.txt) stages positions. [Story](../evidence/quiet/story.txt) replays state and receipts.
- [Recovery](../evidence/quiet/recovery.txt) covers interruption, a deliberately late collider, ten passage reloads, boarding, duplicate intake and both settlements. [Production](../evidence/quiet/production.txt) covers JSON migration, regional clocks, search memory, cleared routes, audio length, textures, cosmetics, five caches, eight upgrades, patching and reserved stock.
- [Graphics tour](../evidence/quiet/tour_final.txt) covers the six districts, settings, suit preview, 200% campaign text and both forecasts. [Performance](../evidence/quiet/benchmark_final.txt) sampled 96 frames per view on one Intel UHD Windows host at 1280 × 720. The medians ranged from 11.46 to 15.93 ms. The 95th percentile in the Flooded District reached 47.18 ms. These samples do not establish target-device performance.
- [OpenGL](../evidence/quiet/gl_compatibility-neutral.png) and [Vulkan Mobile](../evidence/quiet/mobile-neutral.png) are Windows captures of the same five untinted swatches. Additional low and grazing light views are in the same folder. The Vulkan rendering is brighter on ceramic and frost. The game defaults to Compatibility. These comparisons do not establish Android performance or visual parity.
- The APK is a debug build. No physical Android installation, real controller session, human playtime measurement or voice quality review is represented by these checks.

## Install, update and recovery

Windows debug and release executables loaded the exported main scene and exited normally in an isolated data directory. The [Android report](../evidence/quiet/android.txt) records a debug signature with v2 and v3 verification, version 6, minimum API 24, target API 36 and arm64-v8a plus x86_64 libraries. The SDK supplied build tools 34.0.0 for packaging.

The [upgrade test](../evidence/quiet/upgrade.txt) starts from the archived 0.5 source and runs its recovery fixture. It imports the finished Quay profile and pre-choice checkpoint into 0.6, checks the resident and sample, writes a new appearance to a separate profile and finishes Ridge. All five old files matched their prior hashes. Run **tools/upgrade.ps1** in the full workspace to repeat it. This rehearsal uses generated profiles. It does not exercise an Android package upgrade.

For a personal save, close EXILE and copy the complete Windows save directory shown in the player guide before switching versions. Keep that backup separate. If you need to return to the earlier build, close both games, preserve the newer folder separately, restore the original folder and launch the matching earlier executable. Keep all three generations of each slot together. A damaged generation may be skipped on load. If storage errors persist, retain the original files and check available disk space before continuing.
