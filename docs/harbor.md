# EXILE · Harbor 0.20

[Player guide](playing-harbor.txt) · [Previous release](clarity.md)

## District art

Street buildings share panel seams, window recesses, bolts and sills. Echo City has alternating slatted blinds, Iron Wasteland has vertical fins, Deepcore has cross braces and service pipes, Flooded District has nets with hanging weights, and Frost Peaks has projecting snow guards. Taller blocks have service housings, corner columns and fork silhouettes. The Ridge and Quay choices affect Haven's skyline.

Window lighting follows daylight and circuit power. Night brings a darker sky, stars, blue ambient light and a cooler haze. Fine street details disappear beyond 105 metres on desktop or 65 metres on mobile. The mobile kit uses fewer blind slats and net strands. The original building collision boxes still define the accessible area. Trim and roof equipment are visual details.

## Evidence

The workspace contains day and night views for six districts under evidence/harbor. The capture script tools/harbor_capture.gd uses fixed cameras and sets the district clock for each view. These are local renderer captures. They do not measure interactive performance.

Use tools/build.ps1 -Android for the campaign build, tools/upgrade.ps1 with the preserved 0.19 archive for migration, and tools/package.ps1 followed by tools/verify_harbor.ps1 for distribution checks.

## Remaining work

The kit uses procedural geometry and shaders. Final authored models, texture atlases, full character and animation work, voice performance and mastering, localization, continuous regional travel, pacing validation, independent playtests, physical device qualification, rights review and release signing remain outstanding. Android uses a development key.

