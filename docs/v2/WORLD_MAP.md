# Adventure map — creative and technical brief
Status: direction agreed; layout and art pending review.

## Hierarchy
Bulgaria country overview contains six CEFR world gateways (A1, A2, B1, B2, C1, C2). Each opens a separate explorable world map of Bulgarian cities or regions represented as chapters. A chapter opens a detailed local scene with lesson nodes; optional side quests and chapter guardians complement core lessons. The world guardian is a distinct level assessment, unlocked by demonstrated prerequisite mastery. Geography is an illustrative framing, not a restriction: cities can recur at higher levels. Do not assign arbitrary lesson counts to CEFR.

## Creative direction
Original cozy, colorful 2D illustrated adventure with a slightly elevated/isometric-looking perspective, readable silhouettes, warm materials, Bulgarian architecture and folklore, and hand-crafted paths. Inspired by classic connected-node overworlds; no copying proprietary characters, maps, assets, UI or exact layouts. Not a real navigation map. Country view: recognizable Bulgaria silhouette, Danube north, Black Sea east, mountains, plains and six clearly distinct gateways. World view: regional hubs and paths. Sofia chapter: Vitosha backdrop, Alexander Nevsky Cathedral, metro, tram, bakery, apartment buildings, park, playful broken paving tile and friendly street dog. Add optional contextual phrases and discoveries. Keep folklore respectful and humor affectionate.

## Interaction
Freely pannable 2D map, zoom within bounds, responsive framing, tap/click nodes and preview sheet. Clear locked/available/completed states using shapes/icons and text as well as color. Animate Kuker along path after selecting a reachable lesson; offer instant navigation and reduced motion. Provide Continue, recenter, zoom controls, keyboard access and equivalent accessible list. Avoid forcing exploration before study. Side quests do not block progression. Offline core map and lessons work from installed/downloaded packs.

## Technical candidates
Prototype Flutter InteractiveViewer or custom viewport first, compare Flame only if necessary. Separate map graph from art: world/chapter IDs, normalized coordinates, path polylines, prerequisite IDs, content references, hotspot metadata, camera bounds and asset manifest. Terrain, paths, decorations, characters and UI are separate layers. Asset sizes and decode budgets measured on representative phones and browsers. Use semantic widgets for controls; test resizing, panning, zoom, hit targets, unlock logic, persistence and reduced motion.

## Art briefs
1. Country overview: wide landscape original storybook map of Bulgaria, six numbered gateway locations with room for programmatically rendered CEFR labels. Recognizable landmarks, clean paths, readable at small scale. Concept only, not production tiles.
2. Sofia chapter: closer elevated illustrated city scene, winding path with five distinct lesson locations and guardian plaza, street dog, cracked sidewalk, bakery, tram, metro and Vitosha. Clear spaces for runtime buttons and labels. Same palette and character style as country overview.
3. A1 world overview (next refinement): multiple city/region chapters on one map; content priorities determine sequence.

## Acceptance for first map spike
One data-driven Sofia chapter renders at mobile and desktop sizes; select and resume lessons; unlock next node only when prerequisites met; persist local progress; guardian locked until required lessons pass; optional hotspot; keyboard/list alternative; no internet required for bundled content. Document rendering tradeoffs before locking engine. Exact city mapping, art, lesson count and world names are provisional.

## MAP-001 implementation boundary
See [MAP-001](tasks/MAP-001.md). The first spike uses a schematic country/A1 hierarchy and one detailed Sofia prototype, the existing directions sample plus a clearly labeled test checkpoint, and a guardian preview that cannot award assessment completion. This demonstrates graph rules and local demo progress only. Final lesson sequence, artwork, offline launch and real mastery remain deferred; no final curriculum decision is implied.

## GAME-001 boundary
Replace the demo sequence with five draft lesson locations (neighborhood, metro, park, tram and bakery), then a chapter guardian guided practice challenge. Keep the optional dog, map/list parity and no next-world unlock. See [GAME-001](tasks/GAME-001.md). Old technical completion is not new course mastery. Art, final assessment and human content review remain pending.

## A1-001 boundary
See [A1-001](tasks/A1-001.md). First multi-city prototype uses existing schematic A1 world with available Sofia and Plovdiv pins; Varna and A2–C2 planned. Plovdiv has four regular locations and a guided chapter guardian. Recommend Sofia first but no cross-city prerequisite; each city has independent local progression and reset. Continue/resume and back navigation identify actual chapter, and a single active guided attempt cannot be silently replaced. Keep original map/list behavior and real offline cap. Final illustration, bosses, world guardian and full A1 coverage remain separate.

### A1-001 navigation

The country opens the A1 world. Sofia is suggested first and Plovdiv can be selected immediately. Both map and list show regular lesson counts. Completed city status includes its guardian. A city selection changes the active graph. Opening it goes to the first incomplete lesson or the first replay. The breadcrumb and system Back return to the same city on the world map. The schematic uses existing art and five pins for numbers, prices, shopping, café and guardian, joined using the active graph's edges.

Continue uses the current chapter's saved attempt or its next eligible stop. The city-labeled resume action returns directly to a saved lesson from the world or another chapter. Viewing a different city never replaces work. Starting a different lesson requires explicit confirmation. Sofia independent practice is available only through the Sofia guardian. Varna and higher levels remain planned.
