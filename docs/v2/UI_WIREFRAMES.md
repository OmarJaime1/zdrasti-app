# UI wireframes — first design pass
Draft, not pixel-perfect art. References: DESIGN_SYSTEM.md and DECISIONS.md. Build an original cozy visual identity, with uncluttered educational UI. The five navigation destinations are proposals aligned with owner preferences.

## Adventure — mobile portrait
```text
┌──────────────────────────┐
│ здрасти.      A1   125 XP│
│ Bulgaria › A1 › Sofia    │
├──────────────────────────┤
│                          │
│   illustrated map        │
│   •──✓──●──🔒──★         │
│   Kuker at active node    │
│              + / − / ⌖   │
│          List alternative│
├──────────────────────────┤
│ Next: Къде е метрото?    │
│ Directions · 5–10 min    │
│ [ Continue adventure ]   │
├──────────────────────────┤
│ Adventure Study Teacher  │
│         Kuker Profile    │
└──────────────────────────┘
```
Actual phone bottom bar uses five equal destinations, icons and concise localized labels; diagram wraps for text readability only. Map occupies flexible space; action and safe area always accessible. First-time route shows Bulgaria overview and A1 gateway; return visits resume last active chapter. Node detail uses bottom sheet; no mandatory pan or zoom to start lesson.

## Adventure — wide desktop
```text
┌──────────────┬──────────────────────────────┬─────────────────┐
│ здрасти.     │ Bulgaria › A1 › Sofia         │ A1 · 125 XP     │
│ Adventure ●  ├──────────────────────────────┤                 │
│ Study        │                              │ Next lesson     │
│ Teacher      │ illustrated world / chapter  │ Къде е метрото? │
│ Kuker        │ map, connected nodes         │ Directions      │
│ Profile      │                              │ 5–10 min        │
│              │                              │ [ Continue ]    │
│ Settings     │           zoom / recenter    │ Progress        │
└──────────────┴──────────────────────────────┴─────────────────┘
```
Sidebar + flexible canvas + contextual details when space allows. Medium widths collapse detail into sheet/inline panel. Proposed breakpoint ~800 logical px; validate against text scaling, not device type. Keyboard focus, browser history and list view equivalent.

## Lesson — narrow and wide
Focused centered content column, return/pause, progress bar and question. Example: Извинете, къде е метрото? with translated support (EN/ES), illustrative map or audio when relevant, answer choices, Check, explanatory feedback and Continue. No XP shop, navigation distractions or live AI required. On wide screens constrain reading width; illustration can sit alongside when useful. On phone action remains reachable above keyboard/safe area, supports scrolling. End screen recaps real-life skill, XP and optional review.

## Remaining destination layouts
Study: search and topic cards for phrasebook, alphabet, grammar and review; no progression gate. Teacher: clearly indicated premium/online, example correction and practice modes, offline fallback, no checkout in prototype. Kuker: large animated preview, wardrobe category tabs, owned/equipped/locked item states, Apply/Cancel; direct purchases later. Profile: progress, achievements, downloads, language, light/dark/system and seasonal toggle, independent music/effects and accessibility. Boss: mission context, assessment progress and clear retry/feedback; separate chapter vs CEFR assessment.
## UI-001 follow-up
Implement shell fidelity, localization, settings and responsive detail states after DEV-001. Validate before investing in final art. Concept images remain external until transferred; use explicit placeholder assets. Exact layouts, fonts, colors and breakpoints are provisional.
