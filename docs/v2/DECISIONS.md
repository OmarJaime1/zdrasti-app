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

Interpretation/proposals (not additional confirmed owner decisions): no separate soft currency in initial scope; direct optional cosmetic purchases remain part of the product vision. Learning audio is a separate control from effects/music. Navigation labels, responsive breakpoint, exact colors, font, art, theme schedule, XP thresholds and prices remain subject to testing. Seasonal styling should be an optional overlay, independent of accessibility/brightness choices. Do not equate paid subscription with access to core courses.

Prior agreed vision: free reviewed offline structured courses, paid personalized AI teacher, original customizable chibi Kukeri, Bulgarian country overview -> CEFR worlds -> regional chapters -> lesson nodes, chapter and world assessments, practical language first. Legacy implementation/content replaceable. No artificial deadlines. See PRODUCT_BIBLE.md.

## DEV-001 implementation choices pending review

Keep the new package in `app/` with provisional identifiers `org.example.zdrasti_preview` (Android) and `org.example.zdrastiPreview` (iOS). Use Flutter Material and generated ARB resources. Store selection, locale and brightness in the shell for the session. Revisit persistence in UI-001. Switch to a scrolling sidebar at 800 logical pixels. Use icons with tooltips and semantic labels on compact phones or at larger text scales.

## UI-001 provisional choices for review

- Keep the 800 logical pixel sidebar breakpoint. The chapter panel switches to adjacent cards at 740 pixels of available content width. The original painted Sofia postcard is illustrative only.
- Store one versioned JSON snapshot under `zdrasti.preferences.v1` with SharedPreferencesAsync. Queue writes per app instance to preserve edit order. Only non-sensitive preferences belong here. Multiple browser tabs can still overwrite each other's changes.
- The interface locale controls navigation and actions. The independently selected instruction locale controls the question, answers and feedback. Both start in English.
- Keep the unreviewed directions preview (`a1.sofia.directions.metro.v1`) in memory. Back preserves the attempt, Finish clears it. No learner record is created. This narrows the broader design brief to UI-001.
