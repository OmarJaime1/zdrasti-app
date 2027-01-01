import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/demo_pack.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/network.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'chapter_support.dart';
import 'package:zdrasti_preview/reward_widgets.dart';
import 'kuker_test.dart' show FakeNetwork, art;
import 'map_test.dart' show tap, showApp, pin;
import 'shell_test.dart' show Memory;

void main() {
  test(
    'All 25 tasks resolve in both languages and the pack matches the route',
    () {
      for (final lang in ['en', 'es']) {
        final pack = DemoPack.read(DemoPack.manifest, lang);
        expect(pack.publishable, isFalse);
        expect(pack.lessons.map((l) => l.id), sequence);
        expect(pack.lessons.map((l) => l.objective.id).toSet().length, 6);
        expect(pack.lessons.expand((l) => l.items), hasLength(25));
        for (final l in pack.lessons) {
          expect(finishData(l).revision, 1);
          for (final e in l.items) {
            expect(e.model(lang), isNotEmpty);
            expect(e.prompt.inLanguage(lang), isNotEmpty);
          }
        }
      }
      expect(
        () => DemoPack.validate(DraftPack([hello]), atlas),
        throwsFormatException,
      );
      final fake = LessonData(hello.id, 1, hello.title, hello.objective, [
        hello.items.first,
      ]);
      expect(const MapProgress().complete(finishData(fake)).done, isEmpty);
      expect(
        DemoPack.supports({
          ...DemoPack.manifest,
          'content': sequence.reversed.toList(),
        }, 'en'),
        isFalse,
      );
    },
  );
  test(
    'Archive legacy attempts and stops independently of current preferences',
    () async {
      final legacy = {
        'map': {
          'version': 1,
          'done': [metroId, tramId],
        },
        'attempt': {'lesson': 'a1.sofia.directions.metro.v1', 'revision': 2},
      };
      final store = Memory()
        ..raw = jsonEncode({
          ...legacy,
          'instruction': 'es',
          'motion': 'on',
          'music': .3,
          'outfit': {'head': 'head.hat'},
        });
      final p = await Preferences.load(store);
      expect(p.progress.done, isEmpty);
      expect(p.attempt, isNull);
      p.update(() => p.progress = through(1));
      p.update(() => p.progress = const MapProgress());
      await p.saved;
      final fresh = await Preferences.load(store);
      expect(fresh.legacyDemo, legacy);
      expect(fresh.music, .3);
      expect(fresh.instruction, 'es');
      expect(fresh.motion, Motion.on);
      expect(fresh.outfit.head, Variant.hat);
      store.raw = jsonEncode({
        'map': through(4).toJson(),
        'attempt': Attempt(guardian).toJson(),
      });
      expect((await Preferences.load(store)).attempt, isNull);
    },
  );
  testWidgets('Sofia pins do not overlap at 320 pixels', (t) async {
    final p = Preferences(Memory())
      ..progress = const MapProgress().go(Region.chapter);
    await showApp(t, p, size: const Size(320, 568));
    final bounds = <Rect>[];
    for (final n in atlas.inRegion(Region.chapter)) {
      final r = t.getRect(pin(n.id));
      expect(bounds.any(r.overlaps), isFalse, reason: n.id);
      expect(r.width, greaterThanOrEqualTo(48));
      expect(r.height, greaterThanOrEqualTo(48));
      bounds.add(r);
    }
  });
  testWidgets(
    'Switching practice requires confirmation and leaves completions intact',
    (t) async {
      final p = Preferences(Memory())
        ..progress = through(1).select(atlas.nodes[helloId]!)
        ..attempt = (Attempt(metro)..edit(['metro']));
      await showApp(t, p);
      Future<void> press(String text) => tap(t, find.text(text));
      await press('Replay lesson');
      await press('Cancel');
      expect(p.attempt!.input, ['metro']);
      await press('Replay lesson');
      await press('Discard and start');
      expect(p.attempt!.lesson, hello);
      expect(p.progress.done, {helloId});
    },
  );
  testWidgets(
    'Complete all five and guardian offline with two cold resumes and replay',
    (t) async {
      final store = Memory();
      var p = Preferences(store)
        ..motion = Motion.on
        ..outfit = const Outfit().equip(Variant.hat);
      final source = FakeNetwork()..initial = LinkState.offline;
      Future<void> boot() async {
        await t.pumpWidget(Zdrasti(preferences: p, network: source));
        await t.pumpAndSettle();
      }

      Future<void> press(String text) => tap(t, find.text(text));
      await boot();
      await press('Explore A1');
      await press('Explore Sofia');
      for (final (i, l) in chapterLessons.indexed) {
        expect(p.progress.next.content, l.id);
        expect(
          p.progress.status(atlas.nodes[guardianId]!),
          i < 5 ? Availability.locked : Availability.available,
        );
        await press(i == 0 ? 'Start lesson' : 'Continue');
        expect(p.attempt!.lesson, l);
        for (final (j, e) in l.items.indexed) {
          if (i == 0 && j == 0) {
            await press('Show hint');
            await press('Ана');
            await press('Check');
            expect(p.rewards.xp, 0);
            await press('Try again');
          }
          if (e.kind == TaskKind.write) {
            await t.enterText(find.byType(TextField), e.answer.first);
            await t.pumpAndSettle();
          } else {
            for (final key in e.answer) {
              await tap(t, find.byKey(ValueKey(key)));
            }
          }
          await press('Check');
          expect(p.attempt!.correct, isTrue);
          if ((l == park || l == guardian) && j == 1) {
            await t.pumpWidget(const SizedBox());
            await p.saved;
            p = await Preferences.load(store);
            await boot();
            await press('Continue');
            expect(p.attempt!.item.id, e.id);
            expect(p.attempt!.correct, isTrue);
            expect(art(t).cap, isTrue);
            if (l == guardian) {
              await source.send(t, false);
              expect(art(t).cap, isFalse);
              expect(art(t).outfit.head, Variant.hat);
              await source.send(t, true);
              expect(art(t).cap, isTrue);
            }
          }
          await press(j == l.items.length - 1 ? 'Recap' : 'Next');
        }
        expect(p.rewards.xp, i * 20);
        expect(find.byType(RewardNotice), findsNothing);
        expect(p.progress.done.length, i);
        await press('Finish');
        expect(p.progress.done.length, i + 1);
        expect(p.rewards.xp, i == 5 ? 150 : (i + 1) * 20);
        expect(find.byType(RewardNotice), findsOneWidget);
        expect(
          find.textContaining(i == 5 ? '+50 XP' : '+20 XP'),
          findsOneWidget,
        );
      }
      expect(p.revision.plan().early.map((c) => c.id).toSet(), {
        'sofia.right',
        'sofia.stop',
        'sofia.water',
      });
      expect(p.rewards.achievements, hasLength(3));
      expect(p.outfit.sash, Variant.red);
      expect(find.textContaining('Sofia Explorer'), findsOneWidget);
      expect(find.textContaining('Bravo!'), findsOneWidget);
      expect(p.progress.status(atlas.nodes['world.a2']!), Availability.planned);
      await p.saved;
      expect((await Preferences.load(store)).progress.finished, isTrue);
      await press('Replay challenge');
      expect(find.byType(RewardNotice), findsNothing);
      expect(p.attempt!.lesson, guardian);
      expect(p.progress.finished, isTrue);
    },
  );
}
