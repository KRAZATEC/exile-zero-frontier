# EXILE · Link 0.21

[Player guide](playing-link.txt) · [Harbor](harbor.md)

## District travel

Free roam connects registered surface stops through Dispatch and the map. The preview requests terrain in the background and shows remaining archive and cache work. Confirmation checks the current district instance, eligibility and open panel. The checkpoint records the destination and current rover, drone and stamina state before rebuilding the district. Failure restores the previous campaign state. The existing hub and mission routes remain available.

## Presentation

Five short crew transmissions use the existing radio event, optional system speech and caption history. Restored bays gain solar panels and status lights. Repeaters, vent stacks, water tanks and wind screens distinguish rooftops. These props share existing mesh batches and add no navigable surfaces. Pack locators and a nearby acknowledgment gesture add character detail. Reduced motion suppresses the nod. Menus respond to resizing and shorten headers on compact screens.

## Reproduction

Run tools/build.ps1 -Android with the pinned local toolchain. tools/upgrade.ps1 uses a generated save from the preserved Harbor archive. Run tools/package.ps1 and tools/verify_link.ps1 to check archive digests, fresh import, production and shuttle behavior. game/tests/link.gd covers the five stops, invalid departures, resource continuity, caption history and write failure. Test logs live under evidence/link.

## Scope

The shuttle switches districts at a checkpoint. Continuous overland streaming, remaining authored character and environment assets, animation coverage, localization, recorded dialogue and final mix are still open. Android is a debug export. This preview does not establish commercial release readiness.
