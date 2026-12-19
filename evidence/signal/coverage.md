# Signal 0.22 · Blueprint evidence

These links show the closest available evidence for each release check on blueprint pages 58–60. A script result covers its own assertions. The combined tests cannot certify every condition listed in the blueprint.

| Check | Evidence | Coverage boundary |
|---|---|---|
| Q01 transactions | [Mission](mission_test.txt), [purchases](production.txt) | Objective latch and inventory assertions |
| Q02 first trip | [Prototype](run.txt) | Scripted acquisition and restart |
| Q03 movement | [30](motor_30.txt), [60](motor_60.txt), [120](motor_120.txt) | Simulated frame rates |
| Q04 motion | [Contact](contacts.txt), [climbing](foothold.txt) | Automated measurements, no complete shot review |
| Q05 vehicle | [Rover](rover.txt) | Physics fixture, no full surface certification |
| Q06 recovery | [Recovery](recovery.txt) | Checkpoint and recovery cases |
| Q07 drone | [Flight](flight.txt), [route](pilot.txt) | Scripted drone route |
| Q08 AI | Open | Full loss of sight and disconnected pursuit trace missing |
| Q09 terrain | [Endurance](endurance.txt), [bakes](crosswind.txt) | Seed and geometry checks |
| Q10 excavation | [Strata](strata.txt) | Selected material and extraction checks |
| Q11 delayed work | [Threshold](threshold.txt), [Signal](signal.txt) | Interrupted travel and stale road release, incomplete cut fault coverage |
| Q12 streaming | [Shuttle](link.txt), [50 transfers](soak.txt) | Stop transitions and rejected requests, no continuous traversal proof |
| Q13 saves | [Faults](faults.txt), [Shuttle](link.txt) | Corruption and simulated write failure, incomplete kill matrix |
| Q14 migration | [Upgrade](upgrade.txt) | Generated 0.21 profile, five previous files checked |
| Q15 state | [Story](story.txt), [Recovery](recovery.txt) | State assertions and recovery fixtures |
| Q16 suspension | Open | No Android lifecycle or process-kill result |
| Q17 guidance | Open | Offline guidance only, no remote service qualification |
| Q18 weather | [Story](story.txt), [Production](production.txt) | Simulation checks, incomplete slope matrix |
| Q19 rescue | [Pilot](pilot.txt), [Expedition](expedition.txt) | Scripted rescue and passenger flow |
| Q20 economy | [Production](production.txt), [Story](story.txt) | Purchase checks and story routes |
| Q21 accessibility | [Clarity](clarity.txt), [controls](campaign_controls.txt) | Text paging and input fixtures, incomplete hardware and assistive technology coverage |
| Q22 presentation | [Quay](quay.png), [radio](graphics-portable.txt) | One renderer and radio language example, no final audio approval |
| Q23 load | [50 transfers](soak.txt), [frame times](benchmark.txt) | Desktop samples, no thermal certification |
| Q24 Windows | [Startup](windows_smoke.txt), [source](package_test-portable.txt) | Headless startup and archive checks |
| Q25 Android | [APK signing](android.txt) | Development signature only |
| Q26 other targets | Outside this build | Windows x64 and Android only |
| Q27 endings | [Story](story.txt), [alternate choice](upgrade.txt) | Scripted state and prior checkpoint |
| Q28 release | [Archive checks](package_test-portable.txt), [hashes](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/SHA256SUMS.txt), [voice inventory](../../docs/signal-cues.csv) | Commercial sign-off withheld |

## Transfer measurements

Godot 4.7.2 headless at a fixed 30 fps, default campaign seed, with other build jobs running. The test rotates through all five districts ten times. It checks the saved destination, live yard, previous road release and cleared staging reference on each transfer. The timing covers the synchronous departure call including checkpoint and district setup. It excludes preparation time, rendering and frame presentation.

| Departure | Samples | Median | Maximum |
|---|---:|---:|---:|
| Prepared | 25 | 126.895 ms | 228.632 ms |
| Immediate | 25 | 239.390 ms | 549.381 ms |

The first and last returns to Iron had 624 scene nodes and 543 orphan nodes. Engine static allocation changed from 207,970,052 to 208,003,784 bytes. The test checks whether previous roads remain alive. It does not identify every retained engine object or measure total process memory.

## Desktop rendering

The [720p](benchmark.txt), [1080p Native](desktop.txt) and [1080p Balanced](scaled.txt) probes used Intel UHD Graphics with OpenGL compatibility, vsync off and 96 measured frames per view. The Balanced probe forced the same 80% scale and disabled MSAA used by the new setting. Other jobs were active. These are short editor runs on one integrated GPU. Neither this GPU nor this test protocol represents the blueprint's full desktop qualification.

| View | Native median / p95 in ms | Balanced median / p95 in ms |
|---|---:|---:|
| Haven | 17.88 / 29.80 | 9.60 / 14.27 |
| Iron | 16.60 / 18.69 | 12.56 / 17.31 |
| Echo | 19.03 / 26.47 | 12.50 / 17.63 |
| Echo wet night | 19.73 / 32.42 | 13.48 / 19.11 |
| Deepcore | 19.77 / 35.59 | 11.46 / 15.31 |
| Flooded District | 18.94 / 31.45 | 14.17 / 17.63 |
| Frost Peaks | 16.89 / 18.79 | 12.42 / 18.20 |

The 16.7 ms desktop budget was exceeded in several scenes. Balanced also recorded a 331.94 ms outlier in Frost Peaks. [Rendered tests](graphics-portable.txt) confirmed independent UI sizing across the three modes. The graphics selector was added after the initial campaign and performance runs. The campaign controls, clarity, production, signal, upgrade and clean archive checks were repeated after that change.

## Review captures

[District](quay.png) · [Climb](climb.png) · [Drone slate](slate.png) · [Sela](sela.png) · [Olan](olan.png) · [Jun](jun.png) · [Nima](nima.png) · [Snow](snow.png)
