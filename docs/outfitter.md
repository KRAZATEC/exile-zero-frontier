# Outfitter · EXILE 0.15

[Windows package](../build/Outfitter/EXILE-0.15-Windows.zip) · [Godot project](../build/Outfitter/EXILE-0.15-Godot.zip) · [Playing guide](playing-outfitter.txt)

Outfitter includes the [Crosswind travel changes](crosswind.md), charging bays, terrain and streamed scenery. Existing campaign profiles use the same local save directory.

## Equipment and workshop

The field pack groups general supplies, protected story materials, equipped modules and stored rover parts. Item selection shows sources and uses. Review buttons at Haven open the existing confirmation screens. The compact layout uses a single column below 900 logical pixels or at 150% and 200% text. The desktop layout has status meters and separate category, item and detail columns.

The rover bay estimates total mass, payload limit and battery capacity before confirmation. The two utility parts share a socket. An installed part sent to storage remains available for free refitting. Fabrication lists missing quantities and sources. The rack updates the live capacity immediately. Failed checkpoint writes restore the state from before a part change, fabrication or field repair.

The campaign HUD retains up to three notices. Storage and environmental recovery warnings can interrupt the queue. The credits support pause and replay. Reduced motion starts the credits paused.

## Checks

[Equipment tests](../game/tests/outfitter.gd) stage a supply inventory in a separate profile. Tests cover reserved stock, large text, rollbacks using a write-failure fixture, a duplicate submission, utility replacement, free refitting, notice ordering and pausable credits. [Rendered test](../evidence/outfitter/graphics.txt) · [Profile migration](../evidence/outfitter/upgrade.txt) · [Fresh extraction](../evidence/outfitter/package_test.txt)

Use tools/build.ps1 with -Android for the combined export. The migration rehearsal in tools/upgrade.ps1 uses the retained 0.14 source archive. tools/package.ps1 and tools/verify_outfitter.ps1 package the builds and verify the exported inputs against a fresh extraction.

## Commercial scope

This remains a development preview. Full campaign pacing, final animation and character work, voice production, mastering, asset completion, continuous world handoffs, excavation parity, localization and commercial clearance remain open. The interface checks cover selected screens and simulated interactions. A full controller and touch accessibility pass, independent playtests, thermal and memory qualification on physical target devices and production signing are outstanding. Android is debug-signed.

