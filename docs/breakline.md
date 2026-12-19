# Breakline · EXILE 0.12

[Windows](../build/Breakline/EXILE-0.12-Windows.zip) · [Source](../build/Breakline/EXILE-0.12-Godot.zip) · [Player guide](playing-breakline.txt)

## Deepcore

This optional gallery opens at Haven after Deepcore registration. The campaign still uses its original fixed cuts. The shift adds six ore deposits, a frost cabinet with Olan's account of the second bell and a one-time two-alloy payout.

The 24 × 16 × 24 m pocket uses a 0.5 m lattice. Only a 12 × 4 × 2 m seam is editable. Six logical blocks intersect it. The exposed face is picked at one of three heights in the player's column. The 0.75 m brush includes cells that overlap the sphere. Two outer columns are excluded as brush centers. The side lanes and supports stay fixed.

The worker gets a separate proposed mask. It builds triangle data for dirty blocks and boundary neighbors. Main-thread installation uses identical vertices for the render surfaces and collision. Player movement waits for the swap and clearance probes. A rejected write restores the previous geometry and ledger. An edit stores a fresh 96-byte mask or its smaller compressed representation, generator number, revision and independent deposit bits. Resuming starts at the lift.

## Checks

The [gallery test](../game/tests/breakline.gd) stages registration, enters the gallery and opens the survey. It calls the cut callbacks directly, simulates a failed write, cancels a pending job, rejects an obsolete preview, reloads a disk checkpoint and uses movement input to reach the cabinet. Separate checks cover a long edit sequence, duplicate rewards, conflicting harvest bits, unknown generators, departure and re-entry. [Headless log](../evidence/breakline/breakline.txt) · [Rendered run](../evidence/breakline/graphics.txt) · [Migration](../evidence/breakline/upgrade.txt)

Run tools/build.ps1 with -Android for the combined build. tools/upgrade.ps1 needs the preserved Tideway source archive. tools/package.ps1 and tools/verify_breakline.ps1 create and check the archives and rerun tests from an isolated extraction.

## Scope and release status

The seam uses faceted cells and fixed rock boundaries. The spline-based continuous density field, alternate detail renderer, memory-pressure fallback and physical device stress testing from blueprint page 30 remain open. The tests do not establish controller-only or touch-only completion.

This is an offline development preview. Full campaign pacing, final character work and performances, asset inventory, streaming, localization, audio mastering, accessibility, independent playtests, hardware qualification, commercial clearance and store signing are still outstanding. The Android export is debug-signed.

