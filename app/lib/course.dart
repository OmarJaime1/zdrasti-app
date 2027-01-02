import 'plovdiv.dart';
export 'plovdiv.dart' show plovdivChapter;
import 'audio_catalog.dart';
import 'curriculum.dart';
import 'sofia_lessons.dart';
import 'sofia_assessment.dart';
import 'sofia_ids.dart';

final sofiaChapter = Chapter(
  id: 'bg.a1.sofia',
  packId: 'zdrasti.sofia',
  title: ('Sofia', 'Sofía'),
  source: 'A1_SOFIA_CURRICULUM.md',
  route: [...regularStops, (stop: guardianId, lesson: guardian)],
  guardian: guardianId,
  assessment: sofiaCheck,
  discoveries: const ['sofia.dog', 'sofia.note'],
  links: const [
    (
      lesson: parkContent,
      revision: 1,
      item: 'fork',
      option: 'right',
      entry: 'sofia.right',
      studyRevision: 1,
    ),
    (
      lesson: ticketContent,
      revision: 1,
      item: 'stop',
      option: 'stop',
      entry: 'sofia.stop',
      studyRevision: 1,
    ),
    (
      lesson: foodContent,
      revision: 1,
      item: 'drink',
      option: 'water',
      entry: 'sofia.water',
      studyRevision: 1,
    ),
  ],
  audio: const [
    (clip: ClipId.metro, revision: 1, lessonRevision: 1),
    (clip: ClipId.right, revision: 1, lessonRevision: 1),
    (clip: ClipId.water, revision: 1, lessonRevision: 1),
    (clip: ClipId.breeze, revision: 1, lessonRevision: null),
    (clip: ClipId.tap, revision: 1, lessonRevision: null),
  ],
);
final course = Curriculum('zdrasti.bg', [
  World(
    'bg.a1',
    Level.a1,
    [sofiaChapter, plovdivChapter],
    planned: const ['bg.a1.varna'],
  ),
  for (final level in Level.values.skip(1))
    World('bg.${level.name}', level, []),
]);
