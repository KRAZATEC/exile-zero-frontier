# EXILE · Zero Frontier

## Campaign preview 0.5

[Start on Windows](../build/ZeroFrontier/EXILE.exe) · [Android test APK](../build/ZeroFrontier/EXILE-debug.apk) · [Gameplay preview](../evidence/campaign/reel.mp4) · [Local test evidence](campaign-verification.md)

![The title screen with the campaign selected](../evidence/campaign/title.png)

Choose **Campaign**, pick a profile and choose a difficulty. Story halves hazard rates. Standard uses ordinary exposure. Expedition increases exposure by a fifth. Each plays the same story. The opening can be skipped. Beacon practice and Haven Ascent are separate activities.

You play Iri Sen. **Suit locker** on the title screen changes your default colours. After restoring Haven, open **Dispatch → Suit mirror and field kit** to preview a campaign shell, visor, patch, callsign and field specialization. Scroll to Apply or Cancel. Engineering cuts faster, Survey extends bracelet detection and Rescue speeds confirmation. All kits can complete every mission.

## Field reference

| Action | Keyboard | Pad |
| --- | --- | --- |
| Walk or steer | WASD and mouse | Left and right sticks |
| Run and crouch | Shift and C | L3 and B |
| Use, board, exit, vault or work | E | X |
| Jump or park | Space | A or B to brake |
| Fly or recall | Q | Y |
| Drone altitude | Space and Ctrl | RT and LT |
| Pulse | F | RB |
| Dispatch and routes | M | D-pad up |
| Pack | Tab | D-pad left |
| ATLAS | T | D-pad right |
| Return to safe pad | R | D-pad down |
| Pause | Esc | Menu |

On touch screens, drag the left side to move and the right side to look. Use the labelled actions along the edges. Drag menus vertically to reach lower options. If a control was remapped, use its current binding in Settings.

## First outing

Follow the marked path to Relay 07. Go around via Broken Bridge or vault and climb the service deck. Approach the orange module and face it within two metres. Press Use once, then wait for Iri to finish reaching. Press Use again for the optional **Shuttle home** in Campaign, or follow the cyan lamps back. At the yard, open Dispatch for the next call.

## Driving

![The road to Echo](../evidence/campaign/road.png)

Secure marked cargo before leaving. Follow the amber tracks. The rover helps brake at the destination. Come to a stop in the ring under the orange canopy, then exit. If you stop early, drive closer. After the field task, return to the rover. Once seated, Recover turns you toward home and retains your manifest. Follow the returning lights to complete intake. Dispatch offers fast travel when a landing is registered. Night Freight requires driving the outward leg.

## Eleven Seconds

![The canopy and the gold hatch](../evidence/campaign/flight.png)

1. Stop on foot past the canopy. Launch the drone, rise above the hatch, pulse and keep the bracelet in sight until the reading completes. Hover less than three metres above the receiver at under one metre per second and press Use. Alternatively operate the wired link to the left of the arrival canopy twice.
2. Watch the inspector or power the service light on the left. Pass through the arcade. Stand next to each blue seam, working left to right, and stay still during the cut.
3. Take the sample, fit the fuse, start the pump and approach Sela. Walk with her to the rover. Use the gap through the three cuts and pass around the hatch. If separated, move back within three metres. Recover regroups both of you at the safe pad.
4. Use the rover once to board the passenger and again to take the wheel. Research opens at Haven intake. Dispatch shows the new routes.

## Branches and ending

After Last Tram, Flood is available and the workshop can build the Survey head for Deepcore. Do either branch first. The mine traces can be aligned by finding the common gap between the three recorded times. Fit both the Clock relay and Winter liner to open Frost. Snow tyres are loaned if needed. Story ingredients are distinct from optional stock.

Unison visits three repaired networks. In Home Signal, inspect the physical selector at Haven and compare Ridge and Quay. Confirm the settlement and make the final walk to transmit. To try the other choice, return to the title and open the same profile. Choose the saved checkpoint before the final choice. This rewinds subsequent play when you proceed. Local calls, archive visits and repeatable timed freight remain available after the ending.

## Local saves and troubleshooting

This preview has three profiles. Objective changes and stable pauses write automatic checkpoints. Save checkpoint in the pause menu also creates a manual record. A restored character or vehicle starts at a safe pad. The scanner retains confirmed results and a flying drone returns to its owner. Exact movement, animation and in-flight paths are transient. Large text, suit defaults and input settings use a separate preferences file.

On Windows the game uses the Godot user data folder under %APPDATA%/Godot/app_userdata/EXILE - Zero Frontier. Close the game and copy the entire slots directory before testing recovery or switching builds. Keep multiple generations together. A checksum failure falls back to the latest intact snapshot. If a future version owns a slot, this build refuses to replace it. For troubleshooting record the build, profile, revision, objective and last action. Preserve the original folder and test on a copy. No save or account is uploaded.

This is a compact development campaign. Travel distances, performances, authored spaces and audio are shorter or simpler than the production targets. The Android artifact is a debug package using the same app ID as earlier test builds. Physical device installation, upgrades, thermal tests and store signing are pending. The Windows executable includes its game data. The previous Windows release remains in build/Ascent.

[Backlog status](campaign-coverage.md) · [Asset status](campaign-assets.md) · [Engine license](../licenses/Godot.txt)
