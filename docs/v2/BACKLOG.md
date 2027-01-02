# First playable development sequence
No schedule pressure. One scoped Codex assignment at a time; each requires review and evidence before merge.
| ID | Scope | Dependency | Status |
|---|---|---|---|
| DEV-001 | Fresh Flutter foundation, responsive shell, localization, tests | none | Complete (PR #1 merged) |
| UI-001 | Refine shell, persistent settings and sample interaction | DEV-001 | Complete (PR #2 merged; owner approved) |
| KUK-001 | Reactive layered mascot spike, outfit persistence and simulated offline cap | DEV-001, UI-001 | Complete (PR #3 merged) |
| MAP-001 | Pannable map spike, demo unlocks, local progress and accessible list | DEV-001, UI-001, KUK-001 | Complete (PR #4 merged) |
| OFF-001 | Validate local storage, offline reload, content packs and real connectivity-driven Kuker sleeping mode | DEV-001, UI-001, KUK-001, MAP-001 | Complete (PR #5 merged; prepared Chrome release) |
| LRN-001 | Versioned lesson model, four exercise types and offline resume | OFF-001; draft fixture only, human review before publication | Complete (PR #6 merged; engineering only) |
| GAME-001 | Five draft Sofia lessons, chapter guardian practice and complete offline journey | DEV-001 through LRN-001; human review before publication | Complete (PR #7 merged; internal draft) |

KUK-001 and MAP-001 can run independently only after shared interfaces and branch strategy are agreed. Do not start simultaneous expensive agents unnecessarily. Backend, real AI, cosmetics payments and full A1 remain later. Keep legacy code as reference. Track actual Codex work via PRs and test reports, not a fictional completion percentage.

## Phase 05 proposed sequence
| ID | Scope | Dependency | Status |
|---|---|---|---|
| REW-001 | First-completion XP, achievements and one earned cosmetic | GAME-001 | Complete (PR #8 merged) |
| KUK-002 | Accessible wardrobe and reusable cosmetic catalog/collections | REW-001 | Complete (PR #9 merged) |
| ASM-001 | Independent guardian assessment prototype, delayed feedback and objective revision | LRN-001, GAME-001, REW-001, KUK-002; human review before assessed use | Complete (PR #10 merged; internal draft) |
| AUD-001 | Offline audio channels, pronunciation samples and optional listening practice | LRN-001, GAME-001, ASM-001; licensed assets and review | Complete (PR #11 merged; engineering only) |
| AUD-002 | Replace synthetic pronunciation with suitable recordings; review stress, pronunciation and teaching quality | AUD-001; permission and native Bulgarian review | Required before learner publication or assessed listening; scope proposed |
| STD-001 | Cyrillic discovery, Latin-script aids, vocabulary and phrasebook | AUD-001 interfaces, curriculum draft | Complete (PR #12 merged; internal draft) |
| REV-001 | Personalized offline revision and spaced repetition | STD-001 | Complete (PR #13 merged; internal draft) |
| LRN-002 | Reusable curriculum registry, authoring validation and guided revision links | LRN-001, GAME-001, ASM-001, STD-001, REV-001 | Complete (PR #14 merged; internal draft) |
| A1-001 | First multi-city draft expansion: Plovdiv, navigation, rewards and Study | LRN-002; human review before publication | Complete (PR #16 merged; internal draft) |
| ART-001 | Character/map concepts and visual/animation polish | Owner-approved creative specs and asset review | Parallel creative direction; implementation deferred |

Sequence after REW-001 may change based on playtesting and review. No deadlines or full application completion percentage. Human curriculum review can proceed separately. REW-001, KUK-002 and ASM-001 are complete for prototype scope. Owner approved functionality first while artistic direction proceeds independently. AUD-001 engineering is complete; owner confirmed playback but rejected pronunciation quality. AUD-002 is a release blocker, not a dependency for internal text-study development. STD-001 is complete for internal prototype scope. REV-001 is complete for internal prototype scope. LRN-002 is complete for internal prototype scope. A1-001 is complete for the Plovdiv draft. Further A1 expansion and assessment scope to be decided after playtest. Full A1 coverage remains open. Human review remains a publication gate. No simultaneous conflicting code implementation; approved art can be integrated later through isolated reviewed tasks.
