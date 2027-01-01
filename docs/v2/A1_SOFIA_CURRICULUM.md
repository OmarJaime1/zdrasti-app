# A1 Sofia — draft curriculum framework

Status: provisional learning design for engineering and subsequent native-speaker/pedagogical review. No human review or accreditation claimed. This is a small introductory chapter, not complete A1 coverage. English and Spanish are independent instructional languages; Bulgarian is the target. Practical communication for adults and newcomers to Bulgaria comes first.

## Reference framework
Council of Europe, CEFR global scale: https://www.coe.int/en/web/common-european-framework-reference-languages/table-1-%20cefr-3.3-common-reference-levels-global-scale
Descriptor search: https://www.coe.int/en/web/common-european-framework-reference-languages/cefr-descriptors-search
2020 Companion Volume: https://rm.coe.int/16809ea0d4
Use the A1 scales for basic interaction, personal information, familiar signs, short simple instructions, requesting things, numbers/prices and food/drink. These are paraphrased design anchors, not certified mappings. Complex travel arrangements and independent navigation can be A2 or higher; teach only very basic supported phrases here. Verify exact descriptor references and alignment during review.

## Proposed Sofia chapter
| Stable draft objective ID | Scenario | Learner can-do goal | Language focus / draft examples |
|---|---|---|---|
| a1.sofia.greet | Meet a neighbor | Greet and say name; choose polite greeting | Здравейте; Здрасти; Казвам се…; Благодаря |
| a1.sofia.where | Ask for a place | Ask where a familiar place is, politely | Извинете, къде е метрото?; Къде е…? |
| a1.sofia.directions | Follow a short reply | Recognize a small set of simple direction words with visual support | наляво; надясно; направо; тук |
| a1.sofia.transport | At the metro/tram | Recognize familiar signs; ask about a ticket or stop using rehearsed phrases | метро; спирка; билет; Един билет, моля. |
| a1.sofia.food | At a bakery | Request one familiar item and recognize a simple price question | Една баница, моля.; Колко струва?; вода |
| a1.sofia.guardian | Short everyday scenario | Combine greetings, a location request and simple food/transport requests | New but equivalent prompts; no memorized exact sequence required |

Objective IDs are not lesson or exercise IDs. Lesson count and order remain provisional. Cyrillic support begins in each lesson with short letter/word recognition and optional transliteration as a scaffold, not a substitute for Bulgarian script. Keep formal/informal register explicit. Provide context, model, guided recognition, recall, then transfer to a new example. Sessions target 5–15 minutes without timers; engineering fixtures may be much shorter. Keep optional practice and retries free, no punitive lives or artificial streak requirements. Listening/speaking need reviewed audio and appropriate assessment later; text-only interactions cannot establish spoken proficiency.

## Content contract and review
Each pack/lesson/exercise has stable IDs and version, objective reference, target Bulgarian, instruction-localized EN/ES prompts/options/feedback, explicit accepted answers, register/context where relevant, prerequisites and review metadata. Store target text separately from UI strings and from translations. Review gates: draft -> language reviewed (native Bulgarian + competent EN/ES reviewers) -> pedagogy reviewed -> publishable after both checks and validation. Track review scope, reviewer identity/role, date and content revision only when actual review occurred. Any substantive revision invalidates affected approvals. Never fabricate reviewer metadata. No copyrighted textbook copying; provenance for future audio/images. Test alternatives, feedback, script accuracy, diacritics, ambiguity and realistic context. A guardian is a chapter check, not an official certificate or proof of CEFR level. Full A1 requires wider competencies and receptive/productive assessment.

## LRN-001 boundary
Implement the engine with one short, clearly marked draft technical lesson based on the existing metro sample, exercising the supported types. The five-lesson curriculum above remains a proposal for GAME-001 and later content review. Do not silently convert legacy demo progress into course mastery, or publish draft content as reviewed.

## GAME-001 boundary
Implement the five proposed objectives in one internal playable chapter, using original short draft content and a guided guardian practice scenario. Keep draft labels and a revision-specific review inventory. No human review is implied by implementing or merging the software; publication and assessed progression require actual language and pedagogy approval. See [GAME-001](tasks/GAME-001.md).

## GAME-001 internal review inventory

Pack zdrasti.sofia, schema 1, version 1. Original practice scenarios based on this brief, with the LRN-001 metro fixture adapted to the chapter. Each exercise ID is scoped to the lesson and shares its revision. All rows await native Bulgarian, English and Spanish language review and pedagogical review.

| Content ID | Revision | Objective | Tasks | Review |
|---|---:|---|---:|---|
| sofia.practice.hello | 1 | a1.sofia.greet | 4 | Pending |
| sofia.practice.where | 1 | a1.sofia.where | 4 | Pending |
| sofia.practice.park | 1 | a1.sofia.directions | 4 | Pending |
| sofia.practice.ticket | 1 | a1.sofia.transport | 4 | Pending |
| sofia.practice.food | 1 | a1.sofia.food | 4 | Pending |
| sofia.practice.guardian | 1 | a1.sofia.guardian | 5 | Pending |

The guardian revisits greetings, location, directions, a ticket and a drink in that order. Review each prompt against the models, available alternatives and correction text in both languages. Check register, Cyrillic guidance, natural word order, number agreement, spelling variants, cultural notes, ambiguity and teaching sequence. Record actual reviewers, dates and covered revisions only after review. Recheck revised material. Completion records participation in guided draft practice only.

## ASM-001 boundary
See [ASM-001](tasks/ASM-001.md). Add one distinct optional draft independent-practice check after the five lessons, without replacing guided guardian or its existing rewards. Proposed form: ten items, two per objective, one point each; practice target 8/10 with at least one correct per objective. Delayed feedback and targeted review; no timer, negative points, XP, mastery or certificate. This threshold is an engineering/playtesting choice, not validated standard-setting. Retakes on the same form do not prove delayed retention. Record assessment ID/revision, item-objective mapping and actual review status; human language/pedagogy review and validation remain mandatory before assessed use or publication.

### ASM-001 internal review inventory

Assessment sofia.independent, form sofia.walk, revision 1. Original compiled draft prompts in app/lib/sofia_assessment.dart using the existing Sofia vocabulary and exercise builders. Item IDs are scoped to this form revision. Every row awaits native Bulgarian, English and Spanish language review and pedagogical review.

| Objective | First item | Second item | Review |
|---|---|---|---|
| a1.sofia.greet | 1 counter · polite choice | 6 introduce · order | Pending |
| a1.sofia.where | 2 station · Cyrillic recall | 7 opening · choice | Pending |
| a1.sofia.directions | 3 crossing · choice | 8 turn · Cyrillic recall | Pending |
| a1.sofia.transport | 4 fare · order | 9 signs · match | Pending |
| a1.sofia.food | 5 drink · choice | 10 snack · order | Pending |

Review register, task equivalence, answer alternatives, spelling, plausible distractors and the explanations in each language. The station item accepts the taught question with or without the polite opening and optional final question mark. The direction item asks for one unpunctuated word. Case and whitespace follow the existing conservative normalization. Revisit item independence and the proposed target before assessed use. Retaking this fixed text form cannot establish retention, oral competence or a CEFR level.

### AUD-001 draft listening inventory

Audio catalog 1. All three are local synthetic Bulgarian samples with native pronunciation, stress, register, EN/ES meaning and pedagogical review pending. See [source and license inventory](AUDIO.md). No human approval, assessed listening or speaking claim. Existing lesson and assessment revisions remain unchanged. The optional Study activity reuses these phrases for meaning recognition with voluntary transcript support.

| Audio ID | Revision | Guided lesson and exercise | Bulgarian |
|---|---:|---|---|
| bg.metro | 1 | sofia.practice.where / place | Извинете, къде е метрото? |
| bg.right | 1 | sofia.practice.park / fork | Надясно |
| bg.water | 1 | sofia.practice.food / drink | Вода, моля. |

Owner playback feedback: the three revision-one synthetic speech samples are unsuitable as pronunciation models. AUD-001 is accepted for internal audio engineering only. Replace and review these clips under AUD-002 before learner publication or assessed listening; keep the text curriculum and prior review gates unchanged.

## STD-001 boundary
See [STD-001](tasks/STD-001.md). Owner requests approachable Cyrillic learning for Latin-script readers, including deceptive glyphs and sound equivalents. Teach all 30 letters, distinguishing official transliteration from pronunciation, with localized EN/ES explanations, letterform comparisons, practical signs and short recognition practice. Reuse the Sofia vocabulary for a small offline word/phrase catalog. Latin aid is optional, never a substitute for Cyrillic recall. No use of rejected synthetic audio as new pronunciation instruction. All new material remains draft pending native Bulgarian, EN/ES and pedagogical review.

### STD-001 revision 1 review inventory

All material below is an original internal draft based on the five Sofia objectives. Native Bulgarian, pedagogy, EN/ES localization and typography reviews are **pending for every item**, including distractors, usage, sound cues and example meanings. No approved recordings. The authoritative strings are in [study_catalog.dart](../../app/lib/study_catalog.dart). Guided and assessment revisions remain unchanged.

Each ID is `letter.` plus the lowercase hexadecimal uppercase Unicode value. Each item includes case recognition and an example. Familiar АКМОТ, deceptive ВНРСУХ, remaining discoveries БГДЕЖЗИЙЛПФЦЧШЩЪЬЮЯ. Sketches cover т, и and п. Check both the print and handwritten variants.

А · автобус / Б · билет / В · вода / Г · гара / Д · ден / Е · метро / Ж · жена / З · зала / И · име / Й · трамвай / К · кафе / Л · ляво / М · моля / Н · наляво / О · осем / П · парк / Р · река / С · спирка / Т · такси / У · улица / Ф · фурна / Х · хляб / Ц · цена / Ч · чай / Ш · шоколад / Щ · поща / Ъ · къде / Ь · шофьор / Ю · юг / Я · ябълка

Shared card, phrase and recall inventory with ID suffixes after `sofia.`

- greetings — hello (Здравейте!), friend (Здрасти!), name (Казвам се Мира.)
- places — where (къде), location (Къде е метрото?), left (наляво), right (надясно), straight (направо), here (тук), park (парк)
- transport — metro (метро), stop (спирка), tram (трамвай), ticket (билет), one (Един билет, моля.)
- food — pastry (баница), banitsa (Една баница, моля.), water (вода), drink (Вода, моля.), price (Колко струва?)
- polite — excuse (Извинете!), please (моля), thanks (Благодаря!), politemetro (Извинете, къде е метрото?)

Sign rounds reuse metro, stop, pastry and water. Review recognition, case matching and lookalike prompts in [study_practice.dart](../../app/lib/study_practice.dart). No new evidence of mastery is inferred.

References include [BERON alphabet](https://beron.mon.bg/rechnik/15), [Medical University Sofia letter names](https://deos.mu-sofia.bg/sector_bulgarian_programs/materiali/grammar/2%20Bulg%20alphabet%20exercice%201.pdf#page=2), [Transliteration Act, articles 4–6](https://www.mvr.bg/upload/17982/закон-за-транслитерацията.pdf) for Latin spelling and [Bulgarian Cyrillic forms](https://bulgarianalphabet.com/bulgarian-cyrillic/) for shape variation. Latin spellings help decode signs. Approximate pronunciation guidance is separate and needs human review.

## LRN-002 boundary
See [LRN-002](tasks/LRN-002.md). Preserve all existing Sofia content identities, revisions and answer behavior while consolidating definitions in a reusable registry. Add repeatable validation and revision-specific draft review inventory plus authoring templates. Only explicitly mapped unassisted first checks of selected guided single-choice items may contribute provisional recognition evidence to Study revision; no mastery inferred from lesson completion or assessment. All actual language, pedagogy, typography, pronunciation and assessment validation remain pending. A second chapter is a test-only fixture, not a new course offering.

### LRN-002 review inventory and explicit recognition evidence

Run [the authoring checks](CONTENT_AUTHORING.md) for a deterministic full or chapter-only JSON export. The sole registered chapter is bg.a1.sofia, pack zdrasti.sofia version 1. The six guided lessons with 25 exercises, six objectives, sofia.independent / sofia.walk revision 1 with ten questions, 30 letters and 24 entries are unchanged. Existing 54 revision cards and five technical clips retain their identities. All human review and independent assessment validation are pending. The speech fixtures remain rejected as pronunciation models.

| Lesson at revision 1 | Choice item | Correct option | Study revision 1 target | Narrow evidence |
|---|---|---|---|---|
| sofia.practice.park | fork | right | sofia.right | The sign Надясно asks for the direction at a fork. |
| sofia.practice.ticket | stop | stop | sofia.stop | The prompt explicitly asks what Спирка identifies. |
| sofia.practice.food | drink | water | sofia.water | The question asks only which drink is requested in Вода, моля. It provides no evidence for моля. |

Guided context can contain a teaching explanation. These links measure recognition in that context only. An explicit hint suppresses evidence for either outcome. No inference from other words, matching, ordered sentences, writing, challenge, assessment answers, XP or completion. Reconfirm target choice and pedagogical suitability if any linked revision changes.
