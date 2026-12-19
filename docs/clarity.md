# EXILE · Clarity 0.19

[Player guide](playing-clarity.txt) · [Previous preview](threshold.md)

## Controls and captions

Campaign and Pause now both offer Controls and motion. Look inversion, input sensitivity, stick dead zone, sprint and crouch options are saved in local preferences outside campaign slots. The field legend reflects the current device and shortcut choices. Existing movement bindings have priority. Defaults are restored separately for field shortcuts and movement. Pause, menu navigation and ATLAS keep dedicated controls.

Sound captions are optional. The history keeps up to 40 recent messages in memory and is cleared when starting or loading a profile. Long notices can continue across several screens. Selecting a history entry uses installed system narration when enabled. The touch layout respects the mobile display safe area. The gameplay view and new menus were inspected in a 1280 × 720 capture.

## Reproduce

Use isolated application data. Run Godot 4.7.2 with `--headless --path game --fixed-fps 30 --script res://tests/clarity.gd`. The [input tests](../game/tests/clarity.gd) cover conflicts, persistence, inversion, sprint and crouch, touch geometry and history. The [focus test](../tools/focus_walk.gd) sends directional pad events through the viewport, checking that the center of each focused control is in the scrolling region at 100%, 150% and 200%. It covers four menus. Use the absolute script path with the same headless command.

The workspace keeps logs and captures in evidence/clarity. Build with tools/build.ps1 -Android. tools/upgrade.ps1 uses the retained 0.18 source archive. Package with tools/package.ps1 and verify with tools/verify_clarity.ps1.

## Remaining work

Screen coverage is partial. Physical controller, touch, cutout, no-color, audio-off and assistive technology validation remain open. The sound descriptions cover selected cues. Full localization, voice performances, mixing, final animation and environment work, continuous regional travel, campaign duration and pacing validation, physical-device performance, independent QA, rights review and production signing are pending. The Android package is debug-signed.

