# EXILE · Zero Frontier 0.9

Lifeline is an offline development build. [Player guide](playing-lifeline.txt) · [Previous production report](resonance.md) · [Original backlog](campaign-coverage.md) · [Asset mapping](campaign-assets.md)

## Changes to the campaign

Passenger messages are optional new stories on the four existing rescue routes. The driver can mark a transmitter in Dispatch, answer at the roadside or leave the decision until the resident is home. The two answers per person unlock different log entries. Each person grants a single supply regardless of the answer. Continuing home or taking fast travel keeps the opportunity open. These are optional additions to the blueprint. They do not extend the mandatory route.

| Passenger | Request | Supply |
| --- | --- | --- |
| Sela | The school bell | Wire |
| Olan | The empty cage | Alloy |
| Jun | The tide ledger | Polymer |
| Nima | The missing star | Alloy |

Dispatch lists the active rescue and completed steps. On foot, a compass indicates heading and marks the objective. Near a numbered fracture the 36-cell grid represents timed tool progress, followed by the existing clearance check. It is not a live density simulation. Drone scan rings use the actual duration for each equipment and route combination. The smaller instruments are suppressed at high text scales.

ATLAS recognizes complete English keywords and prioritizes named rescues. The equipment and resource answers use live local state. The optional provider test adapter applies a sliding six-request limit and stricter response checks. The game sends no online questions. Profiles identify station saves, district, schema and content version.

## Reproduction and coverage

Use standard Godot 4.7.2. From the prepared workspace run tools/build.ps1 -Android, tools/package.ps1 and tools/verify_lifeline.ps1 in PowerShell 7. The upgrade rehearsal requires the preserved 0.8 source archive. The source package omits local evidence, binaries, SDKs and user files.

The [passenger test](../game/tests/lifeline.gd) stages return trips, moves the player to the transmitter and exercises the response buttons, the Haven alternative, reloadable pins and single grants. It uses direct placement. See the [test log](../evidence/lifeline/lifeline.txt), [graphical run](../evidence/lifeline/graphics.txt), [Echo road](../evidence/lifeline/post3.png), [excavation HUD](../evidence/lifeline/fracture.png), [story replay](../evidence/lifeline/story.txt), [campaign pilot](../evidence/lifeline/pilot.txt), [upgrade rehearsal](../evidence/lifeline/upgrade.txt) and [build hashes](../build/Lifeline/SHA256SUMS.txt). The 0.8 performance measurements concern the previous build.

## Open work

The campaign still uses compact locations, repeated structures, procedural animation and synthesized audio. The requested six-to-ten-hour pacing, full production asset inventory, seamless location streaming, detailed excavation, recorded performances, localization, accessibility acceptance and independent player review remain open. Physical Android, controller and sustained target hardware tests, commercial license review, final signing and release approval are outstanding. The Android build is debug signed.

