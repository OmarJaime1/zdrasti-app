# Confirmed product decisions
Recorded 2026-12-23 from the founder's design preference selection.

| ID | Decision | Status |
|---|---|---|
| D-001 | Cozy visual style | Confirmed |
| D-002 | Primary audience: adults and foreigners living in Bulgaria | Confirmed |
| D-003 | Adventure map is the home screen | Confirmed |
| D-004 | Balanced learning and gaming | Confirmed |
| D-005 | English and Spanish instruction at launch | Confirmed |
| D-006 | Flexible 5–15 minute learning sessions | Confirmed |
| D-007 | Kuker is cute, playful and occasionally funny | Confirmed |
| D-008 | XP, achievements and cosmetic unlocks | Confirmed |
| D-009 | Music and sound effects individually adjustable | Confirmed |
| D-010 | Seasonal themes as well as light and dark | Confirmed |
| D-011 | Kuker sleeping mode visibly indicates offline status; offline study remains available | Confirmed (2026-12-27) |

Interpretation/proposals (not additional confirmed owner decisions): no separate soft currency in initial scope; direct optional cosmetic purchases remain part of the product vision. Learning audio is a separate control from effects/music. Navigation labels, responsive breakpoint, exact colors, font, art, theme schedule, XP thresholds and prices remain subject to testing. Seasonal styling should be an optional overlay, independent of accessibility/brightness choices. Do not equate paid subscription with access to core courses.

Prior agreed vision: free reviewed offline structured courses, paid personalized AI teacher, original customizable chibi Kukeri, Bulgarian country overview -> CEFR worlds -> regional chapters -> lesson nodes, chapter and world assessments, practical language first. Legacy implementation/content replaceable. No artificial deadlines. See PRODUCT_BIBLE.md.

## DEV-001 implementation choices pending review

Keep the new package in `app/` with provisional identifiers `org.example.zdrasti_preview` (Android) and `org.example.zdrastiPreview` (iOS). Use Flutter Material and generated ARB resources. Store selection, locale and brightness in the shell for the session. Revisit persistence in UI-001. Switch to a scrolling sidebar at 800 logical pixels. Use icons with tooltips and semantic labels on compact phones or at larger text scales.

## UI-001 provisional choices for review

- Keep the 800 logical pixel sidebar breakpoint. The chapter panel switches to adjacent cards at 740 pixels of available content width. The original painted Sofia postcard is illustrative only.
- Store one versioned JSON snapshot under `zdrasti.preferences.v1` with SharedPreferencesAsync. Queue writes per app instance to preserve edit order. Only non-sensitive preferences belong here. Multiple browser tabs can still overwrite each other's changes.
- The interface locale controls navigation and actions. The independently selected instruction locale controls the question, answers and feedback. Both start in English.
- Keep the unreviewed directions preview (`a1.sofia.directions.metro.v1`) in memory. Back preserves the attempt, Finish clears it. No learner record is created. This narrows the broader design brief to UI-001.

## KUK-001 provisional companion approach

- Use an original Flutter CustomPainter in a square 260-unit coordinate system. Named pivots attach the head, hat, paw, bag and bell. A repaint boundary isolates the illustration. One component serves the playground and the lesson. The art is temporary and uses no imported assets.
- Each view owns a lightweight reaction controller. A new trigger cancels the previous two-second expiry. Reconnecting clears the cap immediately and wakes a resting companion. An ongoing reaction keeps priority. The shell shares the simulation flag with the sample when opening it. Only compatible fur, sash and head IDs enter the existing ordered preference snapshot.
- Rest uses two bounded breaths in five seconds, with a blink when awake. Reduced motion renders the chosen pose directly. The state still expires to rest without an animated transition.
- Flutter keeps this small experiment dependency-free beyond the existing stack. Consider Rive if artist-authored interpolation and state machines justify an asset pipeline and runtime. Consider Flame if many interacting sprites need coordinated updates in a scene. Compare frame times, memory, startup, binary size, battery use, attachment fidelity and authoring effort on target devices before switching. None of those costs have been benchmarked.

## MAP-001 provisional map choices

- Keep the immutable stop definitions and prerequisite validation in map_graph.dart. Stable IDs and optional path bends connect the demo route. The country outline, city choices and sequence are illustrative and await owner and curriculum review. The only completion events are a successful directions Finish and explicit technical checkpoint confirmation.
- Use the existing ordered preference queue with an optional versioned map object. Store region, selected ID and eligible demo completions only. Recover valid prerequisites before dependants. Attempts, camera, list mode and movement stay in memory.
- InteractiveViewer handles bounded gestures. CustomPainter draws terrain and routes, with semantic Flutter controls above it. The same selection and details drive the accessible list. Animate the equipped rig for 500 ms between connected eligible stops. Snap on jumps, interruptions or reduced motion. No continuous map ticker.
- This small graph benefits from Flutter widget focus and semantics. Reconsider Flame only after profiling much larger scenes or multiple independently moving characters. A game loop could simplify those updates but would need separate accessibility and lifecycle work. No engine comparison benchmark was run.

## OFF-001 — provisional implementation of D-011

- One monitor owns an initial asynchronous check, a subscription and resume checks. Newer events invalidate pending checks. Web reads navigator.onLine and listens directly for browser online/offline events with cancellation. Native uses connectivity_plus for interface changes. Neither probe contacts an internet service. A captive portal, DNS failure or blocked endpoint can coexist with a detected network. Test limited reachability by blocking a destination while leaving the interface up. Future requests must handle their own failures and timeouts.
- Sleep is derived at render time. The shared network signal updates both the shell and pushed lesson. Reactions remain per-view. No connectivity or cap field enters the saved outfit. A compiled version-one demo manifest gates the single existing sample by ID and instruction language. The existing ordered local snapshot remains the only progress store. Active answers remain in memory.
- Flutter 3.44.9 emits a deprecated worker stub. A Node packaging step after the standard JS release build supplies local SDK Roboto fonts and license, a fixed list of shell assets and an integrity-checked service worker. CanvasKit runs locally. No remote font or renderer is required. Preparation runs independently of startup. A versioned, scope-specific cache is installed atomically. Old clients keep their worker until closed. Activation removes only obsolete caches in that scope. No forced refresh, runtime response collection, backend or pack downloader.
- The packaged web release requires a dedicated secure origin and browser storage. Readiness is a startup check of the active cache entries, not a guarantee against later eviction. Native packaging and device behavior remain unverified.
