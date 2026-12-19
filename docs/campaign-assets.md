# Asset manifest crosswalk

For 0.7 the [Blender vehicle scene](../tools/nacre.blend) supplies the rover, tires and transit case. [Afterlight](afterlight.md) adds the descent cockpit, working shutters, gauges, twenty relay sites and four interactive workstations. These are local development assets pending release review.

The 0.5 table below is preserved for comparison. In [0.6](quiet-line.md), C01–C03 and N01–N04 have new wearable details or behavior. R06 has animated rotors and return routing. The surface library now supplies painted alloy, basalt, regolith, frost, ceramic and animated brine. AU17 has five original synchronized stems. AU14 and AU15 use optional system speech where available. See [asset provenance](../licenses/provenance.csv) for the generated sources.

All 157 supplied asset IDs are listed below. An entry points to the closest in-game representation, including substitutes. The current artwork, animation and PCM are generated in engine. None of these rows certifies completion of the requested source art files, recorded performances, platform texture formats, LODs or license review.

| ID | Manifest name | Current representation | Related source |
| --- | --- | --- | --- |
| P01 | Home disc | Procedural blockout | [world/landmarks](../game/world/landmarks.gd) |
| P02 | Outpost | Procedural blockout | [world/landmarks](../game/world/landmarks.gd) |
| P03 | Power module | Procedural blockout | [world/landmarks](../game/world/landmarks.gd) |
| P04 | Fork mast | Procedural blockout | [world/landmarks](../game/world/landmarks.gd) |
| P05 | Valley ribs | Procedural blockout | [world/valley](../game/world/valley.gd) |
| P06 | Test capsule | Procedural blockout | [actors/player/explorer](../game/actors/player/explorer.gd) |
| C01 | Iri | Procedural blockout | [actors/player/suit](../game/actors/player/suit.gd) |
| C02 | Sela | Shared suit model | [actors/player/suit](../game/actors/player/suit.gd) |
| C03 | Inspector | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| N01 | Olan | Shared suit model | [campaign/district](../game/campaign/district.gd) |
| N02 | Jun | Shared suit model | [campaign/district](../game/campaign/district.gd) |
| N03 | Nima | Shared suit model | [campaign/district](../game/campaign/district.gd) |
| N04 | Family | Shared suit model | [campaign/landmarks](../game/campaign/landmarks.gd) |
| N05 | Scout | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| N06 | Caretaker | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| N07 | Mining crawler | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| R01 | Chassis | Procedural blockout | [campaign/rover](../game/campaign/rover.gd) |
| R02 | Wheel | Procedural blockout | [campaign/rover](../game/campaign/rover.gd) |
| R03 | Strut | Procedural blockout | [campaign/rover](../game/campaign/rover.gd) |
| R04 | Seat | Dedicated asset open | — |
| R05 | Dock | Dedicated asset open | — |
| R06 | Drone | Procedural blockout | [campaign/drone](../game/campaign/drone.gd) |
| R07 | Side rack | Procedural blockout | [campaign/rover](../game/campaign/rover.gd) |
| U01 | Brace | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U02 | Snow tires | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U03 | Long strut | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U04 | Battery | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U05 | Extended rack | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U06 | Winch | Dedicated asset open | — |
| U07 | Scanner | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U08 | Fast dock | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U09 | Cutter cradle | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| U10 | Patch kit | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| T01 | Hand cutter | Dedicated asset open | — |
| T02 | Bracelet | Dedicated asset open | — |
| T03 | Wrap parcel | Procedural blockout | [campaign/drone](../game/campaign/drone.gd) |
| T04 | Fuse | Dedicated asset open | — |
| T05 | Survey head | Dedicated asset open | — |
| T06 | Rescue sling | Dedicated asset open | — |
| H01 | Yard bay | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| H02 | Research bench | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| H03 | Mug | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| H04 | Dining set | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| H05 | Map table | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| I01 | Ridge | Procedural blockout | [campaign/road](../game/campaign/road.gd) |
| I02 | Hauler | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| I03 | Relay tower | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| I04 | Ramp | Dedicated asset open | — |
| I05 | Ore bed | Dedicated asset open | — |
| E01 | Arcade | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| E02 | Tram | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| E03 | Canopy | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| E04 | Pump | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| E05 | Clinic hatch | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| E06 | Maintenance ramp | Dedicated asset open | — |
| D01 | Collar | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| D02 | Fracture cell | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| D03 | Rail | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| D04 | Air bay | Dedicated asset open | — |
| D05 | Bypass gate | Gameplay or UI only | [campaign/district](../game/campaign/district.gd) |
| F01 | Ferry | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| F02 | Water plane | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| F03 | Roof kite | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| F04 | Clinic stair | Dedicated asset open | — |
| W01 | Shelter | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| W02 | Guide flag | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| W03 | Clock fork | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| W04 | Ridge ladder | Procedural blockout | [campaign/district](../game/campaign/district.gd) |
| L01 | Trace console | Gameplay or UI only | [campaign/landmarks](../game/campaign/landmarks.gd) |
| L02 | Lab shelf | Dedicated asset open | — |
| L03 | Quay units | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| L04 | Ridge workshop | Procedural blockout | [campaign/landmarks](../game/campaign/landmarks.gd) |
| L05 | Tram junction | Gameplay or UI only | [campaign/landmarks](../game/campaign/landmarks.gd) |
| FX01 | Dust | Procedural substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| FX02 | Sandstorm | Procedural substitute | [campaign/district](../game/campaign/district.gd) |
| FX03 | Snowstorm | Procedural substitute | [campaign/district](../game/campaign/district.gd) |
| FX04 | Rain | Procedural substitute | [campaign/district](../game/campaign/district.gd) |
| FX05 | Sparks | Procedural substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| FX06 | Pressure burst | Dedicated asset open | — |
| FX07 | Smoke | Dedicated asset open | — |
| FX08 | Thrusters | Dedicated asset open | — |
| FX09 | Exhaust | Dedicated asset open | — |
| FX10 | Wheel trails | Dedicated asset open | — |
| FX11 | Splash | Dedicated asset open | — |
| FX12 | Mining debris | Procedural substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| FX13 | Energy | Procedural substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| FX14 | Hologram | Dedicated asset open | — |
| FX15 | Scan wave | Procedural substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| FX16 | Beacon | Procedural substitute | [campaign/district](../game/campaign/district.gd) |
| FX17 | Robot fault | Dedicated asset open | — |
| FX18 | Motes | Dedicated asset open | — |
| FX19 | Mist | Procedural substitute | [campaign/district](../game/campaign/district.gd) |
| MAT01 | Painted metal | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT02 | Rust | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT03 | Brushed steel | Dedicated asset open | — |
| MAT04 | Alien rock | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT05 | Sand | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT06 | Snow | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT07 | Soil | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT08 | Moss | Dedicated asset open | — |
| MAT09 | Concrete | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT10 | Glass | Palette or shader | [actors/player/visor](../game/actors/player/visor.gdshader) |
| MAT11 | Water | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT12 | Rubber | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT13 | Armor | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT14 | Circuit | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| MAT15 | Emission | Palette or shader | [campaign/surface](../game/campaign/surface.gdshader) |
| AN03 | Rest | Partial procedural motion | [actors/player/suit](../game/actors/player/suit.gd) |
| AN04 | Travel | Partial procedural motion | [actors/player/suit](../game/actors/player/suit.gd) |
| AN05 | Vertical | Partial procedural motion | [actors/player/suit](../game/actors/player/suit.gd) |
| AN06 | Gear | Partial procedural motion | [actors/player/suit](../game/actors/player/suit.gd) |
| AN07 | Control | Partial procedural motion | [actors/player/suit](../game/actors/player/suit.gd) |
| AN08 | Exposure | Dedicated asset open | — |
| AN09 | Rescue | Partial procedural motion | [actors/player/suit](../game/actors/player/suit.gd) |
| AN10 | Story | Dedicated asset open | — |
| AU01 | Footsteps | Synthesized substitute | [presentation/sound](../game/presentation/sound.gd) |
| AU02 | Suit | Dedicated asset open | — |
| AU03 | Rover motor | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| AU04 | Slip | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| AU05 | Drone | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| AU06 | Servo | Dedicated asset open | — |
| AU07 | Rock | Synthesized substitute | [presentation/sound](../game/presentation/sound.gd) |
| AU08 | Machinery | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| AU09 | Rain | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| AU10 | Wind | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| AU11 | Water | Dedicated asset open | — |
| AU12 | Alarms | Dedicated asset open | — |
| AU13 | ATLAS | Dedicated asset open | — |
| AU14 | Sela | Dedicated asset open | — |
| AU15 | Resident voices | Dedicated asset open | — |
| AU16 | UI | Synthesized substitute | [presentation/sound](../game/presentation/sound.gd) |
| AU17 | Music stems | Synthesized substitute | [campaign/feedback](../game/campaign/feedback.gd) |
| UI01 | Title | Screen or panel | [presentation/front_end](../game/presentation/front_end.gd) |
| UI02 | Menu | Screen or panel | [presentation/front_end](../game/presentation/front_end.gd) |
| UI03 | New game | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI04 | Continue | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI05 | Save slots | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI06 | Pause | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI07 | Settings | Screen or panel | [presentation/front_end](../game/presentation/front_end.gd) |
| UI08 | Access | Screen or panel | [presentation/front_end](../game/presentation/front_end.gd) |
| UI09 | Pack | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI10 | Craft | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI11 | Research | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI12 | Equipment | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI13 | Bay | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| UI14 | Map | Screen or panel | [campaign/chart](../game/campaign/chart.gd) |
| UI15 | Planner | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI16 | Rescue | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| UI17 | Roster | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI18 | Dialogue | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI19 | Flight | Screen or panel | [campaign/interface](../game/campaign/interface.gd) |
| UI20 | Dashboard | Screen or panel | [campaign/interface](../game/campaign/interface.gd) |
| UI21 | Loading | Dedicated asset open | — |
| UI22 | Completion | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI23 | Credits | Screen or panel | [campaign/director](../game/campaign/director.gd) |
| UI24 | Mining HUD | Gameplay or UI only | [campaign/director](../game/campaign/director.gd) |
| UI25 | Foot HUD | Screen or panel | [campaign/interface](../game/campaign/interface.gd) |
