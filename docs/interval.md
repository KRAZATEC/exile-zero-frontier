# EXILE · Zero Frontier 0.10

Interval is an offline development build. [Player guide](playing-interval.txt) · [Lifeline](lifeline.md) · [Earlier production report](resonance.md) · [Backlog mapping](campaign-coverage.md) · [Asset mapping](campaign-assets.md)

## Eleven Seconds

The service light opens a lit crossing through the west arcade in Echo City. The paired ramps climb to a platform 2.2 metres above the street and descend on the plant side. The platform provides cover. Copying the kiosk log grants a single wire and enables the service line. The alternate street route remains usable. The kiosk reward and bypass are design additions. They are optional and leave the main objective order unchanged.

The service light no longer lowers the water on its own. The pump drives three water-level changes, with a moving gauge, pump wheel and water sounds. Reduced motion holds the wheel still. Saving or reloading after activation restores the drained end state. The pump transaction unlocks the hatch immediately so the player can keep moving through the visual transition. The new upper storeys and shutters are scenery.

[West entrance](../evidence/interval/arcade.png) · [Platform](../evidence/interval/platform.png)

## Supper at Haven

The table west of the rover, Dispatch and the rescue report lead to a separate 3D table view. Each rescued character adds a guest and a conversation. The game preserves the selected answer and adds the response to the offline log. Replays retain the decision. Leaving before a decision permits a fresh conversation. This feature adds optional dialogue and does not gate progression, change the settlement or award currency.

| Guest | Chapter | Choice |
| --- | --- | --- |
| Sela | Second cup | Play the two pulses or listen through the cup |
| Olan | Chalk line | Ask about the footsteps or the lift |
| Jun | A dry place | Ring the bell or save a place |
| Nima | Porch light | Hang a lamp or bring a chair |

The Sela exchange draws on the supplied Eleven Seconds script. The sound demonstration uses two distinct existing synthesized effects and compresses the interval for this scene. Optional narration uses an installed system voice. The scene uses the current character models, changing camera views, head and arm gestures and independent room lighting. Iri speaks from the player's perspective. It does not include recorded performances or lip synchronization.

[First guest](../evidence/interval/meal0.png) · [Crew](../evidence/interval/meal3.png) · [Close view](../evidence/interval/close.png)

## Evidence and limitations

The [interval fixture](../game/tests/interval.gd) stages an Echo checkpoint and drives movement up the west ramp, across the platform and to the plant door. It uses direct setup for the pump and progressively populates Haven for table tests. [Headless assertions](../evidence/interval/interval.txt) and [rendered run](../evidence/interval/graphics.txt) are separate. The [expedition](../evidence/interval/expedition.txt) walks the lower route and takes Sela home. [Continuation](../evidence/interval/continuation.txt) loads the saved expedition. [Save upgrade](../evidence/interval/upgrade.txt) uses generated 0.9 test data. No real player files are used.

Use Godot 4.7.2 and PowerShell 7 in the prepared workspace. Run tools/build.ps1 with -Android, tools/package.ps1, then tools/verify_interval.ps1. The upgrade rehearsal also needs the preserved 0.9 source archive. [Package checksums](../build/Interval/SHA256SUMS.txt) identify the build. Evidence, export toolchains, test profiles and keys are excluded from the source package. Evidence links resolve in the workspace.

This build has no independent confirmation of a 25-minute M03 or a six-to-ten-hour campaign. Commercial requirements still include full authored district and asset coverage, final rig and acting, detailed excavation and portal streaming parity, localization and mastering, independent accessibility and pacing reviews, sustained device qualification, production signing and licensing review. The Android debug APK is for testing. No commercial release approval is implied.

