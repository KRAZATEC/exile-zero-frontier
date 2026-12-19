<div align="center">

# EXILE ⁄ ZERO FRONTIER

**Signal   ·   v0.22   ·   Offline campaign   ·   Godot 4.7.2**

[**Play on Windows**](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/EXILE-0.22-Windows.zip)　|　[**Android debug**](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/EXILE-debug.apk)　|　[**Game assets**](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/EXILE-0.22-Game-Assets.zip)　|　[**41-second preview**](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/resonance-preview.mp4)　|　[**Release notes**](https://github.com/KRAZATEC/exile-zero-frontier/releases/tag/v0.22.0)

[![A rover and its pilot arrive at the Echo City lift](evidence/link/arrival.png)](#first-shift)

[First shift](#first-shift)　•　[Route choice](#choose-your-route)　•　[Districts](#district-atlas)　•　[Controls](#controls)　•　[Build](#build-from-source)　•　[QA](#release-status)

</div>

> “You heard me?”  — Sela  
> “Every eleven seconds.”  — Iri

A signal keeps repeating across Nacre. Drive out from Haven, search rooftops by drone and get the people on the other end of the radio home. Each rescue changes who you meet back at the yard.

## First shift

<details open>
<summary><b>Windows · Start a campaign</b></summary>

1. [Download the Windows ZIP](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/EXILE-0.22-Windows.zip), extract it and run `EXILE.exe`. Keep `Godot.txt` beside the game.
2. Choose **Campaign**, pick a profile and choose your difficulty. **Story** halves exposure damage. All three settings follow the same story.
3. Pick up the emergency module at Relay 07. Use the pickup point again to call the shuttle.
4. At Haven, open **Dispatch** with <kbd>M</kbd>. Choose a trip or visit **Suit mirror and field kit** to change your appearance.

[Open the full player guide](docs/playing-signal.txt) · [See the title screen](evidence/harbor/title.png)

</details>

<details>
<summary><b>Android · Try the development build</b></summary>

[Download the APK](https://github.com/KRAZATEC/exile-zero-frontier/releases/download/v0.22.0/EXILE-debug.apk) on an Android device. This is a debug-signed test build. Hardware compatibility and sustained mobile performance remain unverified.

Use **Touch movement** to swap the movement thumb. Android starts with Balanced rendering. Switch to Performance under **Sound, speech and display** to reduce the 3D resolution while keeping the interface at the display resolution.

</details>

<details>
<summary><b>Returning player · Skip the drive back to Haven</b></summary>

In free roam, go on foot outside a registered station. Open **Dispatch → District shuttle** and pick another registered district. The preview shows archive and cache progress. Confirm to bring your rover and drone along. Their charge and wear carry over.

[![Shuttle destination picker](evidence/link/menu.png)](docs/link.md)

</details>

## Choose your route

You have a thermal wrap in the rover and a weak signal above the clinic. The road splits under the tram. **Where do you steer?** Open a route to see the trade-off.

<details>
<summary>↖ Follow the amber posts up the ridge</summary>

The raised track gives your tyres more grip. Keep left and watch the surface indicator. At the clinic, stop on level ground and launch the drone with <kbd>Q</kbd>.

[Continue to the clinic](#clinic)

</details>

<details>
<summary>↑ Take the spillway straight through the water</summary>

Wet metal reduces traction. In return you can hear the rooftop signal earlier and scan faster. The game checks where you actually drove, even if you picked the other route at briefing.

[Continue to the clinic](#clinic)

</details>

<a name="clinic"></a>
<details>
<summary><b>At the clinic · Reveal the rescue hint</b></summary>

Hover above the gold hatch, pulse with <kbd>F</kbd> and wait for confirmation. Prefer to stay on foot? Look for the wired link. Before boarding the rover, give Sela time to reach you.

[![Sela at the Haven clinic after rescue](evidence/signal/sela.png)](evidence/signal/sela.png)

</details>

## District atlas

Select a daylight view to jump to its field notes. Open a night view for the same district after sunset. The atlas uses Harbor captures. The field gallery below shows Signal.

| | | |
|:---:|:---:|:---:|
| [![Haven](evidence/harbor/day0.png)](#stop-0) **[00 · Haven](#stop-0)** | [![Iron Wasteland](evidence/harbor/day1.png)](#stop-1) **[01 · Iron Wasteland](#stop-1)** | [![Echo City](evidence/harbor/day2.png)](#stop-2) **[02 · Echo City](#stop-2)** |
| [![Deepcore Mines](evidence/harbor/day3.png)](#stop-3) **[03 · Deepcore Mines](#stop-3)** | [![Flooded District](evidence/harbor/day4.png)](#stop-4) **[04 · Flooded District](#stop-4)** | [![Frost Peaks](evidence/harbor/day5.png)](#stop-5) **[05 · Frost Peaks](#stop-5)** |

<a name="stop-0"></a>
<details>
<summary><b>00　Haven</b>　·　Field note and night view</summary>

Open Dispatch at the yard. The suit mirror lets you change your callsign, suit, visor, patch, face and hair. Your field helmet goes back on when you leave.

[![Haven after dark](evidence/harbor/night0.png)](evidence/harbor/night0.png)

[↑ District atlas](#district-atlas)

</details>

<a name="stop-1"></a>
<details>
<summary><b>01　Iron Wasteland</b>　·　Field note and night view</summary>

Listen for the tower. Once the route is registered, use Dispatch to revisit the district and collect its archive.

[![Iron Wasteland after dark](evidence/harbor/night1.png)](evidence/harbor/night1.png)

[↑ District atlas](#district-atlas)

</details>

<a name="stop-2"></a>
<details>
<summary><b>02　Echo City</b>　·　Field note and night view</summary>

Follow the amber posts to stay on the raised track. The spillway gives you an earlier chance to pick up the roof signal.

[![Echo City after dark](evidence/harbor/night2.png)](evidence/harbor/night2.png)

[↑ District atlas](#district-atlas)

</details>

<a name="stop-3"></a>
<details>
<summary><b>03　Deepcore Mines</b>　·　Field note and night view</summary>

Follow the silver rail and look for white chalk marks. They tell you where the air is safe.

[![Deepcore Mines after dark](evidence/harbor/night3.png)](evidence/harbor/night3.png)

[↑ District atlas](#district-atlas)

</details>

<a name="stop-4"></a>
<details>
<summary><b>04　Flooded District</b>　·　Field note and night view</summary>

At the clinic, look for the green ring near the water. With Jun nearby, you can board the water bus to the Causeway.

[![Flooded District after dark](evidence/harbor/night4.png)](evidence/harbor/night4.png)

[↑ District atlas](#district-atlas)

</details>

<a name="stop-5"></a>
<details>
<summary><b>05　Frost Peaks</b>　·　Field note and night view</summary>

Look for scarlet shelters with a gold ring on the floor. Plan your next climb from inside.

[![Frost Peaks after dark](evidence/harbor/night5.png)](evidence/harbor/night5.png)

[↑ District atlas](#district-atlas)

</details>

## Field gallery

[![Jun calls in as the rover reaches the flooded clinic](evidence/signal/quay.png)](evidence/signal/quay.png)

| [Climb](evidence/signal/climb.png) | [Drone control](evidence/signal/slate.png) | [Snow tracks](evidence/signal/snow.png) |
|:---:|:---:|:---:|
| [![Ladder](evidence/signal/climb.png)](evidence/signal/climb.png) | [![Drone slate](evidence/signal/slate.png)](evidence/signal/slate.png) | [![Frost Peaks](evidence/signal/snow.png)](evidence/signal/snow.png) |

<details>
<summary>Meet the crew at Haven · Rescue spoilers</summary>

| Sela | Olan | Jun | Nima |
|:---:|:---:|:---:|:---:|
| [![sela](evidence/signal/sela.png)](evidence/signal/sela.png) | [![olan](evidence/signal/olan.png)](evidence/signal/olan.png) | [![jun](evidence/signal/jun.png)](evidence/signal/jun.png) | [![nima](evidence/signal/nima.png)](evidence/signal/nima.png) |

</details>

## Controls

| On foot and in the rover | Key | Equipment and navigation | Key |
|---|---|---|---|
| Move or drive | <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | Launch or recall drone | <kbd>Q</kbd> |
| Run | <kbd>Shift</kbd> | Scan | <kbd>F</kbd> |
| Interact, board or exit | <kbd>E</kbd> | Dispatch | <kbd>M</kbd> |
| Return to a safe pad | <kbd>R</kbd> | Pack | <kbd>Tab</kbd> |
| Pause and save | <kbd>Esc</kbd> | Offline ATLAS | <kbd>T</kbd> |

<details>
<summary><b>Accessibility, Spanish radio and graphics</b></summary>

- **Controls and motion** includes independent axis inversion, sprint toggle, adjustable dead zones and reduced motion.
- **Sound, speech and display** offers text scaling up to 200%, independent audio buses and night mix.
- **Mission radio captions → Español** translates 36 mission exchanges and five arrivals. Other text remains English. Replay messages from **Recent captions**. Speech uses available device voices.
- **3D rendering** cycles through Native, Balanced and Performance. Try Balanced on integrated graphics.

</details>

## Build from source

Open [game/project.godot](game/project.godot) in Godot **4.7.2 stable** and press <kbd>F5</kbd>. For a pinned Windows setup, run these commands in PowerShell 7 with Git installed.

```powershell
git clone https://github.com/KRAZATEC/exile-zero-frontier.git
Set-Location exile-zero-frontier
./tools/prepare.ps1
./tools/build.ps1 -TestOnly
./tools/build.ps1 -ExportOnly
```

The preparation script downloads the pinned editor and export templates and verifies their hashes. The Windows export goes to `build/Signal/`. Android export requires a configured SDK and JDK. Prebuilt packages are on the [release page](https://github.com/KRAZATEC/exile-zero-frontier/releases/tag/v0.22.0).

| Explore the source | Start here |
|---|---|
| Campaign flow and checkpoints | [Director](game/campaign/director.gd) · [Ledger](game/campaign/ledger.gd) · [Storage](game/campaign/storage.gd) |
| Terrain and travel | [Roads](game/campaign/road.gd) · [Shuttles](game/link/network.gd) · [Streaming](game/crosswind/terrain.gd) |
| Audio and translation | [Mixer](game/production/radio.gd) · [Spanish](game/signal/spanish.gd) · [Recording inventory](docs/signal-cues.csv) |
| Verification | [Tests](game/tests) · [50 transfers](tools/regional_soak.gd) · [Coverage](evidence/signal/coverage.md) |

## Release status

**Signal is a development preview.** The campaign, previous-version save upgrade and archive checks passed. Frame times still exceed the desktop target in several scenes. Continuous district traversal, recorded performances, full localization and Android release qualification remain open.

[Signal notes](docs/signal.md) · [Test evidence](evidence/signal/coverage.md) · [Godot notices](licenses/Godot.txt) · [Asset provenance](licenses/provenance.csv) · [Back to first shift](#first-shift)
