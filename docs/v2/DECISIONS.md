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

## LRN-001 — draft lesson and local attempts

- The version-one demo envelope retains its pack ID and map reference. The lesson ID a1.sofia.directions.metro.v1 remains stable to keep MAP-001 links intact. Revision 2 replaces the original question with four exercises for objective a1.sofia.where. Prior completions remain demo stops only. No human review, certification, proficiency or publish path is implied.
- Compile a typed fixture into the existing application bundle. This puts the data inside the integrity-checked main.dart.js on web and avoids extra downloads and runtime JSON parsing for a single draft. The manifest checks schema, version, provenance, draft status, locales, target and content reference. Dart types constrain exercise kinds and bilingual records. Immutable ordered lists define item order and option identities. Runtime validation checks translations, accepted variants, unambiguous options, token and pair coverage, unique IDs and prerequisites. Dependencies must precede their dependents, which excludes cycles. Editing an item requires a lesson revision bump.
- Pure Dart evaluation compares choice IDs and one-to-one matching IDs aligned with ordered stems. Order inputs require a permutation of distinct IDs and compare displayed tokens so identical repeated words can exchange positions. Written input is limited to 80 UTF-16 code units. Trim and collapse whitespace and compose Bulgarian и plus breve or grave, including capitals. This is limited canonical handling. The draft opts into lowercasing and ignoring one trailing question mark. Accept only the explicit short question or the polite variant with its comma. Keep diacritics, script and other punctuation significant. No transliteration, fuzzy matching or network grading.
- The existing ordered local snapshot now includes an optional schema-one attempt with lesson ID/revision, current item ID, previous IDs and responses, current input and checked flag. Restore replays each answer and derives correctness and recap. Invalid or obsolete attempts fall back to a fresh start independently of the map and outfit. No trust boundary or anti-tamper guarantee is claimed for local data. Answers stay on this device in ordinary preference storage. Enter practice text only.
- Continue prioritizes an unfinished replay. Back pauses. Confirmed lesson restart clears the current responses. Confirmed map reset clears the attempt and demo route together. The runner emits a single typed outcome from recap. Shell checks identity and revision and queues completion and attempt removal in one snapshot. Failed writes show a warning and in-memory progress may outlive the last durable snapshot. No cross-tab coordination, cloud synchronization or new storage dependency.

## GAME-001 — Sofia practice route

- Keep the compiled typed runner. sofia.dart owns the internal draft data. The graph maps stops to stable content IDs. DemoPack validates a complete ordered route against the pack, including guardian placement and prerequisite edges. Missing or incompatible packs disable entry. No runtime download or new dependency. Exercise order and existing conservative written normalization remain deterministic.
- Map version 2 records completed node IDs with lesson revisions. Rebuild the eligible prefix in chapter order and reject stale revisions and missing prerequisites. A typed Finish must reference the actual bundled lesson, the active session and the eligible stop. Finish queues the cleared attempt and updated chapter in one preference snapshot. Replays preserve earlier practice completion. This is local progress without a secure scoring boundary.
- A version 1 map and any associated LRN-001 attempt are kept under legacyDemo on the next ordered write. The new route starts at greetings. No legacy stop or answer grants credit. A notice explains the fresh start. Reset keeps the archive and unrelated preferences. Only one active chapter attempt is retained. Continue resumes it, even during replay. Switching to another eligible lesson requires confirmation. Corrupt or incompatible current attempts are discarded independently of valid settings and progress.
- The chapter is a schematic walk. Two optional discoveries never gate progress. A permanent recap card and trophy mark guardian completion without awarding currency, mastery or access to A2. Existing real network hints and the temporary cap are unchanged. Formal assessment and publication remain subject to separate review.

## REW-001 — local practice rewards under D-008 and D-011

- Version 1 stores only unique milestone IDs under rewards in the existing ordered preference snapshot. Each reward uses its stable stop ID in sofia_ids.dart, independent of the current content revision. Pure Dart rules in rewards.dart define XP and historical prerequisites explicitly. Restore inspects at most 64 entries, ignores invalid IDs, duplicates and unsupported formats, and keeps only recognized milestones with their prerequisite chain. Stored totals and unlock flags have no authority.
- Each lesson earns 20 XP once. The guided guardian earns 50 once. The chapter maximum is 150 XP. Achievement IDs achievement.first_steps, achievement.finding_feet and achievement.sofia_explorer represent one distinct lesson, three distinct lessons and all five plus guardian. Sofia Explorer grants sash.sofia_gold. All six starter variants remain free. A locked sash falls back to the starter red on restore without changing the saved head or fur. Gold is never auto-equipped.
- On upgrade, reconcile the validated map version 2 completion prefix with the independently validated history. Save added IDs silently, preserving valid attempts, settings, outfit and old demo archive. Archived MAP/LRN data and stale or unreachable map entries contribute nothing. A valid historical ledger survives a current lesson revision change or chapter reset. Only current map and lesson rules control study access. Reset clears the route and attempt while retaining rewards and outfit.
- The existing typed Finish path checks the active recap and bundled lesson identity. Award only a newly added eligible stop missing from history. Queue the new map, cleared attempt, outfit and ledger together. Inline feedback is transient and dismissible. A failed write leaves session state and the storage warning visible. The offline cap remains a temporary layer.
- These provisional amounts and names support owner playtesting. XP cannot be spent and conveys no CEFR status, grade or account entitlement. Storage is local, with no tamper resistance, cross-tab arbitration or guarantee against site data loss.

## KUK-002 — local wardrobe proposal under D-007, D-008, D-010 and D-011
Keep one compiled catalog and derive ownership from existing validated achievement history. Use typed collections, slots and painter keys to prevent unsupported external entries. Validate the built-in entries and localized text in tests. Version the catalog independently of the unchanged preferences snapshot. Restore after reward reconciliation, defaulting only invalid slots. The preferences setter rechecks the entire outfit, including attempts to assign a locked preview. Preserve the existing ordered writes and storage error indicator.

Use one transient candidate in the Kuker page so applying one piece cannot commit other changes. The map and lesson continue to read the saved outfit. No additional inventory, calendar, service, entitlement or learning gate. See KUKER_SYSTEM.md for IDs and provenance.

## ASM-001 — optional internal practice check

Use an immutable typed draft definition with ordered lesson references, objective coverage, bilingual labels and a fixed form revision. Reject invalid definitions at construction. Reuse the exercise input controls and deterministic validation. Only the guided runner adds hints and immediate evaluation. Independent practice locks and advances on Submit or confirmed Skip, permits Back to pause, and requires a separate final confirmation after the count summary. The companion follows network state alone.

One point for a completely correct answer. The provisional Sofia target requires both 8/10 overall and at least 1/2 for each objective. Recommend the corresponding guided lesson for any missed item. Return through the existing lesson switch confirmation. An AssessmentResult never enters the guided Completion or reward paths.

Optional schema 1 assessment and latestAssessment fields share the existing ordered snapshot. Validate eligibility from current map progress, identity, revision, ordered response IDs, skips, input bounds and current position. Recompute results from responses. Keep one previous result during a retake, replace it and clear the active check in one write at Finish. Resume an active check instead of discarding it. A confirmed chapter reset removes both fields and the guided attempt, retaining rewards, outfit, settings and legacy data. No result is inferred from old snapshots or the guided guardian. Bump form revision for any item, eligibility or scoring change.

## D-012 — functionality first, parallel creative direction
Confirmed by owner: continue functional development without waiting for final artwork. Maintain modular mascot layers, stable cosmetic IDs, map and learning separation; creative direction may progress independently, with approved specifications committed before isolated implementation. AUD-001 is next. Proposed follow-ups are Study, revision, scalable content and A1 expansion. No simultaneous conflicting implementation tasks or extra paid usage. Final voice/music, visual assets and human curriculum review remain open.

## AUD-001 — local audio prototype under D-009 and D-011

Pin one direct playback plugin, [audioplayers 6.8.1](https://pub.dev/packages/audioplayers/versions/6.8.1) (MIT). Its federated implementations cover web, Android and iOS, with local sources, gain, release modes, completion streams and disposal. The lockfile adds 25 packages including platform adapters and path-provider support. Web loads the entire small WAV from the Flutter bundle into the plugin’s data URI player. Native uses the asset cache with an empty prefix. No streaming, Range handling, external media, microphone or runtime synthesizer. Package only the five explicit filenames, verify matching source and release bytes, then use the existing integrity and atomic worker installation. See [audio inventory](AUDIO.md).

A shell-owned controller creates a disposable player per request and checks ownership across awaits. A cancellable ten-second watchdog covers startup. Foreground audio silences the opted-in loop, speech replaces effects, and checks always use the same tap. Music starts only on explicit Play. Backgrounding or entering independent practice stops everything with no automatic resume. Network state remains separate. Only existing guided contexts have speech links. Study state is temporary and uses the existing evaluator without progress writes. The optional speech, muteSpeech and musicEnabled fields default to 60%, unmuted and off. Prior music and effects preferences keep their meaning.

## STD-001 — Latin-script bridge (owner direction)
Owner wants fun, useful alphabet learning with Latin equivalents and attention to misleading letterforms (including Bulgarian-style т resembling Latin m and Ц). Implement official transliteration separately from localized approximate sound explanations. Correct examples: Ц represents t+s; Cyrillic м is m, while some Bulgarian-style glyphs for т look like Latin m. Do not conflate script spelling and pronunciation, use Russian-specific mappings or require final art/audio. Grouping, practice mechanics and catalog size are provisional proposals for playtesting. Keep Cyrillic primary; retain optional transliteration as a scaffold. See STD-001 and AUD-002 release gate.

### STD-001 implementation

Study ships as immutable Dart data inside the integrity-checked release. Both word views use the same entries. Alphabet examples support forward transliteration only. No reverse mapping of ambiguous spellings. Latin help starts off and can be removed at any time. Explicit lookalike quizzes use unique mappings. Other practice stays in Cyrillic until learners choose an answer.

Study reuses the exercise evaluator and tap controls without creating lesson or guardian attempts. Checking a letter round records exposure even on a miss. The optional study record in the existing local snapshot stores a Boolean and up to 30 unique known IDs for the current teaching revision. A stale revision drops coverage and retains valid spelling preference. Chapter reset leaves both intact. Searches, open cards and partial quizzes are temporary. No scheduling, rewards or course gates.

Keep the existing audio demo isolated from new entries. Future reviewed clips can be associated by stable Study ID under AUD-002. There is no new media, dependency, remote typeface or worker exception. Original three-line shape illustrations supplement device-dependent glyphs.

## REV-001 — provisional revision policy
Proposed simple bounded offline schedule (1, 3, 7, 14, 30 days after independent correct due responses; miss/explicit review skip resets to 10 minutes). Early correct and immediate retries do not promote. Capture actual Study first-check outcomes by exact card identity; prior exposure, map completion and guided/assessment outcomes are not assumed to be card mastery. Optional short sessions, no XP, streak or gate. Persist separate validated schedule, preserve it across chapter reset. Existing Study catalog is the source; future explicit guided mappings belong to scalable curriculum work. All intervals and review wording are provisional, not validated retention predictions. See REV-001.

### REV-001 implementation · policy 1

Use the immutable Study inventory and existing single-choice evaluator. Each letter or entry is one card keyed by its original ID, regardless of where it appears. Recognition evidence is provisional. The schedule makes no inference about productive recall or proficiency.

- Capture the first valid check only. Spot and lookalike questions target one letter. Case matching compares each stem with the selected ID at the same position. Vocabulary and sign questions target one entry. A round token survives retries and a generation check drops stale UI actions. Save matched results and exposure in one ordered snapshot. Merely opening a card, showing a meaning, navigating away or changing settings yields no evidence.
- Stage 0 follows a miss or explicit Review skip, including early practice. Revisit after 10 minutes. A first correct response or a correct response at or after the deadline advances one stage, capped at 5. Stages 1–5 use 1, 3, 7, 14 and 30 elapsed UTC days respectively. Early success leaves the schedule untouched. These playtest intervals await pedagogical validation.
- Due order is ascending stage, then earliest deadline, then stable ID. A separate starter queue interleaves unseen letters and phrases. Explicit early practice offers scheduled future cards by nearest deadline. Each session freezes at most ten distinct cards. Refresh on entry, session exit, resume and every 30 seconds in the foreground while choosing. No background job. Device time can move deadlines closer or farther away. Correct the clock if inaccurate. Free practice remains available and a miss schedules from the current instant.
- The optional revision object stores schema 1, policy 1 and at most one row per known ID. A row holds content revision, stage, UTC epoch milliseconds for observation and due, and success. Validate deadlines against the stage interval. Ignore stale or malformed rows independently and reject unknown versions locally. Old saves start empty. Incompatible content loses only its affected rows. Exposure and chapter reset remain independent. No session resume or raw answer log.
- Feedback can show optional Latin spelling after submission. No reward, audio, lesson or assessment events are generated. Guided content would need explicit exercise-to-card mapping in a separately scoped task. Existing assessment recommendations remain independent.

## LRN-002 — proposed content architecture
Use one validated typed, compiled curriculum registry and per-chapter modules. Keep canonical identity/revisions and current save compatibility. Parameterize route/progress domain with two-chapter test fixture; Sofia-only presentation adapters can remain until A1-001. Authoring templates and actual runtime-derived validation/review inventory precede expansion. No CMS, remote packs or new playable content yet. Narrow explicit guided choice-to-Study links provide provisional first-check recognition evidence under policy 1, with persisted retry/hint guards and conservative legacy migration. No assessment inference or claim of retention/proficiency. These are engineering scope choices, not human content approval. See LRN-002.
