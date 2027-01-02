import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/revision.dart';
import 'package:zdrasti_preview/study_catalog.dart';
import 'package:zdrasti_preview/study_practice.dart';
import 'shell_test.dart' show Memory;
import 'audio_test.dart' show Rig;
import 'offline_test.dart' show Blocked;
import 'kuker_test.dart' show hit, FakeNetwork;

void main() {
  late DateTime time;
  late Revision r;
  final a = spot(alphabet.first);
  final id = a.targets.single;
  void right(Round round) =>
      expect(r.observe(Observation(round), round.exercise.answer), isTrue);
  void skip(Round round) =>
      expect(r.observe(Observation(round), [], skip: true), isTrue);
  setUp(() {
    time = DateTime.parse('2026-03-29T01:30:00+02:00');
    r = Revision(clock: () => time);
  });

  test(
    '65 exact identities with independent, validated recognition prompts',
    () {
      expect(
        reviewCards.keys,
        unorderedEquals([
          ...alphabet.map((l) => l.id),
          ...entries.map((e) => e.id),
        ]),
      );
      for (final card in reviewCards.values) {
        expect(card.revision, StudyCatalog.revision);
        expect(card.round.targets, [card.id]);
        final e = card.round.exercise;
        e.validate();
        expect(e.correct([card.id]), isTrue);
        expect(e.context, matches(RegExp('[А-Яа-я]')));
      }
      expect(r.plan().session(Batch.fresh), hasLength(10));
      expect(r.plan(ReviewGroup.letters).fresh, hasLength(30));
      expect(r.plan(ReviewGroup.words).fresh, hasLength(35));
      expect(r.plan().session(Batch.early), isEmpty);
    },
  );

  test(
    'UTC intervals, exact boundaries, early success, saturation, lapse and rollback',
    () {
      for (final (index, days) in [1, 3, 7, 14, 30, 30].indexed) {
        right(a);
        final row = r[id]!;
        expect(row.stage, (index + 1).clamp(1, 5));
        expect(row.last.isUtc, true);
        expect(row.due, time.add(Duration(days: days)));
        time = row.due.subtract(const Duration(milliseconds: 1));
        expect(r.plan().due, isEmpty);
        right(a);
        expect(r[id], same(row));
        time = row.due;
        expect(r.plan().due.single.id, id);
      }
      time = time.subtract(const Duration(days: 45));
      right(a);
      expect(r[id]!.stage, 5);
      expect(r.plan().session(Batch.early).single.targets, [id]);
      skip(a);
      expect(r[id]!.stage, 0);
      expect(r[id]!.due, time.add(const Duration(minutes: 10)));
      time = r[id]!.due;
      right(a);
      expect(r[id]!.stage, 1);
      skip(a);
      expect(r[id]!.stage, 0);
    },
  );

  test(
    'One independent observation across retries, even when the clock advances',
    () {
      final token = Observation(a);
      expect(r.observe(token, ['unknown']), false);
      expect(r[id], isNull);
      expect(r.observe(token, [a.exercise.options.last.id]), true);
      final first = r[id]!;
      expect(first.stage, 0);
      time = first.due;
      expect(r.observe(token, [id]), false);
      expect(r.observe(token, [], skip: true), false);
      expect(r[id], same(first));
      right(a);
      expect(r[id]!.stage, 1);
    },
  );
  test(
    'Match outcomes per stem, then stage, due, stable ID order and frozen selection',
    () {
      final match = pairs(alphabet).first;
      final ids = match.targets;
      expect(r.observe(Observation(match), [ids[0], ids[2], ids[1]]), true);
      expect(ids.map((k) => r[k]!.stage), [1, 0, 0]);
      time = time.add(const Duration(minutes: 1));
      for (final l in alphabet.skip(3)) {
        skip(spot(l));
      }
      time = time.add(const Duration(days: 2));
      final plan = r.plan();
      expect(plan.due.last.id, id);
      expect(plan.due.take(3).map((c) => c.id), [
        ids[1],
        ids[2],
        alphabet[3].id,
      ]);
      final session = plan.session(Batch.due);
      expect(session.map((q) => q.targets.single).toSet(), hasLength(10));
      right(session.first);
      expect(session.first.targets.single, ids[1]);
      expect(r.plan(ReviewGroup.words).due, isEmpty);
    },
  );

  test(
    'Legacy snapshot, per-row validation, unsupported versions and isolated restore',
    () async {
      final store = Memory()
        ..raw = jsonEncode({
          'study': {
            'schema': 1,
            'revision': 1,
            'latin': true,
            'letters': [id],
          },
          'speech': 0.3,
        });
      final p = await Preferences.load(store);
      expect(p.revision.plan().fresh, hasLength(65));
      right(a);
      skip(signs.first);
      for (final patch in [
        {'revision': 2},
        {'stage': -1},
        {'stage': 6},
        {'due': 0},
        {'correct': false},
        {'last': 'bad'},
        {'last': 1e30},
      ]) {
        final data = r.toJson(), rows = data['rows'] as Map;
        rows['other'] = rows[id];
        (rows[id] as Map).addAll(patch);
        store.raw = jsonEncode({...jsonDecode(store.raw!), 'revision': data});
        final restored = await Preferences.load(store);
        expect(restored.revision[id], isNull);
        expect(restored.revision['sofia.metro']!.stage, 0);
        expect(restored.study.count, 1);
        expect(restored.study.latin, true);
        expect(restored.speech, .3);
      }
      for (final key in ['policy', 'schema']) {
        expect(
          (Revision()..restore(r.toJson()..[key] = 99)).plan().fresh,
          hasLength(65),
        );
      }
    },
  );

  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Review keyboard, pending change, frozen due session, retry and summary $width',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, width == 320 ? 568 : 800);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final store = Memory(), rig = Rig(), network = FakeNetwork();
        final p = Preferences(store, clock: () => time)
          ..instruction = 'es'
          ..mode = ThemeMode.dark
          ..motion = Motion.on
          ..winter = true;
        p.study.latin = true;
        p.revision.observe(Observation(a), [id]);
        time = time.add(const Duration(minutes: 1));
        p.revision.observe(Observation(signs.first), ['sofia.metro']);
        await t.pumpWidget(
          Zdrasti(preferences: p, createPlayer: rig.create, network: network),
        );
        await t.pumpAndSettle();
        Future<void> tap(String title) => hit(t, find.text(title).first);
        await hit(
          t,
          width < 800 ? find.byTooltip('Study') : find.text('Study').first,
        );
        final link = find.text('Review');
        await t.ensureVisible(link);
        Focus.of(t.element(link)).requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        await tap('Words and phrases');
        expect(find.text('New to review · 34'), findsOneWidget);
        await tap('Letters');
        expect(find.text('Ready to review · 0'), findsOneWidget);
        await tap('Practice early');
        await hit(t, find.byKey(ValueKey(id)));
        await tap('Check');
        expect(p.revision[id]!.stage, 1);
        await tap('Back to review');
        await tap('All');
        time = p.revision[id]!.due;
        await t.pump(const Duration(seconds: 31));
        await tap('Start review');
        time = time.add(const Duration(minutes: 2));
        await network.send(t, true);
        await t.pumpAndSettle();
        expect(find.text('1 / 1'), findsOneWidget);
        expect(find.text(a.exercise.prompt.$2), findsOneWidget);
        expect(find.textContaining('Latin spelling ·'), findsNothing);
        await hit(t, find.byKey(ValueKey(id)));
        await tap('Check');
        expect(p.revision[id]!.stage, 2);
        await tap('See summary');
        expect(find.text('Correct on first try · 1'), findsOneWidget);
        await tap('Practice more');
        await tap('Start review');
        await tap('I need practice');
        final lapse = p.revision['sofia.metro']!;
        await tap('Try again');
        await hit(t, find.byKey(const ValueKey('sofia.metro')));
        await tap('Check');
        await tap('See summary');
        expect(find.text('Correct on first try · 0'), findsOneWidget);
        expect(p.revision['sofia.metro'], same(lapse));
        await tap('Finish');
        await network.send(t, false);
        await p.saved;
        expect(
          (await Preferences.load(store)).revision.toJson(),
          p.revision.toJson(),
        );
        expect(rig.players, isEmpty);
        expect(p.rewards.xp, 0);
        expect(p.progress.done, isEmpty);
      },
    );
  }

  testWidgets(
    'Spanish starter session saves checks before exit and preserves unchecked item',
    (t) async {
      final store = Memory(),
          p = Preferences(store, clock: () => time)..ui = 'es';
      await t.pumpWidget(Zdrasti(preferences: p));
      await t.pumpAndSettle();
      Future<void> tap(String title) => hit(t, find.text(title).first);
      await tap('Estudio');
      await tap('Repaso');
      await tap('Practicar elementos nuevos');
      expect(find.text('1 / 10'), findsOneWidget);
      await hit(t, find.byKey(ValueKey(id)));
      await tap('Comprobar');
      await tap('Siguiente');
      await tap('Volver a Estudio');
      await p.saved;
      final fresh = await Preferences.load(store);
      expect(fresh.revision[id]!.stage, 1);
      expect(fresh.revision.plan().fresh, hasLength(64));
    },
  );
  test(
    'Storage failure preserves the in-memory schedule and reports error',
    () async {
      final p = Preferences(Blocked());
      p.update(() => p.revision.observe(Observation(a), [id]));
      await p.saved;
      expect(p.storageError, true);
      expect(p.revision[id]!.stage, 1);
    },
  );
}
