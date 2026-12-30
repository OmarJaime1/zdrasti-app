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
| ART-001 | Map and mascot visual/animation polish; scope with owner and asset review | GAME-001, KUK-002 | Proposed |
| AUD-001 | Instructional Bulgarian audio and independent music/effects; provenance and review | LRN-001, content/asset review | Proposed |

Sequence after REW-001 may change based on playtesting and review. No deadlines or full application completion percentage. Human curriculum review can proceed separately. REW-001, KUK-002 and ASM-001 are complete for prototype scope. ART-001 is proposed next, with owner and asset review; remaining entries need their own specifications.
