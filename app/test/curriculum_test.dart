import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:zdrasti_preview/main.dart';
import 'kuker_test.dart' show hit;
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/audio_catalog.dart';
import 'package:zdrasti_preview/assessment.dart';
import 'package:zdrasti_preview/course.dart';
import 'package:zdrasti_preview/curriculum.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/revision.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'package:zdrasti_preview/sofia_assessment.dart';
import 'package:zdrasti_preview/study_catalog.dart';
import '../tool/curriculum.dart' as tool;
import 'chapter_support.dart';
import 'shell_test.dart' show Memory;
import 'offline_test.dart' show Blocked;

const label = ('Test', 'Prueba');
LessonData lesson(String id, List<String> deps, {Exercise? question}) =>
    LessonData(
      id,
      1,
      label,
      (id: 'goal.$id', goal: label),
      [question ?? park.items.first],
      requires: deps,
    );

Chapter fixture(String key, int size) {
  final route = <Location>[];
  for (var i = 0; i < size; i++) {
    route.add((
      stop: '$key.stop$i',
      lesson: lesson('$key.l$i', i == 0 ? [] : [route.last.lesson.id]),
    ));
  }
  final regular = route.map((n) => n.lesson).toList();
  final assessment = Assessment(
    id: '$key.check',
    form: '$key.form',
    revision: 1,
    title: label,
    instructions: label,
    target: size,
    perObjective: 1,
    minimum: 1,
    prerequisites: regular,
    questions: [
      for (final (i, l) in regular.indexed)
        (objective: l.objective.id, exercise: sofiaCheck.items[i].exercise),
    ],
    skills: {for (final l in regular) l.objective.id: label},
  );
  return Chapter(
    id: key,
    packId: 'pack.$key',
    title: label,
    source: 'test',
    route: [
      ...route,
      (
        stop: '$key.end',
        lesson: lesson('$key.final', regular.map((l) => l.id).toList()),
      ),
    ],
    guardian: '$key.end',
    assessment: assessment,
  );
}

Chapter draft({
  List<Location>? path,
  String? guardian,
  Assessment? form,
  List<EvidenceLink> links = const [],
  List<AssetLink> audio = const [],
  String review = 'draft',
  Copy title = label,
  int revision = 1,
}) => Chapter(
  id: 'test',
  packId: 'pack',
  title: title,
  source: 'test',
  route: path ?? sofiaChapter.route,
  guardian: guardian ?? guardianId,
  assessment: form,
  links: links,
  audio: audio,
  review: review,
  revision: revision,
);

void main() {
  testWidgets(
    'Hint opens then closes, cold resume, stale Check and restart stay ineligible',
    (t) async {
      final store = Memory();
      var p = Preferences(store)
        ..motion = Motion.on
        ..progress = through(2).select(atlas.nodes[parkId]!)
        ..attempt = Attempt(park);
      Future<void> tap(String label) => hit(t, find.text(label).first);
      Future<void> open() async {
        await t.pumpWidget(Zdrasti(preferences: p));
        await t.pumpAndSettle();
        await tap('Continue');
      }

      await open();
      await tap('Show hint');
      await tap('Show hint');
      await p.saved;
      await t.pumpWidget(const SizedBox());
      p = await Preferences.load(store);
      expect(p.attempt!.independent, false);
      await open();
      await hit(t, find.byKey(const ValueKey('right')));
      final callback = t
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Check'))
          .onPressed!;
      callback();
      callback();
      await t.pumpAndSettle();
      expect(p.attempt!.checked, true);
      expect(p.attempt!.index, 0);
      expect(p.revision['sofia.right'], isNull);
      await hit(t, find.byTooltip('Restart lesson'));
      await hit(t, find.widgetWithText(FilledButton, 'Restart lesson'));
      expect(p.attempt!.checked, false);
      expect(p.attempt!.independent, false);
      await hit(t, find.byKey(const ValueKey('left')));
      await tap('Check');
      expect(p.revision['sofia.right'], isNull);
    },
  );

  test(
    'Runtime inventory is deterministic, complete and shares the merged answer bank',
    () {
      final data = tool.inventory();
      expect(jsonEncode(data), jsonEncode(tool.inventory()));
      expect((tool.inventory(sofiaChapter.id)['worlds'] as List), hasLength(1));
      expect(() => tool.inventory('missing'), throwsFormatException);
      expect(course.worlds.map((w) => w.level), Level.values);
      expect(course.chapters.length, 2);
      expect(course.lessons.length, 11);
      expect(sofiaChapter.publishable, false);
      expect(sofiaChapter.assessment, same(sofiaCheck));
      expect(sofiaCheck.items.length, 10);
      expect(sofiaChapter.pack.lessons.expand((l) => l.items).length, 25);
      expect(sofiaChapter.audio.length, 5);
      expect(alphabet.length, 30);
      expect(sofiaEntries.length, 24);
      expect(entries.length, 35);
      expect(reviewCards.length, 65);
      expect(sofiaChapter.pack.lessons.map((l) => l.id), sequence);
      for (final l in chapterLessons) {
        expect(course.lessons[l.id], same(l));
        expect(l.revision, 1);
        expect(stopFor(l.id)!.id, course.stopFor(l.id));
        for (final e in l.items) {
          expect(
            course.lessons[l.id]!.items.singleWhere((q) => q.id == e.id),
            same(e),
          );
        }
      }
      expect(
        sofiaChapter.discoveries,
        atlas
            .inRegion(Region.chapter)
            .where((n) => n.kind == StopKind.discovery)
            .map((n) => n.id),
      );
    },
  );

  test(
    'Different chapter sizes share real lookup, progression, restore and assessment gates',
    () {
      final a = fixture('alpha', 1), b = fixture('beta', 3);
      final c = Curriculum('demo', [
        World('begin', Level.a1, [a, b]),
      ]);
      var done = <String>{};
      for (final chapter in [a, b]) {
        expect(c.canAssess(chapter.id, done), false);
        expect(c.eligible(chapter.guardian, done), false);
        expect(
          c.complete(chapter.id, done, finishData(chapter.route.last.lesson)),
          same(done),
        );
        for (final n in chapter.route) {
          expect(c.stopFor(n.lesson.id), n.stop);
          expect(c.eligible(n.stop, done), true);
          final result = finishData(c.lessons[n.lesson.id]!);
          expect(
            c.complete(chapter == a ? b.id : a.id, done, result),
            same(done),
          );
          expect(c.canAssess(chapter.id, done), n.stop == chapter.guardian);
          done = c.complete(chapter.id, done, result);
          expect(done, contains(n.stop));
          expect(c.complete(chapter.id, done, result), same(done));
          expect(c.restore(jsonDecode(jsonEncode(c.encode(done)))), done);
        }
        if (chapter == a) {
          expect(c.eligible(b.route[1].stop, done), false);
        }
      }
      MapGraph display(Chapter chapter) => MapGraph(
        [
          for (final n in chapter.route)
            Stop(
              n.stop,
              Region.chapter,
              n.stop == chapter.guardian ? StopKind.guardian : StopKind.lesson,
              CopyKey.park,
              const Offset(.5, .5),
              content: n.lesson.id,
              requires: c.prerequisites(n.stop).toList(),
            ),
        ],
        registry: c,
        chapterId: chapter.id,
      );
      final ga = display(a), gb = display(b);
      var progress = MapProgress.forGraph(ga);
      expect(
        progress.complete(finishData(b.route.first.lesson)),
        same(progress),
      );
      for (final n in a.route) {
        progress = progress.complete(finishData(n.lesson));
      }
      expect(progress.finished, true);
      progress = MapProgress.restore(progress.toJson(), graph: gb);
      expect(progress.finished, false);
      expect(progress.count, 0);
      expect(progress.eligible(gb.route.last), false);
      expect(progress.eligible(gb.route[1]), false);
      for (final n in b.route) {
        expect(progress.next.id, n.stop);
        progress = progress
            .select(gb.stopFor(n.lesson.id)!)
            .complete(finishData(n.lesson));
        progress = MapProgress.restore(progress.toJson(), graph: gb);
        expect(progress.current.id, n.stop);
      }
      expect(progress.done, done);
      expect(progress.count, 3);
      final stale = c.encode(done)..[b.route[1].stop] = 2;
      expect(c.restore(stale), {
        a.route.first.stop,
        a.guardian,
        b.route.first.stop,
      });
      expect(
        c.complete('alpha', {}, finishData(lesson('alpha.l0', []))),
        isEmpty,
      );
    },
  );

  test(
    'Unsupported metadata, malformed paths, copy and question references fail closed',
    () {
      final w = World('begin', Level.a1, [sofiaChapter]);
      for (final fn in <void Function()>[
        () => Curriculum('x', [w, w]),
        () => Curriculum('x', [w], schema: 2),
        () => Curriculum('x', [w], target: 'ru'),
        () => Curriculum('x', [w], languages: ['en']),
        () => Curriculum('x', [
          World('begin', Level.a1, [sofiaChapter, sofiaChapter]),
        ]),
        () => draft(revision: 0),
        () => draft(review: 'approved'),
        () => draft(title: ('a', '')),
        () => draft(guardian: parkId),
        () => draft(form: fixture('alpha', 1).assessment),
        () => draft(
          path: [
            (stop: 'one', lesson: hello),
            (stop: guardianId, lesson: lesson('z', [])),
          ],
        ),
        () => draft(
          path: [
            (stop: 'one', lesson: hello),
            (stop: 'one', lesson: lesson('z', [hello.id])),
          ],
          guardian: 'one',
        ),
        () => DraftPack([
          lesson('one', ['missing']),
        ]),
        () => DraftPack([
          lesson('a', ['a']),
        ]),
        () => DraftPack([
          lesson('a', ['b']),
          lesson('b', ['a']),
        ]),
        () => DraftPack([
          lesson('a', []),
          lesson('b', ['a', 'a']),
        ]),
        () => DraftPack([
          lesson(
            'a',
            [],
            question: Exercise(
              'q',
              TaskKind.choice,
              prompt: label,
              hint: label,
              why: label,
              answer: ['missing'],
            ),
          ),
        ]),
        () => draft(
          audio: [(clip: ClipId.water, revision: 2, lessonRevision: 1)],
        ),
        () => draft(
          audio: [(clip: ClipId.water, revision: 1, lessonRevision: 0)],
        ),
      ]) {
        expect(fn, throwsFormatException);
      }
    },
  );

  test(
    'Reject stale, duplicate, unsupported and misattributed evidence links',
    () {
      EvidenceLink link({
        String l = parkContent,
        int v = 1,
        String q = 'fork',
        String key = 'right',
        String target = 'sofia.right',
        int sv = 1,
      }) => (
        lesson: l,
        revision: v,
        item: q,
        option: key,
        entry: target,
        studyRevision: sv,
      );
      for (final invalid in [
        link(l: 'x'),
        link(v: 0),
        link(q: 'x'),
        link(q: park.items[1].id),
        link(key: 'left'),
        link(target: 'sofia.left'),
        link(target: 'bad'),
        link(sv: 0),
        link(l: challengeContent),
        link(l: foodContent, q: 'drink', key: 'water', target: 'sofia.please'),
      ]) {
        expect(() => draft(links: [invalid]), throwsFormatException);
      }
      expect(() => draft(links: [link(), link()]), throwsFormatException);
    },
  );

  test('Only explicit independent checks contribute once with policy 1', () {
    var time = DateTime.utc(2026);
    final r = Revision(clock: () => time);
    for (final l in chapterLessons) {
      final a = Attempt(l);
      for (final e in l.items) {
        a.edit(e.kind == TaskKind.write ? [e.answer.first] : e.answer);
        expect(r.checkGuided(a), true);
        expect(r.checkGuided(a), false);
        a.advance();
      }
      expect(a.finish(), isNotNull);
    }
    expect(r.plan().early.map((c) => c.id).toSet(), {
      'sofia.right',
      'sofia.stop',
      'sofia.water',
    });
    final row = r['sofia.right']!;
    expect(row.stage, 1);
    r.checkGuided(Attempt(park)..edit(['right']));
    expect(r['sofia.right'], same(row));
    time = row.due;
    final fake = LessonData(park.id, 1, park.title, park.objective, park.items);
    r.checkGuided(Attempt(fake)..edit(['right']));
    expect(r['sofia.right'], same(row));
    r.checkGuided(Attempt(park)..edit(['right']));
    expect(r['sofia.right']!.stage, 2);
  });

  test(
    'Miss survives retry, restart and reload past due. Hint and malformed guards suppress credit',
    () {
      var time = DateTime.utc(2026);
      final r = Revision(clock: () => time);
      final a = Attempt(park)..edit(['left']);
      r.checkGuided(a);
      final miss = r['sofia.right']!;
      expect(miss.due, time.add(const Duration(minutes: 10)));
      time = miss.due;
      a.retry();
      a.edit(['right']);
      r.checkGuided(a);
      a.restart();
      final saved = Attempt.restore(park, a.toJson())!..edit(['right']);
      r.checkGuided(saved);
      expect(r['sofia.right'], same(miss));
      for (final raw in [
        (Attempt(park)..revealHint()).toJson(),
        Attempt(park).toJson()..remove('evidence'),
        Attempt(park).toJson()
          ..['evidence'] = {
            'version': 1,
            'closed': ['bad'],
          },
        Attempt(park).toJson()..['evidence'] = null,
      ]) {
        final restored = Attempt.restore(park, raw)!..edit(['right']);
        expect(r.checkGuided(restored), true);
        expect(r['sofia.right'], same(miss));
      }
      final hinted = Attempt(ticket)
        ..revealHint()
        ..edit(['ticket']);
      r.checkGuided(hinted);
      expect(r['sofia.stop'], isNull);
    },
  );

  test(
    'Real merged REV-001 snapshot round trips apart from conservative guard',
    () async {
      final store = Memory()
        ..raw = File('test/fixtures/rev001.json').readAsStringSync();
      final old = jsonDecode(store.raw!) as Map;
      final p = await Preferences.load(store);
      expect(p.storageError, false);
      expect(p.rewards.xp, 150);
      expect(p.rewards.ownsGold, true);
      expect(p.attempt!.independent, false);
      expect(p.latest!.responses, hasLength(10));
      expect(p.assessment!.index, 1);
      expect(
        p.revision.plan().fresh.map((c) => c.id),
        plovdivEntries.map((e) => e.id),
      );
      p.update(() {});
      await p.saved;
      final current = jsonDecode(store.raw!) as Map;
      expect(current['attempt'].remove('evidence')['closed'], ['fork']);
      expect(current, old);
      p.update(() => p.revision.checkGuided(p.attempt!));
      await p.saved;
      expect(jsonDecode(store.raw!)['revision'], old['revision']);
    },
  );
  test('Failed storage still holds guard and result without reward', () async {
    final p = Preferences(Blocked())..attempt = Attempt(park);
    p.attempt!.edit(['right']);
    p.update(() => p.revision.checkGuided(p.attempt!));
    await p.saved;
    expect(p.storageError, true);
    expect(p.rewards.xp, 0);
    expect(p.revision['sofia.right']!.stage, 1);
    expect(p.attempt!.independent, false);
  });
}
