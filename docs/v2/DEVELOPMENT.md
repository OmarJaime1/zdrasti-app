# Developing Zdrasti 2.0

DEV-001 lives in `app/`. Run commands there. Leave `zdrasti_flutter/` and the existing backend untouched. No environment file, account, API key or service is required. Initial SDK installation, package resolution and web artifact downloads require internet.

## Windows setup

Tested with Git 2.56.1.windows.2, Flutter stable 3.44.9 (6b182d2c) and bundled Dart 3.12.2. Install Git for Windows and Chrome. The pinned release tag can show as `[user-branch]` in Flutter doctor. Open a fresh PowerShell window. For a new installation only, run the following and add the same bin directory to the user PATH for subsequent sessions.

```powershell
git clone --branch 3.44.9 --depth 1 https://github.com/flutter/flutter.git "$HOME\flutter-3.44.9"
$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"
```

From the repository root on a feature branch based on v2, run

```powershell
git --version
flutter --version
dart --version
flutter doctor
Set-Location app
flutter pub get
flutter gen-l10n
flutter run -d chrome --web-port 8731
```

Edit both ARB files in `lib/l10n/` and regenerate after translation changes. Generated Dart localization sources are excluded from version control. The SDK pins the compatible intl version. Material components come from Flutter. cupertino_icons supplies the adaptive icon font requested by the web compiler.

## Checks

From `app/`, run

```powershell
dart format --output=none --set-exit-if-changed (Get-ChildItem lib/*.dart).FullName test
flutter analyze
flutter test
flutter build web
```

Formatting covers handwritten Dart. The PR workflow repeats these checks on Linux for changes to the new package or workflow targeting v2. It does not publish artifacts or test devices.

Android requires Android Studio, a compatible JDK, Android SDK and command-line tools. Review licenses with `flutter doctor --android-licenses`, check `flutter doctor -v`, then use `flutter build apk --debug`. For iOS use macOS with Xcode and the iOS simulator installed and run `flutter build ios --simulator`. Use `flutter devices` and `flutter run -d <device-id>` for device checks. Identifiers are provisional. Do not use this scaffold for distribution.

## DEV-001 review

Acceptance scope is the independent scaffold, responsive five-destination navigation, localized prototype and demo route, session language and brightness controls, and repeatable checks. See [the task](tasks/DEV-001.md) for boundaries. Files include the three platform runners, package configuration, shell, ARBs, widget tests, PR workflow and v2 tracking documents.

UI-001 adds persistent preferences and screen refinement. The map and companion remain placeholders. No browser offline reload, native typography review, real lesson, paid integration or production readiness is implied.

### Local results on Windows

Flutter 3.50.4 with Dart 3.14.4 initially reported versions but dartvm.exe disappeared twice. The pinned 3.44.9 SDK above worked without changing security settings.

- Package resolution and localization generation passed.
- Formatting passed for two files with zero changes. Analysis found no issues.
- All five widget tests passed, including demo navigation and back, all destinations at 320 x 568 and 1280 x 800 at 200% text, language and selection through resizing at 150%, and brightness changes.
- Release web build passed in 40.6 seconds with a successful Wasm dry run. The final build included both icon fonts. No interactive browser session or offline reload was tested.
- Flutter doctor detected Chrome. Android SDK missing, so no APK build. iOS requires macOS and Xcode. Missing Windows desktop tooling does not affect the requested targets.

## UI-001 review

Reuse the SDK by running `$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"` in PowerShell. Use the commands above from the project root and keep the Chrome port fixed. Browser storage belongs to the current origin (scheme, hostname and port) and browser profile. Private sessions, clearing site data or blocked storage can remove or prevent saves. A missing or malformed snapshot falls back to defaults. Storage failures show a warning. There is no account, sync or offline reload guarantee.

1. In Adventure, select Bulgaria, A1 and Sofia. Use Back to go up a level. Resize across 800 logical pixels. The selected destination should stay active.
2. Open Profile. Choose Spanish explanations and English interface, enable winter, select dark mode and set reduced motion. Adjust music and effects separately. Reload on the same origin and verify the preferences. Playback and instructional audio are deferred.
3. Continue to the sample. Choose a wrong answer, check, go back and resume. Retry with the metro answer and finish. The 5–10 minute estimate applies to a future lesson. Attempts end on Finish or app restart. Persistent lesson resume, offline content, real maps, character assets and live AI are outside this task. All translations and the sample need native-speaker and pedagogical review.

The change covers app/lib (entry point, shell, theme, preferences, destinations, adventure, scene, lesson and ARBs), app/test/shell_test.dart, pubspec and lockfile, web title, app workflow and v2 documentation. Generated localizations stay out of version control.

### UI-001 evidence on Windows

From `app/`, `flutter pub get` and `flutter gen-l10n` succeeded. The formatting command above checked nine handwritten files with zero changes. `flutter analyze` found no issues. `flutter test --reporter expanded` passed all 12 tests. `flutter build web` passed in 57 seconds including the Wasm dry run. Run checks inside the new package. A separate repository-root analysis also picked up unresolved legacy dependencies.

Chrome inspection covered the release build at desktop width in English and Spanish, light and dark themes, and a 360 × 700 embedded viewport. Spanish and dark mode survived a fresh app load on the same origin. English answer choices and feedback appeared alongside Spanish controls. The postcard was clipped to its own bounds after inspection. Widget coverage includes 320 × 568 and 1280 × 800 at 200% text, tablet navigation, keyboard selection, selected semantic and target-size guidelines, color contrast, storage restoration and ordered writes. No full screen-reader audit or physical phone test. Android SDK unavailable and iOS requires macOS and Xcode.

## KUK-001 review

Run the existing Chrome command above and open **Kuker**. Use Wave, Celebrate, Encourage and Think in quick succession. Rest cancels the current reaction. Choose Cream or Cocoa, Folk red or Teal, and None or Forest hat. Changes save immediately using the existing local preference queue. Old or invalid slots fall back independently.

1. Choose Forest hat and enable **Simulate offline mode**. Try a reaction. The cap remains visible, then the companion sleeps again. Reconnect to restore the hat. Change the hat during simulation to check that the latest selection wins.
2. While simulating offline, open Adventure and Continue. A wrong answer gets encouragement, retry prompts thinking, and the correct answer triggers celebration. Text feedback remains authoritative. The simulation tests presentation only. It never checks a network or guarantees offline content.
3. Reload on the same origin. The outfit should return without a cap or simulated status carried over. Under Profile, set Reduce motion to On and try the poses again. System follows the platform setting.
4. Review the small and large character, contrast, keyboard access and wording before approving the prototype. Final rig, production assets, wardrobe inventory, sound and real connectivity remain deferred.

Changes cover app/lib/kuker_state.dart, kuker_art.dart and kuker.dart, integration in shell, lesson, destinations and preferences, both ARBs, app/test/kuker_test.dart and v2 tracking documents. All new Dart sources fit the existing scoped CI formatting paths.

### KUK-001 evidence on Windows

Flutter 3.44.9 and Dart 3.12.2, from `app/`. No dependency changes.

- `flutter pub get` and `flutter gen-l10n` succeeded.
- `dart format --output=none --set-exit-if-changed (Get-ChildItem lib/*.dart).FullName test` checked 13 handwritten files, zero changes. `flutter analyze` reported no issues.
- `flutter test --reporter expanded` passed 20 tests. Coverage includes repeated triggers and disposal, legacy and corrupt outfits, rapid saves, simulated offline study and reconstruction, keyboard activation, descriptive semantics, static poses with no scheduled frames, system motion overrides, and layouts at 320 × 568 and 1280 × 800 with 200% text.
- `flutter build web` passed in 59.4 seconds including the Wasm dry run. Chrome desktop inspection on 127.0.0.1:8731 covered both palettes, cream/red and cocoa/teal outfits, the forest hat after reload, simulation, celebration with cap, reconnect, reduced-motion thinking and compact lesson celebration. Small screens were checked with widget tests. No physical device, performance benchmark, full screen-reader audit or native builds. Android SDK unavailable and iOS requires macOS and Xcode.

## MAP-001 — merged prototype

The temporary route demonstrates navigation and unlocks only. It has no approved curriculum sequence, assessment, XP or learner record. Review the schematic artwork and interaction before adopting the design.

From app/ in PowerShell with Flutter 3.44.9 and Dart 3.12.2, all checks passed.

```powershell
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed (Get-ChildItem lib/*.dart).FullName test
flutter analyze
flutter test --reporter expanded
flutter build web
```

Formatting checked 17 handwritten files with zero changes. Analysis found no issues. All 30 tests passed and the release web build passed including the Wasm dry run. Existing PR checks include the new top-level Dart sources and tests.

- map_graph.dart defines IDs, prerequisites and progress. preferences.dart stores validated state. map_terrain.dart and map_view.dart draw the maps and move the equipped Kuker. adventure.dart, lesson.dart, shell.dart and both locale ARBs connect navigation, actions and successful Finish.
- map_test.dart covers graph integrity, unlocks, replay, invalid saves, reconstruction, reset, keyboard semantics, gestures, motion and resizing including 320 × 568 and 1280 × 800 at 200% text. shell_test.dart and kuker_test.dart account for country entry and persisted demo progress. DECISIONS records implementation limits. ROADMAP, BACKLOG and the task record track review.

### Replay the checks

1. With port 8731 free, run `flutter run -d chrome --web-port 8731`. Use the same profile, host and port for reloads. Confirm reset map preview progress to clear the route while retaining settings and outfit.
2. Select a planned gateway, then open A1 → Sofia and navigate back. Drag inside the map, pinch or use the mouse wheel to zoom, then select a pin. Trackpad scrolling may pan depending on platform. Use +/− and reset to reframe. Scroll outside the map to move the page. Try Tab and Enter and compare list details with map selections.
3. Inspect the locked tram and guardian. Continue from any level. Try a wrong answer or leave after checking. Only correct Finish unlocks the tram. Complete the test checkpoint to open the guardian preview. Replay via the metro. The dog is optional. Compare the equipped marker with reduced motion on and off.
4. Reload and verify location and completions. Active answers and camera transforms are transient. Blocked storage may prevent restoration and concurrent tabs can overwrite each other.

Inspected the release build in Windows Chrome on desktop and in a 360 × 700 viewport, including Spanish and English, light and dark appearance, pan, zoom, selection, list, reduced motion and same-origin reload. Native builds remain unverified (Android SDK unavailable, iOS requires macOS). Physical devices, full screen-reader testing, performance profiling and cold-start offline web support remain unverified.

## OFF-001 — prepared offline release

Use the existing Flutter 3.44.9 / Dart 3.12.2 installation. From app/ in PowerShell with Node 24 on PATH, run the following. The earlier simulated switch is retired. The reaction playground remains.

```powershell
$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed (Get-ChildItem lib -Recurse -Filter *.dart | Where-Object DirectoryName -NotMatch 'l10n').FullName test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build web --no-pub
node tool/package.mjs
node --check build/web/offline.js
node --check build/web/offline-worker.js
node tool/serve.mjs
```

**Packaging is required after every web build.** Serve build/web at the root of a dedicated HTTPS origin or the fixed loopback URL http://127.0.0.1:8732/ above. This keeps the worker away from the earlier 8731 development server. Different origins have separate storage. Use the same profile and exact URL throughout. Debug and unpackaged builds do not prepare offline startup. The Node tools use built-ins only.

1. With networking enabled, open the URL in Chrome. Wait for the Adventure readiness message. Inspect Application → Service Workers and Cache Storage. Only the listed local assets belong in the scoped cache. Keep bypass for network off. Check Network for unexpected external requests.
2. Select Offline in DevTools Network, disable the HTTP cache and stop the server. Reload normally. To test a fresh tab, close the app tab, open a blank tab in the same profile, enable Offline there before navigating and reopen the same URL. Chrome can reset emulation per target.
3. Check sleep on the map, open A1 and Sofia, customize the outfit under the temporary cap, and finish the metro sample. Change interface language and reload. Check the selection, completed metro, available tram and saved outfit. Restart the server and restore networking. Verify the cap disappears and the saved hat returns. Repeat disconnect/reconnect during an open answer.
4. For a failed install, serve a test copy with one listed resource unavailable. For a failed update, first prepare a valid build, then serve a changed worker version with a listed file missing and request Update in Application. Verify the previous version still opens offline. Restore the complete release. Close all controlled tabs to allow a successful replacement to activate. No automatic reload is requested.

Private browsing, storage restrictions, clearing site data or eviction may prevent launch or erase local progress. A first-ever offline visit cannot boot. If the browser loses shell data, reconnect and reprepare in a dedicated profile. Preferences are independent of the worker cache. Concurrent edits in multiple tabs can overwrite each other. Current answers survive in-session navigation only. No account, sync, live teacher, downloaded course or mastery record was added.

### OFF-001 results and review scope

- Passed dependency resolution, localization, formatting (23 files, zero changes), analysis (no issues), 35 tests, release build including the Wasm dry run, 28-file packaging and JS syntax checks. Widget coverage includes narrow and wide layouts at 200% text, motion, stale checks, invalid content, failed writes, companion transitions, progress and previous regressions.
- Windows headless Chrome 159.0.8154.113, isolated temporary profile, DevTools Protocol Network.emulateNetworkConditions offline, HTTP cache disabled, loopback server stopped. Normal reload and closing the app tab then opening a new offline target before navigation both worked. The new tab reported navigator.onLine false, 15 service-worker responses and zero server hits. This tests browser network loss and tab restart, not a physical radio switch or OS restart.
- Visually inspected the country → A1 → Sofia route and sleeping companion, selected cocoa fur and Forest hat while offline, finished the metro sample and changed UI to Spanish. A second offline reopen restored Spanish, Sofia metro selection, metro completion, unlocked tram and head.hat. The cap stayed visible during celebration. Reconnecting during replay preserved the selected answer and restored the hat. Disconnect and reconnect also worked on the wardrobe. Verified a 360 × 700 view in addition to desktop. Final inspected app traffic showed zero external requests or extra fallback font requests.
- Withholding roboto_license.txt produced a localized unconfirmed state. Serving a different worker version with that file unavailable left the previous worker activated. After stopping the server and opening another offline target, the same saved Sofia map loaded. No successful migration across different real releases was tested.
- Review network.dart, browser_network.dart, preparation*.dart, demo_pack.dart, main/shell, adventure/lesson, preferences, Kuker UI/controller, theme and EN/ES ARBs. Release files live in web/flutter_bootstrap.js and tool/. Pubspec and lockfile, app CI, offline_test.dart and kuker_test.dart cover integration. See DECISIONS for tradeoffs. Android tooling/device unavailable and iOS requires macOS. No native airplane-mode, other browser, full assistive technology or performance certification. Review these limits before wider use.

## LRN-001 — merged engineering prototype

The four-step draft replaces the earlier one-question preview. The previous in-memory-only limitation no longer applies to this lesson. See DECISIONS for the schema and evaluation rules. This engineering fixture still needs native Bulgarian, English/Spanish and pedagogical review before publication or assessed use.

### Reproduce from app/ in PowerShell

```powershell
$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed (Get-ChildItem lib -Recurse -Filter *.dart | Where-Object DirectoryName -NotMatch 'l10n').FullName test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build web --no-pub
node tool/package.mjs
node --check build/web/offline.js
node --check build/web/offline-worker.js
node tool/serve.mjs
```

Dependency resolution and generation succeeded with the existing SDK. Formatting checked 26 handwritten files with zero changes, analysis found no issues and 44 tests passed. Release web build, Wasm dry run, 28-resource packaging and JS checks passed. No changes to the worker or CI configuration were needed.

1. Prepare http://127.0.0.1:8732/ as in OFF-001. Choose Forest hat. With HTTP caching disabled and the server stopped, close the app tab, enable Network Offline in a fresh tab in the same profile before navigation and reopen the URL. Choose Continue.
2. Select The metro. Check and advance. Match къде with where and метрото with the metro. Build Извинете, къде е метрото? in order. Enter Къде е in the last field. Close the tab and reopen offline again. Continue should restore step four and that partial text. Complete the sentence and check. Open recap. The tram must still be locked for a first attempt.
3. Finish offline and reload. Verify the Sofia metro completion and cleared attempt. Replay and reconnect. Verify wake and restored hat. Try independent UI and instruction locales, hints, wrong answers, clear, confirmed restart and map reset.
4. To reproduce failure handling see OFF-001. A new worker with a missing listed asset must leave the working version usable. Invalid demo pack and failed preference writes are exercised by widget tests.

### Observations and limits

Windows Chrome 159.0.8154.113 in an isolated headless profile used DevTools Protocol network emulation with HTTP cache disabled and the loopback server stopped. Online preparation succeeded. Each inspected fresh offline target received 15 worker responses and zero server hits. Cold tab restore retained three solved items and the exact partial Cyrillic answer. Recap still had an empty completion set. After offline Finish and reload, only sofia.metro was complete and the attempt was absent. Reconnection during replay showed wake and restored head.hat. A deliberately broken worker update left the old worker active and the saved completion intact. An early matching separator produced a missing glyph. The corrected final flow made zero external or extra fallback font requests.

Changes cover learning.dart and demo_pack.dart for domain rules and content, lesson.dart and both ARBs for interaction, adventure.dart, shell.dart and preferences.dart for resume and completion, plus learning_test.dart, lesson_steps.dart and the existing shell, map and Kuker suites. Coverage includes 320 × 568 and 1280 × 800 at 200% text, keyboard operation, dark theme, reduced motion, real adapter integration through Chrome and fake network changes in tests. No physical native device or airplane-mode tests, other browsers, OS restart, full screen-reader audit or linguistic validation. Existing site storage, origin and eviction limits still apply.

## GAME-001 — merged first playable Sofia draft

Scope covers five linked four-item lessons, two optional discoveries, a five-item guided guardian, progress, replay, migration and the completion card. Refer to A1_SOFIA_CURRICULUM.md for the revision inventory and DECISIONS.md for storage and validation. All educational material is an internal draft awaiting language and teaching review.

From app/ in PowerShell, with the installed Flutter 3.44.9, Dart 3.12.2 and Node, run the following.

```powershell
$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed (Get-ChildItem lib -Recurse -Filter *.dart | Where-Object DirectoryName -NotMatch 'l10n').FullName test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build web --no-pub
node tool/package.mjs
node --check build/web/offline.js
node --check build/web/offline-worker.js
node tool/serve.mjs
```

Dependency resolution, generation, formatting (29 files, no changes), analysis (no issues), 49 tests, web release, Wasm dry run, 28-resource packaging and JS checks passed. The compiled chapter is inside the integrity-checked main.dart.js. Existing CI includes the new files.

### Chrome walkthrough and results

1. Prepare http://127.0.0.1:8732/ online in one profile. Equip Forest hat. Disable HTTP caching and networking through DevTools and stop the server. Close the app tab, set a blank tab offline before navigation, then reopen the same URL. Use normal navigation with service-worker bypass off.
2. Open A1 and Sofia, inspect the puppy and bakery discovery, try a wrong greeting, retry and finish. Complete metro. In park matching, pick the first pair and reopen offline in a fresh tab. Continue must retain the solved fork and first pair.
3. Finish park, tram and bakery. Check five completed lessons and guardian availability. Check the second guardian answer, close the tab and reopen offline. Continue must restore feedback. Complete the remaining turns, ticket and drink tasks. Verify that guardian credit appears only after Finish. Reload offline and inspect recap, replay and A2.
4. Replay the challenge, restart the server and restore networking. Verify wake and the equipped hat. For update failure, serve a changed worker version with roboto_license.txt unavailable as in OFF-001. Request update, stop the server again and reopen offline.

Completed all 25 exercises in isolated headless Chrome 159.0.8154.113 on Windows. DevTools Protocol network emulation reported offline, HTTP cache disabled and the local server stopped. Each fresh offline navigation recorded 15 service-worker responses, zero server hits and no external or additional fallback font requests. Both partial restores worked. Before guardian Finish only five lessons were saved. Offline reload after Finish showed all six entries, no current attempt and the trophy recap. During replay the sleeping cap gave way to the saved forest hat on reconnection. The failed replacement left the old worker active and the offline route available. Inspected desktop and a 360 × 740 phone viewport. Automated checks also cover 320 × 568 and 1280 × 800 at 200% text, independent languages, reset, migration, switching attempts, keyboard, list/map controls, no A2 unlock and motion.

Changes span sofia.dart, demo_pack.dart, learning.dart, map_graph.dart, map_view.dart, map_terrain.dart, adventure.dart, preferences.dart, shell.dart, both ARBs and chapter, learning, map, shell and Kuker tests. No native device or physical airplane-mode validation, full browser restart, other browsers, full assistive technology or performance audit. Android tooling/device unavailable and iOS requires macOS. Existing same-profile, cache eviction and storage limits apply. Human language and teaching review remains open.

## REW-001 — merged first-completion rewards

Scope includes rewards.dart and sofia_ids.dart for versioned practice milestones, map_graph.dart for shared IDs, shell.dart and preferences.dart for validated Finish and migration, reward_widgets.dart, adventure.dart, destinations.dart, Kuker controls/state/painter and both ARBs. Test coverage lives in rewards_test.dart plus the chapter, Kuker and map regressions. See DECISIONS for rules and reset behavior. Existing offline packaging and CI include the new Dart sources. No asset downloads or dependency changes.

From app/ in PowerShell with Flutter 3.44.9, Dart 3.12.2 and Node, run the following.

```powershell
$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed (Get-ChildItem lib -Recurse -Filter *.dart | Where-Object DirectoryName -NotMatch 'l10n').FullName test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build web --no-pub
node tool/package.mjs
node --check build/web/offline.js
node --check build/web/offline-worker.js
node tool/serve.mjs
```

Dependency resolution, generation, 33 handwritten files with no formatting changes, clean analysis, all 60 tests, the release web build, Wasm dry run, 28-resource packaging and JS checks passed. Tests include current and archived migrations, invalid and stale data, interrupted practice, blocked writes, repeated outcomes and all six re-finishes after reset. Widget tests cover Spanish and English, keyboard, semantics, winter, dark and light appearance, reduced motion, and 320 × 568 and 1280 × 800 at 200% text.

### Chrome verification

1. Prepare http://127.0.0.1:8732/ online in a fresh Chrome profile. Select the forest hat. Disable HTTP caching and networking in DevTools, stop the server, close the tab, then navigate in another tab with offline emulation enabled first. Use the same origin and profile throughout.
2. Open greetings, use a hint, retry a wrong answer and check the recap before Finish. The first Finish displayed +20 XP and First Steps. Reopening offline had no duplicate notice. A complete replay left the same single milestone. Reopen midway through metro matching and resume the selected first pair.
3. Finish the remaining lessons and guardian following the GAME-001 walkthrough. The third distinct lesson showed 60 XP and Finding Your Feet. The guardian showed +50 XP, 150 total, Sofia Explorer and the golden sash unlock. The red sash remained selected until Equip sash was pressed.
4. Equip gold while offline and reopen. Check the cap over the saved forest hat. Confirm reset and inspect Profile. The current chapter showed zero of five with a locked guardian, alongside 150 XP and all three achievements. Reopen offline and finish greetings again. No additional reward appeared. Restart the server and reconnect. The Kuker woke with the saved hat and golden sash. Inspect the Spanish Profile at phone width.

The complete 25-exercise journey used an isolated Windows headless Chrome 159.0.8154.113 profile with DevTools Protocol network disabled and no seeded progress. Inspected fresh offline targets returned 15 worker responses and zero server hits. No external runtime or fallback font requests were observed. Checked desktop and 360 × 740 phone viewport. Automated tests exercised prior GAME-001 snapshots separately. Native SDK/device builds, physical airplane mode, other browsers, OS restart, full screen-reader usability and performance remain unverified. Local storage can be blocked, cleared or overwritten from another tab. Human curriculum review is still pending. Follow-up is owner playtesting of feedback, names and the golden sash.

## KUK-002 — merged wardrobe prototype
Scope and acceptance evidence for [KUK-002](tasks/KUK-002.md). See KUKER_SYSTEM.md and DECISIONS.md for catalog, migration, preview and asset choices. In app/lib, catalog.dart defines the inventory, kuker_state.dart and preferences.dart enforce ownership, kuker_art.dart draws seasonal variants and headwear samples, kuker.dart implements the wardrobe and l10n/app_en.arb and app_es.arb supply copy. Tests in catalog_test.dart, kuker_test.dart and rewards_test.dart cover the new flow. Updated task, backlog and roadmap. No changes to lesson content, network, ledger, packaging or dependencies.

- Existing Flutter 3.44.9 and Dart 3.12.2. flutter pub get and flutter gen-l10n succeeded. dart format --output=none --set-exit-if-changed on 35 handwritten files passed. flutter analyze --no-pub clean. flutter test --no-pub --reporter expanded passed 63/63. Coverage includes catalog uniqueness, fallback and localized copy, intersecting filters, cancel and page exit, locked preview and storage rejection, fake network, saved outfit, map, lesson, reward migration, reset, keyboard apply, EN/ES, themes, reduced motion and large text at 320x568 and 1280x800.
- flutter build web --release --no-pub and Wasm dry run passed. node tool/package.mjs verified 28 shell files. node --check passed for build/web/offline.js and offline-worker.js. Replaced a text checkmark that triggered local font fallback with a bundled Material icon and repeated checks.
- Isolated Windows headless Chrome 159.0.8154.113 using the local development DevTools harness. Prepare http://127.0.0.1:8732/ online, stop server, disable HTTP cache and network, open fresh target offline. Verified sleeping Kuker, locked gold preview with disabled Apply, cancel, seasonal filter, apply both samples, cold reopen, map and first lesson with spring sash and temporary cap. Preview forest hat while offline, restart server and network, observe forest hat, cancel to return to winter hat. Saved seasonal outfit and unfinished greeting remained intact.
- For earned coverage only, replace the isolated test attempt with map v2 progress for all six Sofia stops at revision 1. Leave the ledger empty for normal reconciliation. Reopen offline, apply unlocked gold, reset chapter, cold reopen. Confirmed 0/5 with 150 XP, 3/3 achievements, equipped gold and winter hat. Desktop and 360x740 phone viewport inspected. Final sampled offline loads had 15 service-worker responses, zero server hits and no external or fallback-font requests.
- Local storage can be blocked or cleared. No server authority or cross-device guarantees. Chrome network emulation with stopped origin does not cover physical radio changes. Other browsers, native builds/devices, full assistive technology audit and final cultural/art review remain outstanding. Screenshots and harness are local build artifacts. No deployment.

## ASM-001 — merged independent practice prototype

Scope and verification for [ASM-001](tasks/ASM-001.md). Open the Sofia guardian after five lessons and choose Start optional check. The guided guardian remains available. See DECISIONS.md for snapshot, reset and scoring policy and A1_SOFIA_CURRICULUM.md for the sofia.independent / sofia.walk revision 1 inventory. Native language, translation and pedagogical review remain pending.

- In app/lib, assessment.dart owns the validation, attempt, result and persistence codec. sofia_assessment.dart bundles the ten draft questions. assessment_page.dart uses exercise_input.dart shared with lesson.dart. adventure.dart, shell.dart and preferences.dart handle entry, review links, reset and persistence. English and Spanish ARBs provide interface copy. Updated the task, backlog, roadmap, curriculum and decisions. No dependency, entitlement, reward, connectivity or packaging changes.
- Existing Flutter 3.44.9 / Dart 3.12.2. flutter pub get, flutter gen-l10n and dart format --output=none --set-exit-if-changed on 40 handwritten files succeeded. flutter analyze --no-pub clean. flutter test --no-pub --reporter expanded passed 70/70. New app/test/assessment_test.dart covers scoring including 8/10 with a missing objective, malformed data, duplicate Finish, locked answers, independent storage, failed writes, retake, review confirmation, reset, keyboard, reduced motion, network transitions, both locale combinations and dark winter layouts at 200% on 320x568 and 1280x800. The first Chrome inspection caught a localized target argument ordering error. Corrected the display, added assertions in both languages and repeated checks.
- flutter build web --release --no-pub passed including Wasm dry run. node tool/package.mjs verified 28 shell files. node --check passed for build/web/offline.js and offline-worker.js.
- Actual headless Windows Chrome 159.0.8154.113 using a local DevTools harness. Prepared http://127.0.0.1:8732/ online in a fresh profile. Seeded only test data for the five revision-one Sofia lesson stops in map v2, selected guardian, unfinished greeting with Ana chosen, reduced motion and cocoa/spring sash/winter outfit. Normal restore reconciled 100 XP. Stopped the server and disabled networking and HTTP cache before opening a fresh tab. Offline targets reported 15 service-worker responses and zero server hits. No external or fallback-font requests observed.
- Submitted an incorrect informal greeting, entered Къде е метрото? and reopened offline before submitting it. Verified restored text, confirmed a skip on crossing and answered the rest correctly. Recap showed counts before final confirmation. Result 8/10 with 1/2 for greetings and directions, both lessons recommended. Inspected corrections including skipped answer. Reopened latest result offline and canceled lesson replacement. Retake retained the result, guided answer and five reward milestones. Checked desktop and 360x740 phone viewport. Temporary cap while offline, winter hat on reconnect. Went offline again, confirmed reset and cold reopened with both attempts and latest result cleared, 100 XP, two achievements and outfit retained.
- This used a valid fixture rather than replaying the guided chapter in Chrome. The automated chapter journey remains covered. No physical radio, native devices, other browsers or full assistive technology audit. Local storage may be cleared or blocked. Fixed-form results are draft practice only. No proctoring, empirical standard-setting, assessed progression or publication. Harness and screenshots remain local build artifacts.

## AUD-001 — merged offline audio infrastructure

See [task](tasks/AUD-001.md), [asset sources and terms](AUDIO.md), DECISIONS.md and the A1_SOFIA_CURRICULUM.md inventory. In app/lib the audio_catalog, audio_backend, audio_controller and audio_widgets modules cover references, playback, lifecycle and UI. Main and Shell inject the player. Lesson, destinations, preferences and both ARBs implement controls, Study and persistence. Additional files include app/audio, pubspec and lock, tool/package.mjs, tool/serve.mjs, test/audio_test.dart and status documents. No changes to training keys, scoring, rewards, map, wardrobe, worker logic or visual assets.

### Checks
- Reused Flutter 3.44.9, Dart 3.12.2 and Node. flutter pub get, flutter gen-l10n and dart format --output=none --set-exit-if-changed on 45 handwritten files passed. flutter analyze --no-pub clean. flutter test --no-pub --reporter expanded passed 78/78. Eight added tests cover catalog to bundle and guided references, settings migration, delayed replacement, errors, priority, lifecycle, no assessment sounds, EN/ES input and text fallback, keyboard, dark winter at 200% on 320x568 and 1280x800, profile gain and mute. Replaced outstanding Future timeouts with request-owned cancellable timers after the first regression run.
- flutter build web --release and Wasm dry run passed. node tool/package.mjs verified 33 shell files including five WAVs. node --check passed for tool/serve.mjs and both release offline scripts. First incremental build retained a stale Flutter web plugin registrant. If upgrading an old checkout, regenerate the Flutter build cache, resolve packages and rebuild before packaging. Verified AudioplayersPlugin registration in the regenerated release and actual browser playback.
- Isolated headless Windows Chrome 159.0.8154.113 using a local DevTools harness on http://127.0.0.1:8732/. Recorded media clocks, paused state, Web Audio gain and context lifecycle. Online Study playback advanced from 0.145 to 0.764 seconds. Compared all five cached WAV SHA-256 digests and audio/wav types with source. Forced an update with a different worker version and corrupted metro.wav. Installation became redundant with the previous worker active and no waiting replacement. The previous cache remained usable.
- Seeded a valid first lesson completion, metro selection, saved winter hat, cocoa fur and spring sash. Stopped the server, disabled HTTP cache and networking, and opened fresh offline targets. Guided metro playback advanced from 0.244 to 0.877 seconds, stopped, replayed and closed its audio context on Back. Completed three Study choices with real local playback and feedback. The loop gain dropped from 0.6 to zero during speech and returned to 0.6 on completion. Verified effect playback, pronunciation gain 0.5, effects mute and music opt-in across offline reopen with no playback on launch. Injected a rejected browser play promise, observed localized error and used text fallback. Reconnection restored the winter hat without replay. No external HTTP or fallback font requests observed and zero server hits offline.
- With a separate valid five-stop prefix and effects enabled, started the loop then entered independent practice. Chrome closed the loop and submitting a wrong answer created no player. Returning to the guided lesson and checking an answer produced one tap. Desktop and 360x740 inspected. Chrome exposed all six named increment/decrement buttons and visible percentages. Its inner Flutter slider controls still reported unnamed 50 values to DevTools, so use the named buttons for accessible adjustments pending full assistive-technology testing.
- Playback evidence is media time advancement and context state, without a human listening evaluation. Synthetic pronunciation, translations and teaching suitability need human review. No physical radio change, native Android/iOS device, Safari, other browser, background audio focus or full screen-reader certification. Browser autoplay and device volume restrictions may apply. Harness and screenshots are local artifacts. No final voice, soundtrack, deployment or new progression.

Owner playtest: playback works, but the synthetic pronunciation sounds unnatural (Russian-accented computerized Bulgarian). Pronunciation quality is not accepted. The merge accepts internal playback engineering only. Replace all three speech fixtures with suitable licensed native-reviewed audio before learner publication/assessed listening (AUD-002). Do not use the test recordings as authoritative pronunciation or expand their instructional use. The reviewing assistant verified CI and source, not human listening or native-device tests. The unnamed internal browser slider nodes remain an accessibility follow-up; labeled buttons and percentages are the current alternative.

## STD-001 — merged Study prototype

Scope and acceptance are tracked in [STD-001](tasks/STD-001.md). Based on v2 at 67ce906. In app/lib, study_catalog.dart contains teaching data, forward spelling, search and bounded history. study_practice.dart builds independent exercises. study.dart replaces the destinations.dart placeholder using shell.dart navigation, preferences.dart storage and both l10n ARBs. Search covers Cyrillic, Latin and the instructional translation. All three views are available immediately. See [decisions](DECISIONS.md) and [draft review inventory](A1_SOFIA_CURRICULUM.md). No asset, manifest, SDK, worker or dependency changes.

- Flutter 3.44.9 on Windows. Dependency resolution and gen-l10n succeeded. Format check clean across 49 handwritten Dart files. Flutter analysis clean. All 85 tests passed, including the previous 78 with audio_test.dart entering the separate demo. Seven in study_test.dart cover exact inventory, forward rules, unambiguous exercises, search, restore and saved-state isolation, keyboard and semantics, retry, matching, signs, filters and independent languages. Dark winter theme with reduced motion at 200% text tested at 320×568 and 1280×800.
- Release web build and Wasm dry run passed. node tool/package.mjs verified 33 shell files. node --check passed for both generated offline scripts and tool/serve.mjs.
- Isolated headless Chrome 159.0.8154.113 prepared online from http://127.0.0.1:8732/. Stopped the local server, disabled HTTP cache and networking via DevTools, then opened a fresh tab. Offline ready with 15 worker responses, zero server hits and no external or fallback requests, including fonts. Desktop 1258×852. Enabled spelling, selected Lookalikes, opened Р and inspected the highlighted example река. Actual italic samples leaned with capital-like forms. The separate green sketches showed rounded и, п and т. Tried Г for v, retried with В, advanced, read МЕТРО and advanced. Searched voda, revealed вода and checked water. Filtered Transport and searched метро. Switched to Spanish and inspected the 360×740 layout.
- Second fresh offline tab restored Spanish, Latin spelling enabled and 1/30 with В marked. Map and reward counts remained zero, outfit unchanged and no attempt created. Switched back to English. Existing isolated Listening demo advanced from 0.198 to 1.000 seconds offline with 17 worker responses total, still no server or external requests. This checks playback only. No synthetic speech added or linked to Study items.
- Limits include transient searches and partial practice, browser storage eviction and device-dependent type. This verifies Chrome network emulation with the origin stopped. Physical airplane mode, native builds, other browsers, complete assistive technology coverage and human review remain open. No production pronunciation approval. AUD-002 is still required before release.

Review and merge: CI run 53020178166 passed; code and tests reviewed, including alphabet coverage, separate transliteration/sound guidance, original handwriting sketches, bounded Study history, isolated audio demo and unchanged existing progression. Owner authorized merge. Codex's documented Chrome evidence accepted for internal prototype; browser checks not independently rerun by reviewer. No human language, pedagogy or typography approval implied. AUD-002 remains a publication blocker.

## REV-001 — merged personalized offline revision prototype

Based on v2 at 4c070b2. [Acceptance criteria](tasks/REV-001.md) and [policy 1](DECISIONS.md). In app/lib, revision.dart defines the 54-card inventory, schedules, queues and restore rules. study_practice.dart supplies exact identities. study.dart and review.dart reuse the Study controls and handle first checks, feedback, filters, lifecycle and summaries. preferences.dart stores the optional revision field. Both localization ARBs include reset and session guidance. No dependency, content, asset or packaging changes.

### Local checks

- Existing Windows Flutter 3.44.9 toolchain. pub get and gen-l10n succeeded. Format check clean across 52 handwritten files. flutter analyze --no-pub clean. All 94 tests passed including 85 prior tests. New revision_test.dart and extended study_test.dart and assessment_test.dart cover exact card references, intervals and saturation, UTC boundaries, clock jumps, first-check isolation, per-stem matching, filters, corruption and migration, save failure, mid-session exit, reset, no XP or audio, connectivity, keyboard, separate locales and 200% text at 320×568 and 1280×800 in dark winter mode with reduced motion.
- Release web build and Wasm dry run passed. node tool/package.mjs verified 33 shell files. Syntax checks passed for offline.js, offline-worker.js and tool/serve.mjs.

### Prepared Chrome walkthrough

Isolated headless Chrome 159.0.8154.113 at http://127.0.0.1:8732/, desktop 1258×852. Seeded only a disposable local profile with the five revision-1 Sofia stops complete, metro selected, reduced motion, cocoa fur, Baba Marta sash and winter hat. Existing migration produced 100 XP and two achievements. No initial revision rows. Stopped the server and disabled networking and HTTP cache via DevTools. Fresh offline tabs reported ready, 15 worker responses, zero server hits and no external or fallback requests.

1. Replayed the metro lesson, selected metro and left it unchecked. Submitted the first optional guardian question and left at station. Both attempts remained present during Review and across reloads. Map and reward counts stayed at five.
2. Started a ten-item mixed session. Chose Г for А, checked and retried with А. Exact stage-0 timestamps stayed unchanged with a 600000 ms interval. Chose Hello! for Здравейте! and left the next question unchecked. A fresh offline tab restored two rows, zero due, one to revisit and 52 new. Filtered to words and answered early. Stage 1 and the 86400000 ms interval were unchanged.
3. In the isolated profile only, subtracted 172800000 ms from both last and due of both rows and reopened offline. This controlled fixture simulates elapsed time. Two items were due. The missed letter appeared first. Correct checks scheduled А at stage 1 for one day and sofia.hello at stage 2 for three days. Switched to Spanish and inspected the 2/2 first-try summary at 360×740.
4. Confirmed chapter reset in this test profile. It cleared map and chapter attempts as described while retaining both exact schedules, five reward milestones and outfit. Verified temporary sleeping cap offline and automatic waking with the saved winter hat after reconnecting. Stopped the server again and verified schedules persisted on another offline launch.

Limits include device clock accuracy, local data eviction and no cross-tab coordination. In-progress review screens are temporary. Schedules persist after a successful local write. No playback quality, physical airplane mode, native builds, other browsers or full assistive technology testing claimed. The recognition policy and draft material await human pedagogical and language review. AUD-002 remains a publication requirement.

Review and merge: CI run 53109779208 passed; implementation and tests reviewed for first-check attribution, intervals and early practice, bounded queues, versioned storage and isolation from other progress. Owner authorized merge. Codex's documented Chrome evidence accepted for internal prototype; browser checks not independently rerun. Later deadlines used controlled timestamps in a disposable profile. Local clock/storage limitations, transient sessions, human pedagogical and language validation, native devices and wider accessibility remain outstanding. AUD-002 remains a publication blocker.

## LRN-002 — merged curriculum registry and guided evidence

[Acceptance criteria](tasks/LRN-002.md) · [authoring and inventory](CONTENT_AUTHORING.md) · [architecture and migration](DECISIONS.md) · [evidence rationale](A1_SOFIA_CURRICULUM.md). Base 7b45e82 on v2. Internal engineering draft.

### Changes and compatibility

Under app/lib, curriculum.dart defines the typed course, world, chapter, validations, indexes and progress rules. course.dart assembles Sofia. sofia_lessons.dart and authoring.dart separate the unchanged content from builders. sofia.dart retains compatibility exports. sofia_assessment.dart uses the regular route and audio_catalog.dart imports the data module. demo_pack.dart checks the old manifest. map_graph.dart projects the registered route, preserves schema 2 and accepts a registry and chapter for other projections. adventure.dart, shell.dart and preferences.dart use canonical instances. learning.dart retains attempt schema 1 with an optional bounded guard, lesson.dart saves hints and checks with stale action protection, revision.dart reuses policy 1. No new dependencies, media, packaging exceptions or services.

The checked-in synthetic test/fixtures/rev001.json was produced in a disposable copy of the merged 7b45e82 app/lib using its existing Preferences writer with an in-memory store. Completed all six stops using the original evaluator, equipped winter hat, cocoa fur and earned gold, set reduced motion, speech 0.4 and muted effects. Enabled Latin and practiced А. Checked all 54 review cards correctly with a fixed clock of 2025-02-01 UTC. Saved an all-skipped independent result and an active retake at question two after skipping one. Selected park and saved a new unfinished fork answer right without checking. No real learner data. The round-trip test compares the entire decoded snapshot after removing only the new conservative guard.

### Local evidence

- Windows Flutter 3.44.9. pub get and gen-l10n succeeded. All 58 handwritten Dart files including tool formatted cleanly. flutter analyze --no-pub clean. All 103 tests passed, including all 94 prior tests. New curriculum_test.dart exercises inventory, invalid data, one- and three-lesson test chapters plus individual guardians, optional independent gates, map restore and cross-chapter rejection. Covers old snapshots, assistance, stale callbacks, retries, deadlines, restart and failed storage. chapter_test.dart also asserts only three schedules after the full guided route. Existing assessment, localization, keyboard, 200% text, motion, theme, audio, reward, Study and offline checks passed.
- Ran dart tool/curriculum.dart and dart tool/curriculum.dart bg.a1.sofia. Both exported JSON. Compared structured lessons and assessment from the archived pre-change definitions with the export using deep equality, excluding newly attached map stop fields. All titles, goals, prerequisites, 25 tasks, 10 questions, instructions, prompts, choices, answers, models, normalization flags, hints, feedback, revisions and scoring fields matched. Study content and audio assets unchanged.
- Release web build and Wasm dry run passed. node tool/package.mjs verified 33 shell files. node --check passed for both generated offline scripts and tool/serve.mjs.

### Prepared Chrome verification

Isolated headless Chrome 159 on 127.0.0.1:8732. Prepared the release online and inserted only the synthetic prior save above into that profile. Stopped the origin, disabled HTTP cache and networking via DevTools and reopened fresh tabs. Offline ready with 15 worker responses per launch, zero origin hits and no external or fallback requests. Desktop 1258×852. The walkthrough used selected replays on the completed fixture. The full route and independent assessment were exercised by Flutter tests.

1. Restored six completions, 150 XP, three achievements, outfit and active lesson. Checked the pre-existing park answer with no schedule change. Explicitly switched lessons with the discard confirmation when testing different replays.
2. Opened and closed the tram stop hint, reopened offline and checked the correct answer. All 54 rows stayed unchanged. Selected Milk in the bakery and checked. Only sofia.water changed to stage 0 due in 600000 ms. Retried, reopened and corrected to Water. Both timestamps remained unchanged.
3. Replayed park afresh and chose Right. Only sofia.right advanced to stage 2 due in 259200000 ms. Another offline launch retained both decisions. Inspected Spanish Review at 360×740 with 22 words due and one to revisit. Switched back to English and resumed the independent attempt at station. The saved ten-row result, active assessment, rewards, cosmetics, audio settings and Study history matched the fixture.
4. Observed the temporary cap in the offline wardrobe and automatic waking with the saved winter hat and gold sash after restoring connectivity. No schedule side effects.

Physical airplane mode, native builds, other browsers, complete assistive technology coverage and human review remain open. No new playable regions or claims of course completion. Follow-ups include approved multi-city presentation, curricular review, migration and reward decisions before A1 expansion. Rejected synthetic recordings remain isolated fixtures pending AUD-002.

Review and merge: CI run 53185269899 passed; registry, unequal chapter domain fixtures, canonical completion checks, content inventory, first-check and assistance guards, backward-compatible save fixture and existing regression coverage reviewed. Owner authorized merge. Codex's documented semantic comparison and prepared Chrome verification accepted for internal prototype; browser checks not independently rerun. Sofia remains the only playable chapter; presentation, cross-chapter navigation and rewards require A1-001 decisions. Human language, pedagogy, assessment, typography, pronunciation and wider accessibility/native-device review remain outstanding. AUD-002 is still a publication blocker.

## A1-001 — merged Plovdiv and multi-city prototype

Scope and acceptance are in [A1-001](tasks/A1-001.md). See the [draft review inventory](A1_PLOVDIV_CURRICULUM.md) for all 21 items and review links. The new plovdiv.dart and course registry supply lessons. map_graph, map_view and map_terrain project the two routes using the existing art. Adventure, shell, destinations, preferences and EN/ES strings expose local Continue, named resume and chapter reset. One shared guided attempt requires confirmation to replace. Sofia alone retains independent practice. Map schema 2 and the historical reward ledger remain compatible. rewards.dart adds four 20 XP awards and one 50 XP award. Study catalog, practice and filters add 11 entries with separate distractor pools. No new dependencies, speech, media or service worker changes.

Flutter 3.44.9 / Dart 3.12.2 on Windows. Dependency resolution, gen-l10n, formatting of 60 handwritten Dart files, analysis and 114 tests passed (103 retained plus 11 in plovdiv_test.dart). Updated curriculum, Study and revision assertions cover additive counts and compatibility. Validated dart tool/curriculum.dart globally and filtered by bg.a1.sofia and bg.a1.plovdiv. Compared runtime exports before and after against c785c5c4. Sofia including assessment, 30 letters, prior 24 entries and all 54 old review definitions matched. Release web build and Wasm dry run passed. node tool/package.mjs verified 33 files. Node syntax checks passed for offline.js, offline-worker.js and tool/serve.mjs.

Chrome 159.0.8154.113, isolated profile, prepared release at 127.0.0.1:8732. Seeded only the synthetic LRN-002 fixture from test/fixtures/lrn002.json (Sofia completed, 150 XP, saved guided answer and hint evidence, active and previous assessment, outfit and 54 schedules). Stopped origin, disabled HTTP cache and network via DevTools, opened fresh offline targets. Observed 15 worker responses on reload, zero server or external fallback. Exercised city selection, zoom, recenter, list, cancel replacement, cold Sofia resume with saved answer and confirmed switch. Automated real UI input from the inventory for all 21 Plovdiv exercises including cold resume during numbers. No Plovdiv progress seeded. Reload showed 280 XP, 11 completed stops and three mapped observations. Guardian replay kept 11 awards. Opened Sofia result, searched yabalka and revealed ябълка, checked Spanish at 360×740 and desktop English. Plovdiv reset and reload left six Sofia stops, 280 XP, assessment data, outfit, 54 unchanged schedules and three new records. Verified sleeping cap offline and winter hat restored on reconnect.

This checks implementation and persistence only. Human Bulgarian, English, Spanish and pedagogical review, AUD-002, full assistive technology testing, physical airplane mode, native builds and other browsers remain outstanding. No full A1 claim or deployment.

Review and merge: CI run 53262731369 passed. Source and tests reviewed for chapter navigation, canonical progression, isolated resets and assessment, first-completion rewards, additive Study inventory and existing save migration. Owner authorized merge. Codex's reported prepared Chrome walkthrough completed all 21 Plovdiv items with a synthetic prior Sofia save; browser checks not independently rerun. Human language/pedagogy review, pronunciation replacement, native-device and broader accessibility verification remain outstanding. Separate ART-001 PR #15 was not included in this merge.
