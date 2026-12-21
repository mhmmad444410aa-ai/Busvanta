# Development lessons

| Defect | Cause | Change and regression check |
| --- | --- | --- |
| Pavement and roofs lost colour | Direct and ambient lighting too strong | Rebalance energy and compare the yellow roof, windows and kerb in portrait renders. |
| Crossing parked buses | Departure ran along the bay row | Use a separate through lane and reserve the bay until boarding completes. Replay three modes with the runtime rules. |
| Overlay hid home street | Full-width navigation background | Extend the road mesh and leave button hit areas transparent. Check both rows in Arabic. |
| Arabic stage pins missed road | Changing layout direction repositioned controls after assigning coordinates | Use text direction within buttons and project stops directly from world coordinates. Test selecting stop three. |
| Some sorting seeds failed generation | Reverse moves excluded consolidations and singletons | Permit reversible actions, exclude immediate reversal and replay the witness for every seed. |
| Empty menu after icon refactor | Name conflict with a Godot built-in and wrong argument count | Correct function signature and test actual pointer input through Play and game selection. |
| Headless tap missed button | Test assumed fixed viewport offset | Offset HUD taps by the live control transform. |
| Android template rejected export | Missing texture setting and unsupported SDK overrides | Enable ETC2, retain template SDK defaults, verify manifest in built APK. API 36 still needs another export configuration. |
| 16 KiB test rejected the ARMv7 runtime | The initial ELF check required identical alignment from both ABIs | Check every ARM64 LOAD segment for at least 16 KiB and retain separate 4 KiB checks on 32-bit ARM. Record all offsets. Device startup remains unverified. |
| Decorative fountain spray passed through plaza landmarks | Jet meshes were still visible underneath new models | Hide the jets except in the fountain theme and instantiate each motif in the test runner. |
| Level map allowed skipping challenges | Selection previously accepted any index | Check the sequential completion frontier inside play_level. Tap a locked pin, solve one map, reload, and verify stage two opens with other modes still locked. |

## 0.4.0
- Lateral sliding came from switching axes at the dock. Use arc-length sampling and tangent steering through the approach and departure. Check both turns in the inspect clip.
- Boarding used a fixed time and the vehicle centre. Target the door and animate successive walkers with distance-based steps.
- Achievement totals resembled clickable buttons and mixed RTL fractions. Use separate counters, medal rows and progress tracks. Check Arabic screenshots after atlas changes. The gold medal cell includes a sliver of the crown, masked at the cell edge.

## 0.5.0
- GDScript can report a runtime error and still exit successfully. A numeric title comparison failed for language names. Guard it by type and reject logged errors from the menu suite even on zero exit.
- The packed body material discarded transparent glass and lamp emission. Keep these parts outside the static shell and include seat count in the geometry cache key.
- Combine drain geometry into a single mesh. Review the fixed-step recording separately from physical device benchmarks.

## 0.6.0
- The old fixed camera put the rear row behind tool buttons on wider viewports. Scale the horizontal span with the expanded canvas width and keep the real tap regression.
- Close bay spacing caused a rear corner to cross the neighbouring bus envelope. Increase bay pitch to 3.98, move the approach lane to -3.30, and test oriented rectangles through entry and departure at 0.08 world unit intervals. Sampling covers bus footprints, not roadside scenery.
- Move construction pads and the station camera with the extended promenade. Keep the rear escape lane free even at full station progression.

## 0.7.0
- The two arcade modes used fixed horizontal camera spans and fixed hit areas. Scale the view with expanded canvas width and test every pad centre after each scene change.
- Ferry deck geometry now includes occupancy lights. Include occupancy in the mesh cache key. Use separate child nodes for changing legal destinations.
- The garage shutters used to snap shut after a mismatch. Animate both shutters in parallel and block input until both have closed. Check a repeated tap, a mismatch and every pair.

## 0.8.0
- Input was discarded for the full arrival and boarding sequence. Store only one optional next selection, evaluate it against the predicted board and recheck after the solver. Repeated taps cancel. Never start two movements concurrently.
- A high camera concealed faces under cap brims. Rotate the face at its own pivot, shorten the brim and key the packed mesh by accessory and route. Keep colour and hatch marks.
- Garage numbers are positions. Bus roof letters identify pairs independently of paint. Use a separate cache key for the pair roof.
- The accelerated headless queue exercise exited with WAV playback still active. Verbose logging showed only audio playback resources. Allow 1.2 seconds of wall time with the event loop active before quitting the test. The rerun passed with no leak warning.

## 0.9.0
- An atlas sunburst was not legible as a star at small sizes. Use one five-tip gold shader for gameplay, results, map and totals. Inspect it in both earned and missing states.
- Water ripples repeated beyond the ten islands. Clamp the nearest row and mirror the stagger when the page changes.
- Separate the chassis ID from paint and keep it in the mesh key. Physical envelopes measured up to 1.4821 and 0.8279 world units from the pivot. Check six bodies at build time and run clearance samples using 1.49 by 0.83 half-extents, with 1.13 for compressed length.
- One rotor loop shadowed the passenger index. Use an independent rotor index. Check the real-time ferry transfer as well as the fast solver.
