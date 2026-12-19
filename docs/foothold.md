# EXILE · Foothold 0.16

[Controls](playing-foothold.txt) · [Previous preview](outfitter.md)

## Frost Peaks

The four-metre red ladder in Mission 09 now uses the traversal system. The pilot reaches for individual rungs. Clearance checks cover the approach and the moving body. A blocked route refuses entry. Retreat returns to the starting side. The upper landing records progress. A return trip or recovery keeps the summit objective and redirects the marker to the lower circle until the pilot regains the deck. Snow exposure is lower for daylight readability.

## Character and surface work

On foot, Iri holds a two-handed drone controller with a live signal indicator. Launch checks for space around the helmet. Recall and recovery put the controller away. Short reaches follow selected console and pickup interactions. They are visual cues and do not verify contact with each item. Sela taps her cup, Olan aligns equipment, Jun hauls and Nima radios. The suit aerial has secondary motion on desktop.

Boot strikes and loaded rear wheels leave temporary impressions on eligible sand and snow. Each pool recycles 180 marks on desktop or 72 on mobile. Tracks do not persist in saves. Landing audio responds to descent speed.

## Reproduction

Run Godot 4.7.2 with `--headless --path game --fixed-fps 60 --script res://tests/foothold.gd` using an isolated application data directory. The [test](../game/tests/foothold.gd) stages Mission 09 after the lock. It checks obstruction, pause, retreat, contact error, landing, descent, recovery, drone handling, track reuse and resident poses. The measured peaks were 0.625 mm across 93 gripping hand samples and 0.384 mm across 91 boot samples on this ladder. These measurements cover a scripted ascent only. Fixed-step captures use directed cameras for close details and do not measure real-time performance.

In the development workspace, tools/build.ps1 -Android exports the game. tools/upgrade.ps1 needs the retained 0.15 source archive. tools/package.ps1 creates the archives. tools/verify_foothold.ps1 checks a fresh extraction. Test logs and images live separately under evidence/foothold.

## Release limits

This offline preview still needs campaign pacing and content review, final character rigs and animation coverage, asset completion, voice recording and mastering, continuous world transitions, excavation parity, localization, accessibility testing across input methods and independent playtests. Physical device performance, memory and thermal tests, rights clearance and release signing remain open. Android uses a debug key.

