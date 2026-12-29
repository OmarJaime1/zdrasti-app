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

## Offline awareness — confirmed owner requirement
The Kuker must visibly enter sleeping mode when the application is offline, including at offline startup and after loss of connectivity. Sleeping pose and temporary sleeping cap are the default resting presentation across the adventure map and other companion views, not a manually selected outfit. Restore equipped headwear and awake state on reconnection. Keep a localized accessible offline status alongside the visual indicator; never rely solely on animation or color. Offline study must remain usable. The previously agreed brief learning reactions may temporarily override the resting pose, but the cap and offline status remain visible and the Kuker returns to sleep afterwards. OFF-001 must connect this behavior to a shared, testable connectivity state rather than the prototype simulation. Distinguish unknown reachability from confirmed connectivity and do not claim service availability from a network interface alone. Test initial offline state, disconnect/reconnect, active lesson, reduced motion and outfit restoration.

## KUK-002 wardrobe prototype boundary
See [KUK-002](tasks/KUK-002.md). Preserve all existing starter IDs and the earned Sofia golden sash. Use a reusable catalog with collection, slot, rig compatibility, provenance and acquisition rules. Previewing a locked item never grants ownership; applying a selection requires authorization. The live sleeping cap always takes precedence over headwear during offline preview; a separate item thumbnail can show hidden headwear. Only the applied outfit persists. At most two original provisional seasonal samples (spring/Baba Marta inspired and winter) are free year-round; no seasonal expiry, purchase or final art commitment. The catalog is a local prototype, not an entitlement service.

### Catalog v1 and try-on
The immutable Variant entries in app/lib/catalog.dart double as renderer keys for rig 1. Each has a stable storage ID, slot, collection and optional required achievement. A missing requirement means free. Exhaustive switches map names and descriptions to EN/ES ARBs. Collection and slot filters intersect. Starter, Sofia Explorer and Seasons are browsing groups only.

All items use original app vector drawing code. The provisional sash.baba_marta uses red diagonal threads on ivory, inspired by Baba Marta. The head.winter sample uses a blue wool shape, light band and pompom. Both are available year-round. No claim of historical accuracy. The static headwear thumbnail uses the same drawing routine as the live rig. The temporary sleeping cap has no catalog entry.

Select one item to see it on the saved outfit. Choosing another replaces that candidate. Filters leave the candidate intact. Cancel or leave the page to discard it. Apply changes only that slot after checking rig compatibility and ownership. Offline, the live cap hides both saved and candidate hats. Reconnection reveals the current preview or the saved hat.
