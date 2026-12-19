# Production coverage for EXILE 0.5

This table is the frozen 0.5 baseline. Read the [0.6 changes](quiet-line.md) and [0.7 implementation and evidence](afterlight.md) for subsequent work.

This is an offline campaign preview. The 80 tasks below are tracked against the supplied implementation backlog. Entries describe local progress. None of the phase gates has received independent approval. The original workbooks remain unchanged. See [verification](campaign-verification.md) for the distinction between direct play and fixture coverage. Evidence paths point to the working copy, and automated checks do not substitute for blind playtests.

**Implemented** means there is a working local game system. **Blockout** or **procedural** indicates an early game asset or presentation. **Automated** means a specific test exists. **Open** means the requested work or validation is outstanding. A link to a log is evidence for that phase's tested subset only.

## P00 · Environment and research

Toolchain hashes and local exports. A clean second host has not been verified. [Local evidence](../evidence/campaign/inventory.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P00A | Inspect existing files, versions, MCP tools and export hosts | Local inventory |
| P00B | Lock stock editor and templates and document a clean import command | Pinned tools |
| P00C | Draw the Beacon route and blockout scale guide | Route geometry |
| P00D | Repeat inventory from a clean shell and compare paths and hashes | Local verification |

## P01 · The Lost Beacon

Outpost, lamp circuit, restart and the two return routes. Production art and independent play timings remain open. [Local evidence](../evidence/campaign/route.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P01A | Create the static valley, capsule motor, camera and collision | Implemented |
| P01B | Latch one emergency module, change the objective, finish at home and restart | Implemented |
| P01C | Place the outpost, light the home mast and make the prompt legible | Blockout |
| P01D | Walk the whole route twice, try early return and duplicate pickup, then restart and review video | Automated |

## P02 · Movement and animation

Iri motor, camera, suit, service deck and trial. Physical pad and phone testing remains open. [Local evidence](../evidence/campaign/crossing.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P02A | Separate the input router, camera rig and fixed motor | Implemented |
| P02B | Add crouch, sprint, jump, tagged vault and ladder, focus and interruption | Implemented |
| P02C | Rig Iri and blend gaits with planted feet and contact poses | Procedural |
| P02D | Sweep grades, ceilings, turns and a canceled use across three inputs | Automated subset |

## P03 · Rover physics

Four contacts, payload, wear, drive and parked pads. Prototype suspension and handling still need device feel tests. [Local evidence](../evidence/campaign/rover.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P03A | Implement four contact probes, tire forces and telemetry | Implemented |
| P03B | Validate seat transfer, payload mass, parking, exit and pad recovery | Implemented |
| P03C | Block chassis and wheel pivots, animate struts and add slip feedback | Blockout |
| P03D | Compare loaded and empty braking, slope hold and ten rollover recoveries | Automated |

## P04 · Outdoor terrain

Seeded native corridor mesh and prop visibility cells. No Terrain3D comparison or heightmap import. Grid and regional extents are reduced. [Local evidence](../evidence/campaign/endurance.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P04A | Bake the seeded height grid, road masks and native tiles | Runtime mesh |
| P04B | Compare Terrain3D in isolation and stream prop cells behind a gate | Visibility only |
| P04C | Dress one ridge and valley with graded rock sizes and tire cues | Blockout |
| P04D | Drive all boundaries, compare ten seeds and profile clean exports | Mask and road subset |

## P05 · Ground navigation

Patrol, ray visibility, noise, suspicion and light bypass. Authored movement and sight lines replace the full navigation bake. No trace suite for all inspector states. [Local evidence](../evidence/campaign/pilot.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P05A | Bake one tram hall and register walkable links | Authored space |
| P05B | Implement perception, suspicion, sound, pursuit, search and return | Partial AI |
| P05C | Animate iris, patrol gait and investigation sounds | Blockout |
| P05D | Replay hidden, visible, noisy and unreachable traces in the same order | Open |

## P06 · Visual effects

Capped particle pool, slip, bursts and target pulse. Only a subset of the full effects list and LOD tiers exists. [Local evidence](../evidence/campaign/endurance.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P06A | Pool native beacon, slip, scan and debris emitters | Implemented |
| P06B | Connect event IDs to LOD, cancellation and audio timing | Partial |
| P06C | Author one ring, dust ribbon, sparks and low-effects alternative | Blockout |
| P06D | Burst 50 simultaneous requests and cancel the zone | Automated |

## P07 · Materials

Vertex colours and procedural surface weathering. No production Material Maker graphs, texture packs, import matrix or dual renderer strip. [Local evidence](../evidence/campaign/tour.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P07A | Create graph presets and channel validation scenes | Shader only |
| P07B | Import maps, share materials and test compressed tier variants | Open |
| P07C | Produce rock, ceramic, metal, sand and rubber swatches | Shader only |
| P07D | Compare spheres under neutral, low and grazing light on two renderers | Open |

## P08 · Lighting and shadows

Directional light, fog, local work lights, circuit changes. No baked probes, volume authoring, calibrated tiers or full night grading. [Local evidence](../evidence/campaign/tour.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P08A | Configure sun, fog, probes, exposure volumes and shadow tiers | Partial |
| P08B | Switch restored circuits and lamp pools from a test fact | Implemented |
| P08C | Light the tram, pump room and return ridge in both states | Blockout |
| P08D | Record doorway crossings, night drive and emergency mode | Screenshots only |

## P09 · Voxel cave

Numbered campaign volumes and the optional Breakline gallery use separate digging systems. Breakline rebuilds changed blocks on a worker and supports two collision modes on a common mask. [Scope and tests](strata.md)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P09A | Implement one pocket, masks, portable cells and a save generation | Shared mask and compact snapshots |
| P09B | Coordinate asynchronous collision, ore ledger, reload and rollback | Tested in Breakline |
| P09C | Author collar, fracture markings, immutable rail and mine lamp | Blockout |
| P09D | Cut a boundary, cancel work, reload ten times and force a late collider | Boundary checks, ten detail reloads and timeout fixture |

## P10 · Drone and rescue

Drone sweep, tether, return trail, drop, wired fallback, passenger state and intake. Simplified recovery and following. No authored flight graph, survivor navmesh or full seat performances. [Local evidence](../evidence/campaign/pilot.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P10A | Add hover, camera switch, sweep, reserve and docking | Partial |
| P10B | Implement scan, drop, escort, boarding and intake records | Implemented |
| P10C | Build roof hatch, bracelet signal and assisted boarding poses | Blockout |
| P10D | Drain battery over water, block a path and repeat intake | Partial |

## P11 · Survival and workshop

Exposure, recovery, equipment, fabrication and reserved stock. Some tools and the inventory presentation are simplified. The economy needs a full spending audit. [Local evidence](../evidence/campaign/story.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P11A | Simulate exposure, recovery and suit warnings | Implemented |
| P11B | Add item definitions, recipes, reservation and serialized loadout | Implemented |
| P11C | Create meter icons, service panel and tool wear states | Partial |
| P11D | Exhaust every meter and double-confirm a recipe at low stock | Partial |

## P12 · Weather and time

Solar clock, deterministic weather phase, snow, rain, dust, fog and shelter. One forecast cycle and scripted water. Per-region weather history and storm sound variation remain open. [Local evidence](../evidence/campaign/endurance.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P12A | Advance the saved solar clock and forecast state | Implemented |
| P12B | Blend grip, visibility, shelter recovery and scripted water levels | Partial |
| P12C | Build wind, fog, rain, snow and safe-window cues | Blockout |
| P12D | Reload midway through each front and wait in shelter | Automated |

## P13 · Haven and progression

Branch gates, receipts, roster, workshop and visible Haven projections. Staff use suited models. Voice and final bay dress remain open. [Local evidence](../evidence/campaign/story.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P13A | Build mission graph, specialist gates and receipt validation | Implemented |
| P13B | Project progress into bay variants, routes and research | Implemented |
| P13C | Dress the empty, staffed and restored hub, record sample lines | Blockout |
| P13D | Complete both branch orders using fixtures and replay each turn-in | Automated |

## P14 · Integrated vertical slice

Eleven Seconds objectives, fallback, physical cuts, board and restore. No independent blind sessions, validated target duration, final rescue performance or mobile acceptance. [Local evidence](../evidence/campaign/pilot.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P14A | Connect the M03 route, checkpoints and fallback actions | Implemented |
| P14B | Tune route, robot window, digging, evacuation and homecoming together | Needs playtests |
| P14C | Finish arcades, wet shelter, Sela performance and the lamp wave | Blockout |
| P14D | Run five blind sessions including mobile and a disconnected recovery run | Open |

## P15 · ATLAS dialogue

Local intent buttons, keyword lookup, evidence and untrusted reply mock. Offline only. No live provider or network gateway. [Local evidence](../evidence/campaign/endurance.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P15A | Author intent, evidence and fallback tables for every mandatory state | Implemented |
| P15B | Exercise a provider-neutral mock, validation and cancellation | Mock only |
| P15C | Write ATLAS lines and design transcript, accessibility and offline states | Partial |
| P15D | Inject malformed, delayed and hostile replies with the network off and on in mocks | Automated mock |

## P16 · Regions and streaming

The campaign includes settlement choices, freight and free travel. Paired lifts connect six interiors to five district exteriors. Long-distance travel uses explicit changes. Full region streaming and the six-hour pacing target remain open. [Transfer tests](threshold.md)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P16A | Build paired portals, cell budgets and the M01–04 initial release path | Partial |
| P16B | After initial scope review add M05–12, side calls and persistent endings | Campaign preview |
| P16C | Produce district kits, mines, flood terraces, summit and settlement variants | Blockout |
| P16D | Traverse portals 50 times, run both orders, endings and a missing cell | 50 crossings plus Ridge forward and Quay reverse with destination floors disabled and restored |

## P17 · Interface, audio and story

Field UI, suit mirror, remapping, input modes, map and procedural audio. English UI. Full localization, final score, voices, remap coverage, 200% text and accessibility matrix are open. [Local evidence](../evidence/campaign/tour.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P17A | Complete screen stack, remapping, focus and localization | Movement and field shortcuts supported. Localization pending |
| P17B | Connect adaptive music, mix buses, captions and skippable story cues | Partial |
| P17C | Finalize all character clips, interface motion, Foley, score and voice | Procedural subset |
| P17D | Exercise every screen with pad and touch, large text and reduced motion | [Four menus at three text sizes and mirrored HUD](clarity.md). Full matrix pending |

## P18 · Optimization and qualification

Local Windows rendering checks and Android development export tooling. Thermal tests, device frame budgets, production signing and clean target installs remain open. [Local evidence](../evidence/campaign/tour.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P18A | Capture baseline frametimes, memory, draw and heat traces | [Windows sample](../evidence/campaign/benchmark-tuned.txt) |
| P18B | Tune the measured bottleneck and validate clean signed artifacts locally | Draw count tuned, signing open |
| P18C | Prepare reduced LODs, shader alternatives and store-safe captures | Partial |
| P18D | Run cold loads, repeated rescue and thermal soak across target matrix | Open |

## P19 · QA and release

Local package scripts, test suite, checksums and player instructions. Public distribution, production key custody, upgrade rehearsal, store materials and release sign-off remain open. [Local evidence](../evidence/campaign/build_hashes.txt)

| ID | Backlog requirement | Current coverage |
| --- | --- | --- |
| P19A | Freeze content and migrate all retained fixtures | Synthetic migration only |
| P19B | Build clean packages, verify checksums, rollback and support notes | Local only |
| P19C | Review credits, license attributions, final screenshots and accessibility | Partial |
| P19D | Install clean, upgrade, finish campaign offline and restore previous data | Open |
