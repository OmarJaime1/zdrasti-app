# Authoring a draft chapter

The app compiles reviewed changes to typed Dart sources. There is no runtime import or publication switch. Sofia and Plovdiv are playable internal drafts. The examples below are templates, not approved instruction. Start in `app/` with the repository Flutter installation.

## Validate and inspect

```powershell
flutter pub get
flutter gen-l10n
New-Item -ItemType Directory -Force build | Out-Null
dart tool/curriculum.dart > build/curriculum.json
dart tool/curriculum.dart bg.a1.sofia > build/sofia.json
dart tool/curriculum.dart bg.a1.plovdiv > build/plovdiv.json
flutter test test/curriculum_test.dart
```

The first inventory command walks the course. The other two filter by chapter region and retain the shared Study catalog. Unknown chapters and invalid definitions fail with a nonzero exit. The test suite invokes the same inventory function in CI. It checks generated exercise references and the registered audio catalog. Keep exported JSON local. It contains answer keys and no learner information.

The stable review path is course / world / chapter / pack revision / lesson revision / exercise ID. Objectives inherit lesson revision. For independent practice use assessment ID / form / revision / item ID. The JSON includes option IDs, accepted variants, bilingual models, hints, feedback, required objectives, mapping targets and audio provenance. Question context may be empty when target text lives in stems, choices or accepted variants. The assessment uses a placeholder hint internally and never reveals it to the learner.

## Structure

1. Read [course.dart](../../app/lib/course.dart), [curriculum.dart](../../app/lib/curriculum.dart), [sofia_lessons.dart](../../app/lib/sofia_lessons.dart) and [sofia_assessment.dart](../../app/lib/sofia_assessment.dart). Start a separate chapter module with original draft definitions. Keep shared exercise helpers in [authoring.dart](../../app/lib/authoring.dart). Use [the test fixtures](../../app/test/curriculum_test.dart) to try changes before adding a module to the course.
2. Course schema 1 targets Bulgarian (`bg`). Copy is an ordered pair of English and Spanish strings. Keep Bulgarian targets in Cyrillic. Latin spelling is optional scaffolding, never a pronunciation guide or alternate Bulgarian response. Put UI translations in the ARBs independently of instructional copy.
3. Choose immutable lowercase ASCII IDs matching `^[a-z][a-z0-9._-]{0,79}$`. Use a unique prefix. Never recycle an ID or use list positions for saved identity. World levels are A1 through C2 metadata. Empty worlds and planned regions have no available route. Each chapter nests under one world. Course, world, planned region, chapter, pack, discovery, stop, lesson, objective, assessment and form IDs are distinct. Exercise IDs are scoped to a lesson or assessment, options to a question. Study and clip IDs each have separate namespaces.
4. Pair each stable stop with its canonical LessonData object. List lessons in topological order. Prerequisites use lesson IDs, never stop IDs. Only earlier lessons in this chapter qualify. No duplicate, missing, self, cyclic or implicit cross-chapter dependencies. The final guided guardian requires every regular lesson exactly once. Optional discoveries have no mastery effect. The independent assessment is separate and optional.
5. Compile and validate the module in a test registry. When approved for integration, register the chapter under its world in course.dart. Never add duplicate lesson lookups, scoring code, schedule logic or automatic XP. Map pins, positioning, labels, art, chapter selection and reward decisions need separate presentation work before a new region can be offered. See [Plovdiv](../../app/lib/plovdiv.dart) for a second module using the same engines.

## Non-playable template

The example has two regular lessons and a guardian. Replace the illustrative fields with reviewed material before use. The exercise builders below represent all four kinds. Copy, maps and variants are typed Dart values. See the production module for complete argument lists.

```dart
const title = ('English title', 'Título en español');
const prompt = ('English instruction', 'Instrucción en español');
const hint = ('English clue', 'Pista en español');
const why = ('English explanation', 'Explicación en español');
const meanings = {'one': ('First', 'Primero'), 'two': ('Second', 'Segundo')};
final first = LessonData('sample.first', 1, title,
  (id: 'sample.goal.first', goal: prompt), [
    choose('recognize', 'А', prompt, meanings, 'one', hint, why),
    pair('match', ['А', 'Б'], meanings, ['one', 'two'], hint, why),
  ]);
final second = LessonData('sample.second', 1, title,
  (id: 'sample.goal.second', goal: prompt), [
    arrange('order', prompt, {'a': 'А', 'b': 'Б'}, ['a', 'b'], hint, why),
    writeWord('write', prompt, 'А', hint, why),
  ], requires: [first.id]);
final finalLesson = LessonData('sample.guardian', 1, title,
  (id: 'sample.goal.guardian', goal: prompt), [
    choose('check', 'Б', prompt, meanings, 'two', hint, why),
  ], requires: [first.id, second.id]);
final sample = Chapter(
  id: 'bg.a1.sample', packId: 'draft.sample', title: title,
  source: 'Replace with author and source record',
  route: [
    (stop: 'sample.start', lesson: first),
    (stop: 'sample.middle', lesson: second),
    (stop: 'sample.end', lesson: finalLesson),
  ],
  guardian: 'sample.end',
);
```

Choices require a single correct option ID. Matching answers follow stem order, with exactly one option per stem. Order tasks use stable token IDs and identical target text in both languages. For multiple Bulgarian spelling variants use Exercise with TaskKind.write and an explicit answer list. Decide case folding and terminal question-mark normalization deliberately. Do not accept transliteration. Add negative, ambiguous and positive tests for both languages.

An optional Assessment needs its own ID, form, revision, bilingual title and instructions, the **same regular lesson objects** in route order, bilingual skills keyed by objective, one objective per question, balanced perObjective coverage, minimum per skill and overall target. Exclude the guided guardian. Validate thresholds separately with educators.

## Exact references and versions

- A guided link is opt-in. Example from Sofia: `(lesson: parkContent, revision: 1, item: 'fork', option: 'right', entry: 'sofia.right', studyRevision: 1)`. The single-choice correct option must match the entry ID suffix and the target word must appear exactly once in the Bulgarian context. Use an existing single-word entry. A chapter cannot target it twice. A matching token alone cannot establish meaning. Have a reviewer verify what the question actually asks. Leave ambiguous and unsupported exercises unmapped.
- Use only registered assets. Example of an existing technical reference: `(clip: ClipId.right, revision: 1, lessonRevision: 1)`. The clip carries the exact lesson, exercise and transcript. Nonspeech fixtures use null lessonRevision. Keep new audio lists empty pending approved licensed recordings. The synthetic fixtures have been rejected for pronunciation.
- Mechanical moves preserve IDs and revisions. Change lesson revision for substantive edits to goals, prerequisites, text, keys, variants or normalization. Update dependent form revisions and reference pins deliberately. Change assessment revision for questions, thresholds or scoring. Study uses a shared teaching revision at present. Changing it can invalidate coverage and schedules across that catalog, so plan migration first. Clip and linked lesson revisions are independent. Changing the supported pack schema, storage or scheduling policy requires an explicit migration and old-save tests.
- Validate a clean save and a prior save before and after updates. Missing or stale completions must leave their dependents locked. Never rewrite historical rewards to manufacture new achievements.

## Human review process

All current inventory records are draft, with native Bulgarian, English, Spanish and pedagogy pending. Chapter source and review scopes apply to nested records unless a more specific scope is listed. Study items inherit the shared revision. Audio requires rights verification and native pronunciation review. The inventory cannot verify rendered typography, spoken quality, cultural fit, difficulty, retention, assessment validity or CEFR attainment.

For each pass copy this row into the review record. Keep the reviewed commit and inventory together. Use a reviewer-approved public identifier in public documentation.

| Content path and revision | Scope | Reviewer and role | Date | Decision | Findings and replacement revision |
|---|---|---|---|---|---|
| Exact item or explicitly enumerated range | Native BG / EN / ES / pedagogy / rights / pronunciation / assessment | Pending | — | Pending | — |

Review source, prompt, context, distractors, model, alternatives, hints, feedback, relevant audio and evidence links. Record changes in a PR, invalidate affected approvals, regenerate the inventory and repeat review for the new revision. Engineering checks cannot publish content. Release requires a separate gate and human authorization.

## Adding a city without changing earlier exercises

Pair every new lesson object with its stop. Register the chapter once, remove its planned marker and provide a projection in map_graph.dart. Keep localization, schematic pin positions, icons, explicit reward dependencies and achievement scope separate from language content. Verify both world and chapter navigation, list parity, interrupted cross-city work, chapter reset, old saves and unrelated assessment availability.

A1-001 uses two fixed vocabulary pools. Appending to the original circular pool would change the last two Sofia questions. Additional entries must use a distinct, validated pool with at least three unambiguous options and stable sequence. Keep old IDs, meanings, distractors, answer positions and revisions unchanged for an additive release. Compare old and new inventory JSON and test prior schedules. See [the chapter inventory](A1_PLOVDIV_CURRICULUM.md) and [multi-city tests](../../app/test/plovdiv_test.dart).
