# Kuker design bible — reconstructed draft
## Character
A small rounded fluffy cream chibi creature, brown curved horns, rosy cheeks, expressive simple dark eyes, warm brown outlines, red folk-inspired sash, golden bell and small satchel. Cute and welcoming, not scary. Original design inspired by Bulgarian Kukeri traditions; avoid treating costume symbols as universal. Legacy artwork available under zdrasti_flutter/assets/images/kuker and kuker_parts on dev. New concept sheet is a visual reference, not a rig or production sprite.

## Universe
Player companion, teacher, merchant, explorer, chef, Baba and regional guardians. Guardians may have distinct silhouettes and elaborate regional masks. Personal companion remains customizable. Seasonal collections: Baba Marta, Easter, Christmas, Surva, Rose Festival and summer; no fixed prices or rarity system.

## Rig and wardrobe
Stable coordinate space, pivots, attachment points, layer ordering and named slots for body/fur, horns, expressions, headwear, clothing, footwear and accessories. Separate temporary props from persistent equipped items; sleeping cap temporarily overlays/replaces headwear and restores selected item on reconnect. Check clipping, contrast, scale, animations and compatibility. Use data manifests with stable item IDs, unlock rules, asset provenance, slot and compatible rig version. Cosmetic ownership never affects assessment outcomes. Direct purchase and earned rewards, not paid random loot.

## Reactions
Idle breathing/blink, wave, correct-answer celebration and bell, encouraging retry, thinking, listening, walking, sleep cap offline, wake on reconnect, chapter victory and unlock celebration. Offline learning remains usable, including active study reactions. State priority: active learning/reaction overrides idle sleep; persistent connectivity indicator stays accessible. Respect reduced motion, mute and text alternatives. No guilt when absent. Handle rapid state changes without queued animation buildup.

## KUK-001 experiment
Create a development-only Flutter playground for idle, wave, happy, encourage, thinking and offline/online transitions. At least two interchangeable fur/sash variants and a temporary sleeping cap; local outfit persistence; simulate connectivity, with real reachability handled separately later. Use placeholders clearly marked until final art is rigged. Prefer simple Flutter animations initially; compare Rive and Flame for production with evidence. Test state precedence, restored outfit, rapid triggers, reduced motion and responsive web/mobile layout. Report actual tests and limitations; no paid services or final rig assumptions.

Implementation assignment: [KUK-001](tasks/KUK-001.md). For this spike, the offline switch is simulated only; prototype art is temporary, audio is deferred, and the sample lesson uses a shared lightweight presentation component. Compare candidate engines conceptually, not through parallel builds. Final art and rig remain open.
