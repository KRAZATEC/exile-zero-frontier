# Homeward · EXILE 0.13

[Player guide](playing-homeward.txt) · [Windows package](../build/Homeward/EXILE-0.13-Windows.zip) · [Godot project](../build/Homeward/EXILE-0.13-Godot.zip)

## Rescue operations

Five records follow Sela, Olan, the roof family, Jun and Nima. Calls appear when their preceding story milestone is complete. Operations, the map and offline ATLAS read the same local facts. The display separates initial signals, fixes, delivery, escort, boarding and intake. The family remains on the terrace.

The first sort key is an authored exposure class. Supplies or escort reduce exposure. Age counts active simulation time after the signal becomes available. Mission number settles exact ties. The user may pin an open call, including a blocked one, without accepting it. Intake clears the corresponding pin. The timer and tracked play time start when Homeward sees the save. Earlier versions lack that history.

## Optional assignments

The four assignments extend the existing campaign after resident intake. Each has a clue, an interactive instrument and a district connection. Correct results require confirmation. The field state persists at completed steps. Leaving the instrument clears the unfinished input. A completed intake credits two alloy and two units of the local material once. It also opens a permanent rest area in the district.

| Resident | Assignment | Task | Supply |
|---|---|---|---|
| Sela | The Third Bell | Reconstruct the bell phrase | Wire |
| Olan | Breathing Room | Divide the flow between three branches | Ore |
| Jun | The Night Landing | Set the linked lanterns | Cloth |
| Nima | A Voice in Snow | Tune the receiver to the reference wave | Aerogel |

## Checkpoints

The history panel reads the two earlier verified autosaves from the same expedition when available. Cancel receives focus first. Restoring rechecks the current slot, head revision and selected snapshot. It writes a new revision through normal save rotation. The former head remains in the rotation temporarily. This is a local recovery mechanism. Files from other runs and unreadable entries are excluded.

## Verification and limits

The [test](../game/tests/homeward.gd) stages prior story completions and registered stops in a test profile. It checks ordering, pin persistence, invalid pin rejection and read-only responses. It uses fast travel, movement input to reach each of twelve interactions, and direct UI button events to solve the instruments and claim each award. Revisit checks place the player at each completed shelter. The headless run also exercises checkpoint history. [Headless log](../evidence/homeward/homeward.txt) · [Rendered run](../evidence/homeward/graphics.txt) · [Upgrade rehearsal](../evidence/homeward/upgrade.txt)

The [50-transition run](../evidence/homeward/transitions.txt) alternates district visits with Haven returns. The previous road instance was released each time. At the end of each ten-transition cycle, Haven had 884 scene nodes, 543 orphan nodes reported by Godot and 186 resources. Static memory rose by 25,664 bytes between transitions 10 and 50. This headless sample under concurrent test load measures scene turnover only. It does not establish thermal stability, GPU memory consumption or uninterrupted frame delivery. The [fault suite](../evidence/homeward/faults.txt) also checked truncated and inconsistent saves.

The build uses tools/build.ps1 with -Android. The migration rehearsal in tools/upgrade.ps1 requires the preserved 0.12 source ZIP. tools/package.ps1 and tools/verify_homeward.ps1 package the project, verify digests and run tests against an isolated extraction.

This offline preview does not establish the full blueprint playtime or commercial release readiness. The game still requires final character rigs and performances, authored asset completion, streaming and excavation work, localization and audio mastering. Controller-only and touch-only completion, independent accessibility review, sustained target-device testing, rights review and production signing remain open. Android is a debug build.

