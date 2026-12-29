import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/network.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/rewards.dart';
import 'package:zdrasti_preview/reward_widgets.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'chapter_support.dart';
import 'kuker_test.dart' show FakeNetwork, art, hit;
import 'offline_test.dart' show Blocked;
import 'shell_test.dart' show Memory;

Attempt recap(LessonData l) {
  final a = Attempt(l);
  for (final e in l.items) {
    a.edit(e.kind == TaskKind.write ? [e.answer.first] : e.answer);
    a.check();
    a.advance();
  }
  return a;
}

void main() {
  testWidgets(
    'Spanish feedback only on first Finish, no duplicate on rebuild or reload',
    (t) async {
      final store = Memory();
      final p = Preferences(store)
        ..ui = 'es'
        ..attempt = recap(hello)
        ..motion = Motion.on;
      await t.pumpWidget(Zdrasti(preferences: p));
      await t.pumpAndSettle();
      await hit(t, find.text('Continuar'));
      expect(p.rewards.xp, 0);
      await hit(t, find.text('Finalizar'));
      expect(find.text('+20 XP · Primeros pasos'), findsOneWidget);
      p.update(() => p.winter = true);
      await t.pumpAndSettle();
      expect(find.byType(RewardNotice), findsOneWidget);
      await hit(t, find.byTooltip('Cerrar resumen de recompensas'));
      expect(find.byType(RewardNotice), findsNothing);
      await p.saved;
      await t.pumpWidget(const SizedBox());
      final copy = await Preferences.load(store);
      await t.pumpWidget(Zdrasti(preferences: copy));
      await t.pumpAndSettle();
      expect(find.text('20 XP'), findsOneWidget);
      expect(find.byType(RewardNotice), findsNothing);
    },
  );
  test('Reset and re-finish all six stops without farming', () async {
    final store = Memory()..raw = jsonEncode({'map': through(6).toJson()});
    final p = await Preferences.load(store);
    p.equip(Variant.sofiaGold);
    p.update(() => p.progress = const MapProgress());
    for (final lesson in chapterLessons) {
      final a = recap(lesson);
      p.attempt = a;
      expect(p.finish(a, a.finish()!), isNull);
      expect(p.rewards.xp, 150);
    }
    await p.saved;
    final copy = await Preferences.load(store);
    expect(copy.progress.finished, isTrue);
    expect(copy.rewards.xp, 150);
    expect(copy.outfit.sash, Variant.sofiaGold);
  });
  test('Only distinct new eligible stops earn practice rewards', () {
    var ledger = const RewardLedger();
    expect(
      ledger.recordFinish(guardianId, before: {}, after: {guardianId}),
      same(ledger),
    );
    expect(
      ledger.recordFinish('other', before: {}, after: {'other'}),
      same(ledger),
    );
    expect(
      ledger.recordFinish(helloId, before: {}, after: {helloId, metroId}),
      same(ledger),
    );
    expect(Achievement.values.map((e) => e.id).toSet().length, 3);
    for (final (i, n) in route.indexed) {
      final before = through(i).done, after = through(i + 1).done;
      final next = ledger.recordFinish(n.id, before: before, after: after);
      expect(next.xp, [20, 40, 60, 80, 100, 150][i]);
      expect(next.achievements, hasLength([1, 1, 2, 2, 2, 3][i]));
      expect(next.ownsGold, i == 5);
      expect(next.recordFinish(n.id, before: before, after: after), same(next));
      expect(next.recordFinish(n.id, before: after, after: after), same(next));
      ledger = next;
    }
    expect(
      ledger.recordFinish(helloId, before: {}, after: {helloId}),
      same(ledger),
    );
    expect(RewardLedger.restore(ledger.toJson()).xp, 150);
  });
  test(
    'Bounded restore ignores totals, malformed entries and broken dependencies',
    () {
      for (final raw in [
        null,
        {
          'version': 2,
          'milestones': [helloId],
        },
        {'version': 1, 'milestones': helloId},
        {
          'version': 1,
          'milestones': [metroId, guardianId, null, '?'],
          'xp': 500,
          'gold': true,
        },
        {
          'version': 1,
          'milestones': [...List.filled(64, null), helloId],
        },
      ]) {
        expect(RewardLedger.restore(raw).xp, 0);
      }
      final ledger = RewardLedger.restore({
        'version': 1,
        'milestones': [helloId, null, helloId, 'bad', parkId],
      });
      expect(ledger.xp, 20);
      expect(ledger.ownsGold, isFalse);
    },
  );
  test(
    'Version two migrates quietly with the attempt, starter outfit and settings intact',
    () async {
      final a = Attempt(ticket)..edit(['stop']);
      final store = Memory()
        ..raw = jsonEncode({
          'map': through(3).toJson(),
          'attempt': a.toJson(),
          'outfit': {'head': 'head.hat', 'sash': 'sash.teal'},
          'ui': 'es',
          'music': .3,
        });
      final p = await Preferences.load(store);
      await p.saved;
      expect(p.rewards.xp, 60);
      expect(p.attempt!.input, ['stop']);
      expect(p.outfit.sash, Variant.teal);
      expect(jsonDecode(store.raw!)['rewards']['milestones'], hasLength(3));
      final next = await Preferences.load(store);
      expect(next.rewards.xp, 60);
      expect(next.ui, 'es');
      expect(next.music, .3);
      expect(next.attempt!.lesson, ticket);
    },
  );
  test(
    'Old demos, stale map revisions and forged gold cannot grant rewards',
    () async {
      for (final map in [
        {
          'version': 1,
          'done': [helloId, metroId, tramId],
        },
        {
          'version': 2,
          'done': {helloId: 99, metroId: 1, guardianId: 1},
        },
      ]) {
        final p = await Preferences.load(
          Memory()
            ..raw = jsonEncode({
              'map': map,
              'legacyDemo': {'map': through(6).toJson()},
              'outfit': {
                'sash': goldSashId,
                'head': 'head.hat',
                'fur': 'fur.cocoa',
              },
            }),
        );
        expect(p.rewards.xp, 0);
        expect(p.outfit.head, Variant.hat);
        expect(p.outfit.fur, Variant.cocoa);
        p.equip(Variant.sofiaGold);
        expect(p.outfit.sash, Variant.red);
      }
    },
  );
  test(
    'Historical ownership survives stale content without reopening the guardian',
    () async {
      final store = Memory()
        ..raw = jsonEncode({
          'map': {
            'version': 2,
            'done': {helloId: 2, guardianId: 1},
          },
          'rewards': const RewardLedger().reconcile(through(6).done).toJson(),
          'outfit': {'sash': goldSashId},
        });
      final p = await Preferences.load(store);
      expect(p.rewards.xp, 150);
      expect(p.outfit.sash, Variant.sofiaGold);
      expect(p.progress.next.id, helloId);
      expect(p.progress.eligible(atlas.nodes[guardianId]!), isFalse);
      final a = recap(hello);
      p.attempt = a;
      expect(p.finish(a, a.finish()!), isNull);
      expect(p.rewards.xp, 150);
    },
  );
  test(
    'Only current validated Finish counts once even on failed writes',
    () async {
      final p = Preferences(Blocked());
      final a = recap(hello);
      final result = a.finish()!;
      expect(p.finish(a, result), isNull);
      p.attempt = a;
      expect(p.finish(a, finishData(metro)), isNull);
      expect(p.finish(a, result)!.xp, 20);
      expect(p.finish(a, result), isNull);
      await p.saved;
      expect(p.rewards.xp, 20);
      expect(p.storageError, isTrue);
    },
  );
  testWidgets('Locked sash is disabled and the Profile shows criteria', (
    t,
  ) async {
    final p = Preferences(Memory());
    await t.pumpWidget(Zdrasti(preferences: p));
    await t.pumpAndSettle();
    await hit(t, find.text('Kuker'));
    await hit(t, find.byKey(const ValueKey(goldSashId)));
    expect(
      t
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Apply'))
          .onPressed,
      isNull,
    );
    expect(art(t).outfit.sash, Variant.sofiaGold);
    expect(p.outfit.sash, Variant.red);
    expect(find.textContaining('Sofia golden sash · Locked'), findsOneWidget);
    await hit(t, find.text('Profile'));
    expect(find.text('0 XP'), findsOneWidget);
    expect(find.text('First Steps · Locked'), findsOneWidget);
    expect(find.text('Finish three different Sofia lessons.'), findsOneWidget);
  });
  for (final size in [const Size(320, 568), const Size(1280, 800)]) {
    testWidgets(
      'Spanish keyboard equip, sleeping cap, reset and reload at 200% $size',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final store = Memory()
          ..raw = jsonEncode({
            'map': through(6).toJson(),
            'ui': 'es',
            'mode': 'dark',
            'winter': true,
            'motion': 'on',
            'outfit': {'head': 'head.hat'},
          });
        final p = await Preferences.load(store);
        final source = FakeNetwork()..initial = LinkState.offline;
        await t.pumpWidget(Zdrasti(preferences: p, network: source));
        await t.pumpAndSettle();
        expect(find.byType(RewardNotice), findsNothing);
        expect(find.text('150 XP'), findsOneWidget);
        Future<void> page(String label) => hit(
          t,
          size.width < 800 ? find.byTooltip(label) : find.text(label).first,
        );
        await page('Kuker');
        await hit(t, find.byKey(const ValueKey(goldSashId)));
        final control = find.text('Aplicar');
        await t.ensureVisible(control);
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel(RegExp('Aplicar')), findsWidgets);
        Focus.of(t.element(control)).requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(art(t).cap, isTrue);
        expect(art(t).outfit.sash, Variant.sofiaGold);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey(goldSashId)),
            matching: find.text('Equipada'),
          ),
          findsOneWidget,
        );
        await source.send(t, false);
        expect(art(t).cap, isFalse);
        expect(art(t).outfit.head, Variant.hat);
        await page('Perfil');
        expect(find.text('Logros · 3/3'), findsOneWidget);
        await page('Aventura');
        await hit(t, find.text('Reiniciar avance del mapa de prueba'));
        await hit(t, find.text('Reiniciar prueba'));
        await p.saved;
        final fresh = await Preferences.load(store);
        expect(fresh.progress.done, isEmpty);
        expect(fresh.rewards.xp, 150);
        expect(fresh.outfit.sash, Variant.sofiaGold);
        expect(fresh.winter, isTrue);
        expect(t.takeException(), isNull);
      },
    );
  }
}
