# EXILE · Signal 0.22

[Player guide](playing-signal.txt) · [Previous release](link.md) · [Voice recording inventory](signal-cues.csv)

## Regional travel

A mission briefing, shuttle preview or the first two legs of the clock mission can request the next terrain. Once terrain loading finishes, the game builds one 64 m scenery cell per process frame on a detached road. The detached route has no active physics bodies in the current world. A destination or seed mismatch discards it. Confirming early completes the remaining work synchronously. The route attaches before the yard and actors spawn. Returning to title releases the spare road.

This reduces the work left at departure. District handoff still constructs the destination yard and moves the player at a checkpoint. There is no measured guarantee of hitch-free continuous travel. Ground, skyline and track construction still need separate frame-time profiling.

## Rendering

3D rendering cycles between native 2x MSAA and 80% or 70% resolution without MSAA. The interface remains at display resolution. A local preference preserves the selection. The default is Native on desktop and Balanced on mobile.

## Sound and captions

Under Sound and display, Mission radio captions switches between English and Spanish. It covers the 36 keyed transmissions and five district arrivals. Transcript and log entries keep their original text for save compatibility. The interface, instructions, extra barks, journal and opening remain English. Voice settings use a matching local take when installed, then a matching device voice, then an English device voice if needed. Captions work without narration. Character lines route through Dialogue and ATLAS through Radio for imported audio. System narration runs outside the engine mixer.

Run Godot headless with the game project and tools/signal_cues.gd to regenerate the CSV. Every row gives the expected project path for a non-looping Ogg Vorbis take. Retain the 48 kHz source master separately. The two-speaker exchange is one take per language. The runtime releases the previous recording on interruption. Dialogue ducks the music and motor channels. Foley and Machines interpolate between different room sizes and reflection levels by district and interior.

## Art and motion

Station lights hang from overhead cable runs. Side markers repeat the district number. Open faces have layered irises, highlights, cheek contours and ears. Workshop residents blink and shift their gaze. Idle suits shift their weight. Cold suit exhaust expands and dissipates in Frost Peaks. Reduced motion disables these new movements.

## Verification and open scope

The signal test checks route staging, cancellation, adoption, caption coverage, voice fallback, acoustic targets and reduced motion. The pilot test checks both clock transfers and caption retention. The source archive checker compares the extracted files against build inputs and runs production and signal tests. The upgrade rehearsal uses the Link 0.21 package, an isolated profile and prior-file digests.

This is a development build. The recording inventory, broader translation coverage, continuous region traversal, final character and environment art, remaining motion clips and the mastered soundtrack are unfinished. The automated route uses controlled positioning. It does not measure an uninterrupted real-time playthrough or certify accessibility, mobile performance or distribution readiness. The APK uses development signing.
