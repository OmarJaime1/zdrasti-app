# Zdrasti 2.0 — product bible
Status: reconstructed working draft, 2026-12-23. Supersedes legacy assumptions; owner review welcome.

## Mission
Don't just learn Bulgarian. Live it. Help newcomers and foreigners confidently participate in everyday life in Bulgaria. Practical competencies matter more than XP, streaks or obscure academic topics. Preserve the spirit of the 2025 prototype, not its implementation.

## Product
- Free: preplanned, reviewed, downloadable courses; offline exercises, vocabulary review, grammar, phrasebook, adventure maps, boss assessments and basic customization. No account or payment required for the initial local prototype.
- Premium: a curriculum-aware AI teacher for adaptive practice, corrections, explanations, roleplay and eventually speech. Core progression never requires premium AI. Optional cosmetic purchases and seasonal items must not affect learning success.
- Platforms: responsive Flutter web, Android and iOS, subject to technical validation. Keep lessons available offline after installation/download, with explicit browser storage limits and no misleading claims about offline availability.

## Learning
CEFR A1–C2 are worlds, not fixed lesson counts. Use official descriptors to design measurable communicative competencies; begin with A1 and validate before scaling. Prioritize greetings, Cyrillic, directions, food, transport, shopping, housing, work, medical and administrative interactions, socializing and authentic spoken Bulgarian. Include register and regional variation. Culture is woven into practical situations; literature is optional unless relevant to higher-level objectives. Review generated content with native speakers and educators; track version, prerequisites, objective, answer alternatives, feedback and audio provenance. Assess retention and real-world transfer. Internal certificates are CEFR-aligned completion records, not accredited qualifications.

## Adventure
Country overview of Bulgaria -> six CEFR worlds -> regional/city chapters -> lesson stages and optional discoveries. Chapter guardians test applied skills; world guardians test level competencies. Cities can recur at increasing difficulty. Maps are original cozy illustrated overworlds, not replicas of existing games. See WORLD_MAP.md.

## Characters
Cute chibi Kukeri, player-owned customizable companion, supporting characters and regional guardians. Reactive expressions and outfits. Offline sleeping cap indicates online features are unavailable, not that learning is locked. See KUKER_SYSTEM.md.

## AI and business
Development agents build and review software and curriculum; runtime AI is a separate metered service. Benchmark Bulgarian capability and cost; compact learner context, structured feedback, limits, retries and privacy controls. No model or subscription price fixed yet. Cosmetic purchases are transparent, not randomized. Guest/local prototype first; later accounts, sync, entitlements and security.

## MVP
One small polished A1 Sofia chapter: approximately five practical lessons (greetings, asking where, directions, transport, ordering food), one chapter guardian, one reactive customizable Kuker, map discoveries, offline progress, accessible navigation. Exact prerequisites and lesson count remain provisional. No full A1 claim. No live AI or commerce needed for this slice. Later prototype a bounded AI correction feature.

## Quality and decisions
Fun, adult-friendly, culturally respectful, accessible, fast and inviting. No guilt or punishment for mistakes. Success: practical learner outcomes, delayed retention, native-speaker approval, dependable offline behavior and sustainable costs. Final art, database, animation engine, course scope, pricing and certification remain open. Launch instructional languages are English and Spanish. See DECISIONS.md for confirmed design preferences and DESIGN_SYSTEM.md for the draft interface brief. No artificial deadlines. Existing content and code may be replaced entirely.
