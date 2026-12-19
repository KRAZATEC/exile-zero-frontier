# EXILE · Zero Frontier 0.11

Tideway is an offline development build. [Player guide](playing-tideway.txt) · [Previous release](interval.md) · [Backlog](campaign-coverage.md) · [Asset baseline](campaign-assets.md)

## Flooded District

The west canal has green balconies, working lights, suspended supply baskets and three numbered landings. Starting the terrace drain moves the surface and the hazardous boundary through three levels. Deep water sends a pedestrian to the last dry landing visited. Recovery returns the expedition to the rover.

Restoring the motor in The Ferry enables passenger travel. Bring Jun to the clinic ring and wait for the boat to approach. Use the ring to travel together. During sailing, Use skips to arrival and Pause stops the crossing. The player still needs to board Jun at the rover. The pedestrian route remains open. Letters Afloat adds Kitchen Row as a ferry destination. Dispatch retains its previous quick travel shortcut.

The boat follows a scripted path with an orbiting camera. It does not use free steering or continuous buoyancy physics. Completed sailings record their destination and message. A saved free visit or active Jun escort can resume at a completed destination. Mid-crossing saves resume from a committed point on shore. The game does not serialize a moving deck.

[Landing](../evidence/tideway/wharf.png) · [Jun on deck](../evidence/tideway/crossing.png) · [Canal](../evidence/tideway/canal.png)

## Roof Mail

This optional activity is an addition to the region brief. Choose it from Dispatch during a free revisit. Fly along the five rooftop kites, hovering near each to pulse. The five messages describe deliveries between kitchens. Progress persists across visits. The fifth message awards two polymer and starts a return. The drone checks collision along candidate shortcuts before discarding intermediate return points. The [23-second recording](../evidence/tideway/roof.mp4) uses a staged visit and actual movement commands from launch to recall. It does not measure normal play time.

## Air and heat

Five heated stops cover the 440 m Frost approach, plus two more around the settlement. Three air bays line the Deepcore working floor. Gold rings mark heat, mint rings mark air. Enter on foot to recover automatically. Station notes give a direction and distance to the nearest unread entry. Completing a set yields two aerogel or two ore once. This optional set of ten notes expands on the shelter requirement.

[Air bay](../evidence/tideway/shelter3.png) · [Heated shelter](../evidence/tideway/shelter5.png)

## Verification

- The [district test](../game/tests/tideway.gd) stages the drain and ferry repair. It walks Jun to the clinic landing, crosses the canal, checks pause and control ownership, walks back to the rover and boards Jun. It also checks the unlock, skip, reload, deep water, recovery, drone signals, shelter interactions and one-time awards. Individual shelter visits and the first scan test use direct placement. [Test output](../evidence/tideway/tideway.txt)
- The separate [flight test](../tools/roof_mail.gd) starts Iri near the first kite. It uses the flight controls to climb and reach all five targets. The original return was still in progress after the test window. The revised controller returned to the player within that window. [Flight log](../evidence/tideway/flight.txt)
- The [expedition](../evidence/tideway/expedition.txt) and [continuation](../evidence/tideway/continuation.txt) follow the existing campaign, including the street escort. They preceded the final drone shortcut and kite additions. Targeted tests exercise the new routes. The [upgrade rehearsal](../evidence/tideway/upgrade.txt) uses an isolated 0.10 save fixture. The [Windows release](../evidence/tideway/EXILE-launch.txt) and [debug](../evidence/tideway/EXILE-debug-launch.txt) checks cover startup and shutdown. [Android](../evidence/tideway/android.txt) covers debug signature and package metadata only.
- Open game/project.godot with Godot 4.7.2. In the prepared workspace use PowerShell 7 and run tools/build.ps1 with -Android, tools/package.ps1 and tools/verify_tideway.ps1. Run tools/upgrade.ps1 separately with the preserved Interval source package. [Package hashes](../build/Tideway/SHA256SUMS.txt) identify the builds. Local evidence, toolchains, signing data and profiles are excluded from the source archive.

## Remaining production work

The compact game has not demonstrated the blueprint's six-to-ten-hour pacing, complete asset inventory, final rig and performances, seamless streaming and excavation parity, localization or mastered audio. Independent playthroughs, accessibility and device reviews, sustained hardware measurements, commercial rights clearance, production signing and store approval remain outstanding. This version makes no new performance certification.

