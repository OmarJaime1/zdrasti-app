# Zdrasti 2.0 roadmap
No deadlines; progress based on quality gates. Current: DEV-001, UI-001, KUK-001, MAP-001 and OFF-001 merged; LRN-001 merged; GAME-001 pending owner review as a draft playable chapter; human content review pending. v2 starts from dev for reference; no legacy application code changed by planning commit.

| Phase | Deliverable | Status |
|---|---|---|
| 00 | Product vision, legacy review, branch, project rules | Draft ready |
| 01 | Kuker and country/world/chapter map concepts, confirmed preferences, brand and responsive UI | In progress |
| 02 | Technical spikes: map, animation, offline web, Flutter setup and CI | DEV-001 complete (PR #1); UI-001 complete (PR #2); KUK-001 complete (PR #3); MAP-001 complete (PR #4); OFF-001 complete (PR #5; prepared Chrome release). See [checks](DEVELOPMENT.md) |
| 03 | CEFR curriculum framework and validated Sofia lesson content | Draft framework prepared; LRN-001 complete (PR #6); human review pending |
| 04 | Playable offline Sofia vertical slice | GAME-001 pending owner review; draft content only |
| 05 | Reusable game systems, accessible wardrobe and assessments | Not started |
| 06 | Complete reviewed A1 course and review tools | Not started |
| 07 | Backend, identity, synchronization and security | Not started |
| 08 | AI teacher benchmark and bounded feature experiments | Not started |
| 09 | Subscriptions and cosmetic entitlements | Not started |
| 10 | Learner beta and native speaker validation | Not started |
| 11 | Web/mobile releases | Not started |
| 12 | Additional CEFR worlds and ongoing improvements | Not started |

Next: review [GAME-001](tasks/GAME-001.md), the first playable Sofia draft chapter, based on the [draft Sofia framework](A1_SOFIA_CURRICULUM.md). LRN-001 merged after code review and owner authorization; CI run 52247017035 passed. Four exercise types, validated local resume and the documented prepared Chrome offline flow are accepted for the engineering prototype. Human review, broader browser/native device testing and general Unicode normalization remain outstanding. Native-speaker and pedagogical review remain required before publication or assessed progress. OFF-001 merged after code review and owner authorization; CI run 52132447189 passed. Documented prepared Chrome offline reopen, progress restoration and failed-update protection accepted for the prototype. Other browsers, native airplane-mode tests, and internet/service reachability remain unverified. MAP-001 merged after code review and owner authorization; CI run 52077659285 succeeded. Demo progression and schematic artwork are provisional; offline launch outside the tested Chrome profile, native builds, full accessibility and performance remain unverified. KUK-001 merged with owner authorization after code review and successful CI run 51918882923; final art, actual reachability, native builds and performance verification remain pending. See [verification notes](DEVELOPMENT.md); UI-001 owner-approved, reported 12 tests passing and successful GitHub CI run 51789227935. Native builds, full screen-reader testing and curriculum review remain pending. Android/iOS builds remain unverified and are deferred pending SDK availability; no release claim. UI_WIREFRAMES.md contains preliminary mobile and desktop layouts; A1 world artwork and final design remain pending. See BACKLOG.md for dependencies. Confirmed design preferences are in DECISIONS.md. Review map interaction and artwork before further architecture decisions. Record acceptance criteria and test results for each. Review the original assets only for potential reuse; no obligation to reuse. Use existing Plus allowance, avoid paid infrastructure until justified. Actual concept image files should be committed when transfer is available; written briefs are already the durable source of truth.
