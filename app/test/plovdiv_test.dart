import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/audio_catalog.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/network.dart';
import 'package:zdrasti_preview/plovdiv.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/revision.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'package:zdrasti_preview/study_catalog.dart';
import '../tool/curriculum.dart' as tool;
import 'chapter_support.dart';
import 'kuker_test.dart' show FakeNetwork, art;
import 'map_test.dart' show pin, row, tap, showApp;
import 'rewards_test.dart' show recap;
import 'shell_test.dart' show Memory;

Memory legacy() =>
    Memory()..raw = File('test/fixtures/lrn002.json').readAsStringSync();
void finish(Preferences p, LessonData l) {
  final a = recap(l);
  p.attempt = a;
  final result = a.finish()!;
  p.finish(a, result);
  expect(p.finish(a, result), isNull);
}

void main() {
  testWidgets('Sofia practice stays separate at a completed Plovdiv guardian', (
    t,
  ) async {
    final store = legacy();
    final p = await Preferences.load(store);
    var progress = p.progress.enter(plovdivAtlas);
    for (final n in plovdivChapter.route) {
      progress = progress.complete(finishData(n.lesson));
    }
    p.update(() => p.progress = progress.select(progress.guardian));
    await p.saved;
    final restored = await Preferences.load(store);
    expect(restored.rewards.xp, 280);
    expect(restored.canAssess, true);
    await showApp(t, restored);
    expect(find.text('Resume independent practice'), findsNothing);
    expect(find.text('Latest draft result'), findsNothing);
    expect(find.text('Replay challenge'), findsOneWidget);
    await tap(t, find.text('Reset map preview progress'));
    await tap(t, find.text('Reset preview'));
    expect(restored.progress.count, 0);
    expect(restored.rewards.xp, 280);
    expect(restored.assessment!.index, 1);
    expect(restored.latest!.responses, hasLength(10));
    expect(restored.attempt!.lesson, park);
    expect(restored.outfit.sash, Variant.sofiaGold);
  });

  test(
    'Invalid Plovdiv prefixes never backfill XP or erase valid Sofia data',
    () async {
      final snapshot = through(6).enter(plovdivAtlas).toJson();
      (snapshot['done'] as Map<String, int>).addAll({
        numbersId: 0,
        pricesId: 1,
        shopId: 1,
        cafeId: 1,
        marketId: 1,
      });
      final store = Memory()
        ..raw = jsonEncode({
          'map': snapshot,
          'rewards': {
            'version': 1,
            'milestones': [marketId, cafeId],
          },
        });
      final p = await Preferences.load(store);
      expect(p.progress.done, through(6).done);
      expect(p.rewards.xp, 150);
      expect(p.progress.next.id, numbersId);
      expect(p.progress.guardian.id, marketId);
    },
  );

  test(
    'Plovdiv draft and additive cards keep all prior choices in exact order',
    () {
      final inventory = tool.inventory(plovdivChapter.id);
      final world = (inventory['worlds'] as List).single;
      expect(world['chapters'].single['id'], 'bg.a1.plovdiv');
      expect(plovdivChapter.pack.lessons.map((l) => l.items.length), [
        4,
        4,
        4,
        4,
        5,
      ]);
      expect(plovdivChapter.publishable, false);
      expect(plovdivChapter.assessment, isNull);
      final ids = <String>{};
      for (final l in plovdivChapter.pack.lessons) {
        expect(l.revision, 1);
        expect(finishData(l).lesson, same(l));
        for (final e in l.items) {
          expect(ids.add(e.id), true);
          expect(AudioCatalog.forItem(l, e), isNull);
          if (e.kind == TaskKind.write) {
            expect(e.correct([transliterate(e.answer.first)]), false);
          }
        }
      }
      expect(plovdivChapter.links.length, 3);
      expect(
        entries.map((e) => e.bg.toLowerCase()).toSet().length,
        entries.length,
      );
      for (final (i, e) in sofiaEntries.indexed) {
        final q = reviewCards[e.id]!.round.exercise;
        final expected = [
          sofiaEntries[(i + 1) % 24],
          sofiaEntries[(i + 2) % 24],
        ]..insert(i % 3, e);
        expect(q.context, e.bg);
        expect(q.options.map((o) => o.id), expected.map((x) => x.id));
        expect(q.options.map((o) => o.label), expected.map((x) => x.meaning));
      }
      expect(lookup('yabalka', Topic.shopping, 'en').first.id, 'plovdiv.apple');
      expect(lookup('cuenta', Topic.food, 'es').first.id, 'plovdiv.bill');
    },
  );

  test(
    'Independent typed routes, forged results, stale rows and safe navigation restore',
    () {
      var p = through(6).enter(plovdivAtlas);
      expect(p.finished, false);
      expect(p.count, 0);
      expect(p.complete(finishData(marketWalk)), same(p));
      expect(p.complete(finishData(hello)), same(p));
      expect(
        p.complete(
          finishData(
            LessonData(
              counting.id,
              1,
              counting.title,
              counting.objective,
              counting.items,
            ),
          ),
        ),
        same(p),
      );
      for (final n in plovdivChapter.route) {
        expect(p.next.id, n.stop);
        expect(p.eligible(p.guardian), n.stop == marketId);
        p = p.complete(finishData(n.lesson));
      }
      expect(p.done.length, 11);
      expect(p.finished, true);
      for (final level in Region.values) {
        final view = p.go(level);
        final restored = MapProgress.restore(view.toJson());
        expect(restored.current.id, view.current.id);
        expect(restored.graph, plovdivAtlas);
        expect(restored.done, p.done);
      }
      final saved = p.toJson()..['selected'] = helloId;
      (saved['done'] as Map)[pricesId] = 9;
      final restored = MapProgress.restore(saved);
      expect(restored.current.id, pricesId);
      expect(restored.done, {...through(6).done, numbersId});
      expect(restored.enter(atlas).finished, true);
      expect(
        restored.status(plovdivAtlas.nodes['world.a2']!),
        Availability.planned,
      );
      expect(
        restored.status(plovdivAtlas.nodes['chapter.varna']!),
        Availability.planned,
      );
    },
  );

  test(
    '130 and 150 independently, 280 together, no farming and chapter-only reset',
    () async {
      final store = Memory(),
          p = Preferences(store)..progress = MapProgress.forGraph(plovdivAtlas);
      finish(p, hello);
      expect(p.progress.done, isEmpty);
      for (final l in plovdivChapter.pack.lessons) {
        finish(p, l);
      }
      expect(p.rewards.xp, 130);
      expect(p.rewards.achievements, isEmpty);
      expect(p.rewards.ownsGold, false);
      p.progress = p.progress.enter(atlas);
      for (final l in chapterLessons) {
        finish(p, l);
      }
      p.equip(Variant.sofiaGold);
      expect(p.rewards.xp, 280);
      p.attempt = Attempt(prices);
      p.beginAssessment();
      p.resetChapter();
      expect(p.attempt!.lesson, prices);
      expect(p.assessment, isNull);
      expect(p.progress.done.length, 5);
      expect(p.progress.count, 0);
      await p.saved;
      final restored = await Preferences.load(store);
      expect(restored.attempt!.lesson, prices);
      expect(restored.rewards.xp, 280);
      expect(restored.outfit.sash, Variant.sofiaGold);
      restored.progress = restored.progress.enter(plovdivAtlas);
      restored.resetChapter();
      expect(restored.attempt, isNull);
      for (final l in plovdivChapter.pack.lessons) {
        finish(restored, l);
      }
      finish(restored, marketWalk);
      expect(restored.rewards.xp, 280);
    },
  );

  test(
    'Merged LRN-002 save, inactive guided work, assessment, rewards and all 54 schedules survive',
    () async {
      final store = legacy();
      final before = jsonDecode(store.raw!) as Map;
      final p = await Preferences.load(store);
      expect(p.rewards.xp, 150);
      expect(p.attempt!.independent, false);
      expect(
        p.revision.plan().fresh.map((c) => c.id),
        plovdivEntries.map((e) => e.id),
      );
      p.update(
        () => p.progress = p.progress
            .enter(plovdivAtlas)
            .complete(finishData(counting)),
      );
      await p.saved;
      final copy = await Preferences.load(store);
      await copy.saved;
      expect(copy.rewards.xp, 170);
      expect(copy.latest!.responses, hasLength(10));
      expect(copy.assessment!.index, 1);
      expect(copy.attempt!.lesson, park);
      expect(copy.progress.count, 1);
      copy.resetChapter();
      await copy.saved;
      expect(copy.progress.done, through(6).done);
      final after = jsonDecode(store.raw!) as Map;
      for (final k in before.keys.where((k) => k != 'map' && k != 'rewards')) {
        expect(after[k], before[k], reason: k);
      }
      expect(copy.rewards.xp, 170);
    },
  );

  test('Mapped recognition obeys hint suppression and retry guards', () {
    final r = Revision();
    r.checkGuided(
      Attempt(counting)
        ..revealHint()
        ..edit(['seven']),
    );
    expect(r['plovdiv.seven'], isNull);
    final a = Attempt(prices)..edit(['weight']);
    r.checkGuided(a);
    final row = r['plovdiv.price']!;
    expect(row.stage, 0);
    a.retry();
    a.edit(['price']);
    r.checkGuided(a);
    expect(r['plovdiv.price'], same(row));
    r.checkGuided(Attempt(shopping)..edit(['apple']));
    expect(r['plovdiv.apple']!.stage, 1);
    r.checkGuided(Attempt(marketWalk)..edit(['eight']));
    expect(r.plan().early, hasLength(2));
  });

  testWidgets(
    'Cold resume across city maps, cancel and confirm replacement and return to Sofia result',
    (t) async {
      final store = legacy();
      var p = await Preferences.load(store);
      Future<void> press(String name) => tap(t, find.text(name).first);
      await showApp(t, p);
      await press('A1');
      await tap(t, pin('chapter.plovdiv'));
      await press('Explore Plovdiv');
      expect(p.progress.isPlovdiv, true);
      await press('Continue');
      await press('Cancel');
      expect(p.attempt!.lesson, park);
      await p.saved;
      await t.pumpWidget(const SizedBox());
      p = await Preferences.load(store);
      await t.pumpWidget(Zdrasti(preferences: p));
      await t.pumpAndSettle();
      expect(p.progress.graph, plovdivAtlas);
      await press('Resume saved lesson · Sofia');
      expect(p.progress.graph, atlas);
      expect(p.attempt!.input, ['right']);
      await t.pageBack();
      await t.pumpAndSettle();
      await press('A1');
      await tap(t, pin('chapter.plovdiv'));
      await press('Explore Plovdiv');
      await press('Start lesson');
      await press('Discard and start');
      expect(p.attempt!.lesson, counting);
      await t.pageBack();
      await t.pumpAndSettle();
      await press('A1');
      await tap(t, pin('chapter.sofia'));
      await press('Explore Sofia');
      await tap(t, pin(guardianId));
      await press('Resume independent practice');
      await press('Return to map');
      await press('Latest draft result');
      expect(p.latest!.responses, hasLength(10));
      await press('Return to map');
      expect(p.attempt!.lesson, counting);
    },
  );

  testWidgets(
    'All 21 guided questions offline, no assessment leak, no new badge or audio, reset',
    (t) async {
      final store = Memory();
      final p = Preferences(store)
        ..motion = Motion.on
        ..outfit = const Outfit().equip(Variant.winter);
      final source = FakeNetwork()..initial = LinkState.offline;
      await t.pumpWidget(Zdrasti(preferences: p, network: source));
      await t.pumpAndSettle();
      Future<void> press(String name) => tap(t, find.text(name).first);
      await press('Explore A1');
      await tap(t, pin('chapter.plovdiv'));
      await press('Explore Plovdiv');
      for (final (i, n) in plovdivChapter.route.indexed) {
        expect(p.progress.next.id, n.stop);
        await press(i == 0 ? 'Start lesson' : 'Continue');
        expect(p.attempt!.lesson, n.lesson);
        expect(art(t).cap, true);
        for (final (j, e) in n.lesson.items.indexed) {
          expect(find.text('Listen in Bulgarian'), findsNothing);
          if (e.kind == TaskKind.write) {
            await t.enterText(find.byType(TextField), e.answer.first);
            await t.pumpAndSettle();
          } else {
            for (final id in e.answer) {
              await tap(t, find.byKey(ValueKey(id)));
            }
          }
          await press('Check');
          expect(p.attempt!.correct, true);
          await press(j == n.lesson.items.length - 1 ? 'Recap' : 'Next');
        }
        expect(p.rewards.xp, i * 20);
        await press('Finish');
      }
      expect(p.rewards.xp, 130);
      expect(p.rewards.achievements, isEmpty);
      expect(find.text('Bravo! You finished Plovdiv.'), findsOneWidget);
      expect(find.text('Start optional check'), findsNothing);
      expect(p.revision.plan().early.length, 3);
      await source.send(t, false);
      await t.pumpAndSettle();
      await press('Replay challenge');
      expect(art(t).cap, false);
      expect(art(t).outfit.head, Variant.winter);
      await t.pageBack();
      await t.pumpAndSettle();
      await press('Reset map preview progress');
      expect(find.textContaining('Clear Plovdiv'), findsOneWidget);
      await press('Reset preview');
      await p.saved;
      final copy = await Preferences.load(store);
      expect(copy.progress.graph, plovdivAtlas);
      expect(copy.progress.done, isEmpty);
      expect(copy.rewards.xp, 130);
      expect(copy.attempt, isNull);
    },
  );

  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Plovdiv map and list at 200%, keyboard, Spanish controls and English instruction $width',
      (t) async {
        final p = Preferences(Memory())
          ..ui = 'es'
          ..mode = ThemeMode.dark
          ..winter = true
          ..motion = Motion.on
          ..progress = MapProgress.forGraph(plovdivAtlas);
        await showApp(
          t,
          p,
          size: Size(width, width == 320 ? 568 : 800),
          scale: 2,
        );
        final bounds = <Rect>[];
        for (final n in plovdivAtlas.route) {
          final rect = t.getRect(pin(n.id));
          expect(bounds.any(rect.overlaps), false);
          expect(rect.height, greaterThanOrEqualTo(48));
          bounds.add(rect);
        }
        await tap(t, find.text('Lista'));
        for (final n in plovdivAtlas.route) {
          expect(row(n.id), findsOneWidget);
        }
        await tap(t, row(marketId));
        expect(find.textContaining('cuatro lecciones'), findsOneWidget);
        await tap(t, row(numbersId));
        final start = find.text('Empezar lección');
        await t.ensureVisible(start);
        Focus.of(t.element(start)).requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(p.attempt!.lesson, counting);
        expect(find.textContaining('Market stall numbers'), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }
}
