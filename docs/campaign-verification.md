# EXILE · Local verification, version 0.5

The game is an offline Godot development build. The checks were run against the project on Windows. They establish local behavior only. Test data lives under separate test paths in the isolated development user directory. The exported game excludes the test harnesses. The original Windows build in `build/Ascent` remains available. Keep backups before trying development APKs with an existing Android installation.

## Evidence types

- **Fresh expedition** uses ordinary player movement, camera turns, Use and driving, with automated menu and camera control. It starts a new slot, obtains the first module, calls the shuttle, drives to Iron, returns physically, drives to Echo, uses the wired fallback, takes the service route, cuts through the wall, escorts Sela on foot and returns by rover. It uses the in-game recovery command to turn the vehicle. [Expedition trace](../evidence/campaign/expedition.txt)
- **Campaign continuation** loads the expedition test's M03 checkpoint from disk. It uses movement and interaction inputs in each district, drives first visits, uses registered stops to skip repeat journeys, and activates the actual selection callbacks for equipment, alignment and Quay. The flood branch runs first. This tests later objective accessibility independently from the direct placement pilot. [Continuation trace](../evidence/campaign/continuation.txt)
- **Interface checks** start a profile through the title, skip the intro, exercise the M02 briefing and equipment screens, then reload from Continue. Large text and virtual button checks use simulated pointer events. [Controls trace](../evidence/campaign/campaign_controls.txt)
- **In-engine pilot** uses stage setup, including direct placement for later missions, fast travel and direct interaction callbacks. It exercises mission prompts, drone scanning, actual cuts and collision, menu handoffs, a branch order, a settlement and local calls. [Pilot trace](../evidence/campaign/pilot.txt)
- **State replay** simulates progress in both orders, serializes and restores each step, checks repeated actions and recipes, covers both settlements, and plays the electives and freight. It does not simulate travelling. [State replay](../evidence/campaign/story.txt)
- **Graphics** uses staged camera views in the Compatibility renderer. [Tour](../evidence/campaign/tour.txt) and [map](../evidence/campaign/map.png). The [video](../evidence/campaign/reel.mp4) uses staged checkpoints and cuts between regions. The Movie Maker log issued an ObjectDB warning on immediate script termination. The separate [normal shutdown tour](../evidence/campaign/tour-verbose.txt) exited cleanly. It is unsuitable for estimating playtime or input latency.

- **Interruption and recovery** starts in a separate test profile. It drains the drone, reloads after delivery, cancels a cut, reloads the open passage ten times, resumes with a passenger, tests duplicate intake, restores the decision checkpoint and reloads the other settlement. [Recovery trace](../evidence/campaign/recovery.txt)

## Blueprint checks

| Check | Local evidence | Scope still open |
| --- | --- | --- |
| Q01 · Transactions | [Duplicates and stale crafts](../evidence/campaign/story.txt) | Audit all optional spending combinations |
| Q02 · Beacon | [Two routes, early return, restart](../evidence/campaign/route.txt) | Independent timings |
| Q03 · Motor | [30](../evidence/campaign/motor_30.txt), [60](../evidence/campaign/motor_60.txt) and [120](../evidence/campaign/motor_120.txt) | Physical input timing |
| Q04 · Animation | [Contacts](../evidence/campaign/contacts.txt) and [interruptions](../evidence/campaign/interruption.txt) | Complete clip library and seat performance |
| Q05 · Vehicle | [120 braking runs and slope park](../evidence/campaign/rover.txt) | Curb and tunneling matrix across tiers |
| Q06 · Recovery | [Ten rollovers](../evidence/campaign/rover.txt) | Flood, wedge and double exit blockage |
| Q07 · Drone | [Pilot delivery](../evidence/campaign/pilot.txt) | Moving dock and blocked graph routes |
| Q08 · AI | [Service light route](../evidence/campaign/expedition.txt) | Repeatable perception and unreachable traces |
| Q09 · Terrain | [Ten seeded masks](../evidence/campaign/endurance.txt) and [two driven roads](../evidence/campaign/expedition.txt) | Exhaustive diagonal joins and alternate terrain import |
| Q10 · Dig | [Three cuts, clearance and return](../evidence/campaign/expedition.txt) | Continuous editing and protective masks |
| Q11 · Delayed work | [Portable cell swap](../game/campaign/gameplay.gd) | Slow and out-of-order worker simulation |
| Q12 · Streaming | [50 outward and 50 home transitions](../evidence/campaign/endurance.txt) | Missing authored tile and threaded stream recovery |
| Q13 · Saves | [Corrupt newest generation and fallback](../evidence/campaign/story.txt) | Full disk, forced close at each write and platform durability |
| Q14 · Migration | [Synthetic legacy conversion and newer version refusal](../evidence/campaign/story.txt) | Actual installed release upgrade |
| Q15 · Mission | [Route graph and receipts](../evidence/campaign/story.txt) | Hostile cross-field corruption and all item recovery cases |
| Q16 · Suspension | [Pause and focus checks](../evidence/campaign/interruption.txt) | Android suspend, process kill and short touches |
| Q17 · ATLAS | [Sixteen simulated provider results](../evidence/campaign/endurance.txt) | Offline only. No external gateway validation |
| Q18 · Weather | [24 forecast checkpoint restores](../evidence/campaign/endurance.txt) | Full storm, traction and cold route test |
| Q19 · Rescue | [Sela walking to her seat](../evidence/campaign/expedition.txt) | Independent play and mobile interruption |
| Q20 · Economy | [Two branch orders before side calls](../evidence/campaign/story.txt) | Every optional spending pattern |
| Q21 · Accessibility | [Controls](../evidence/campaign/controls.txt), [menus](../evidence/campaign/front_end.txt) and [touch layout](../evidence/campaign/restored.png) | Full pad, switch, phone, contrast and 200% matrix |
| Q22 · Presentation | [Pool exhaustion](../evidence/campaign/endurance.txt) and [graphics](../evidence/campaign/tour.txt) | Multiple renderers, separate audio buses and final review |
| Q23 · Load | [Local benchmark](../evidence/campaign/benchmark-tuned.txt) | Sustained memory, heat, storage and battery |
| Q24 · Windows | [Local launch](../evidence/campaign/EXILE-launch.txt) | Clean machine, installation and upgrade matrix |
| Q25 · Android | [Debug APK inspection](../evidence/campaign/android.txt) | Physical phone tests, two GPU families and signed release |
| Q26 · Other platforms | No additional support claim | Additional operating systems and signing |
| Q27 · Narrative | [Both ending branches](../evidence/campaign/story.txt) | Two quality tiers, blind runs, voices and target duration |
| Q28 · Release | [Local hashes](../evidence/campaign/build_hashes.txt) and [license](../licenses/Godot.txt) | Clean checkout, rights, production signing, distribution and rollback |

## Rendering measurements

The two short, windowed 1280 × 720 samples used the local Intel UHD graphics adapter and 96 frames per view. The first pass ran during a separate simulation test. The second used simplified distant resident models and one nearby work light. Flood’s peak draw count fell from 788 to 270. Echo’s fell from 456 to 281. Simultaneous work and cache state can affect frame timings. These are local observations without a phone, thermal soak or guaranteed frame rate. Engine memory counters cover only the resources Godot reports. [Initial sample](../evidence/campaign/benchmark.txt) · [Second sample](../evidence/campaign/benchmark-tuned.txt)

## Reproduction

Use the pinned portable tools listed in `tools/toolchain.lock.json`, the matching export templates and the local Android SDK and JDK. The development setup resolves Godot’s data from `tmp/appdata` and `tmp/local` under this workspace. The earlier builds are in separate directories. The build command is `./tools/build.ps1 -Android` after setting the SDK and tool environment. Omit the switch for Windows alone. The script checks tool hashes, imports, runs tests and exports. Screenshots, graphics timing and APK inspection are separate checks.
