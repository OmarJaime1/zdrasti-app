import 'chapter_support.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'lesson_steps.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/kuker_art.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'shell_test.dart' show Memory;

Finder pin(String id) => find.byKey(ValueKey('map-$id'));
Finder row(String id) => find.byKey(ValueKey('list-$id'));
Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> showApp(
  WidgetTester t,
  Preferences p, {
  Size size = const Size(1280, 800),
  double scale = 1,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(Zdrasti(preferences: p));
  await t.pumpAndSettle();
}

void main() {
  test(
    'Graph rejects duplicate IDs, invalid positions, broken references and cycles',
    () {
      Stop stop(String id, {String? dep, double x = .2}) => Stop(
        id,
        Region.chapter,
        StopKind.lesson,
        CopyKey.tram,
        Offset(x, .3),
        content: helloContent,
        requires: dep == null ? [] : [dep],
      );
      expect(atlas.inRegion(Region.country), hasLength(6));
      for (final nodes in [
        [stop('a'), stop('a')],
        [stop('a', x: -.1)],
        [stop('a', x: double.nan)],
        [stop('a', dep: 'b')],
        [stop('a', dep: 'b'), stop('b', dep: 'a')],
        [stop('a', dep: 'sofia.dog'), atlas.nodes['sofia.dog']!],
        [
          const Stop(
            'a',
            Region.chapter,
            StopKind.lesson,
            CopyKey.metro,
            Offset.zero,
            content: 'missing',
          ),
        ],
      ]) {
        expect(() => MapGraph(nodes), throwsArgumentError);
      }
    },
  );
  test(
    'Typed outcomes only advance eligible stops and guardian needs all five',
    () {
      const start = MapProgress();
      for (final l in chapterLessons.skip(1)) {
        expect(start.complete(finishData(l)), same(start));
      }
      final one = through(1);
      expect(one.complete(finishData(hello)), same(one));
      for (int i = 0; i < 5; i++) {
        expect(
          through(i).status(atlas.nodes[guardianId]!),
          Availability.locked,
        );
      }
      expect(through(5).next.id, guardianId);
      expect(through(6).finished, isTrue);
      expect(through(6).done, hasLength(6));
    },
  );
  test(
    'Restore validates version, revisions, selected ID and prerequisites',
    () {
      for (final raw in [
        null,
        {},
        {
          'version': 1,
          'done': [metroId, tramId],
        },
        {
          'version': 2,
          'done': {helloId: 0, metroId: 1, guardianId: 1},
          'region': 'bad',
          'selected': metroId,
        },
      ]) {
        final p = MapProgress.restore(raw);
        expect(p.done, isEmpty);
        expect(p.selected, 'world.a1');
        expect(p.region, Region.country);
      }
      final p = MapProgress.restore({
        'version': 2,
        'done': {metroId: 1, helloId: 1, tramId: 1, '?': 1},
        'region': Region.chapter.id,
        'selected': 'bad',
      });
      expect(p.done, {helloId, metroId});
      expect(p.selected, parkId);
    },
  );
  testWidgets(
    'List parity, planned and locked details, optional dog, breadcrumbs',
    (t) async {
      final p = Preferences(Memory());
      await showApp(t, p);
      await tap(t, find.text('List'));
      for (final n in atlas.inRegion(Region.country)) {
        expect(row(n.id), findsOneWidget);
      }
      await tap(t, row('world.c2'));
      expect(find.text('Explore A1'), findsNothing);
      await tap(t, row('world.a1'));
      await tap(t, find.text('Explore A1'));
      await tap(t, row('chapter.varna'));
      expect(find.text('Explore Sofia'), findsNothing);
      await tap(t, row('chapter.sofia'));
      await tap(t, find.text('Explore Sofia'));
      await tap(t, row(tramId));
      expect(find.text('Complete test checkpoint'), findsNothing);
      await tap(t, row(guardianId));
      expect(
        find.textContaining('Finish all five Sofia lessons'),
        findsOneWidget,
      );
      await tap(t, row('sofia.dog'));
      expect(find.textContaining('sunniest bench'), findsOneWidget);
      expect(p.progress.done, isEmpty);
      await tap(t, find.text('Map'));
      expect(find.textContaining('sunniest bench'), findsOneWidget);
      await tap(t, find.text('Bulgaria'));
      expect(p.progress.region, Region.country);
    },
  );

  testWidgets(
    'Only correct Finish advances, replay is safe, reset preserves settings',
    (t) async {
      final store = Memory();
      final p = Preferences(store)
        ..progress = through(1)
        ..winter = true
        ..outfit = const Outfit().equip(Variant.hat);
      await showApp(t, p);
      Future<void> press(String text) => tap(t, find.text(text));
      await press('Continue');
      await press('A bakery');
      await press('Check');
      expect(p.progress.done, {helloId});
      await press('Try again');
      await press('The metro');
      await press('Check');
      expect(p.progress.done, {helloId});
      await t.pageBack();
      await t.pumpAndSettle();
      expect(p.progress.done, {helloId});
      await press('Continue');
      await completeRemaining(t);
      await press('Finish');
      expect(p.progress.done, {helloId, metroId});
      expect(p.rewards.xp, 40);
      expect(find.textContaining('+20 XP'), findsOneWidget);
      await press('Replay lesson');
      await press('The metro');
      await press('Check');
      await completeRemaining(t);
      await press('Finish');
      expect(p.progress.done, {helloId, metroId});
      expect(p.rewards.xp, 40);
      expect(find.textContaining('+20 XP'), findsNothing);
      await press('Bulgaria');
      await press('Continue');
      expect(p.attempt!.lesson, park);
      await t.pageBack();
      await t.pumpAndSettle();
      await p.saved;
      final copy = await Preferences.load(store);
      expect(copy.attempt!.lesson, park);
      expect(copy.progress.done, {helloId, metroId});
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(Zdrasti(preferences: copy));
      await t.pumpAndSettle();
      await press('Reset map preview progress');
      await press('Cancel');
      expect(copy.progress.done, hasLength(2));
      await press('Reset map preview progress');
      await press('Reset preview');
      await copy.saved;
      final fresh = await Preferences.load(store);
      expect(fresh.progress.done, isEmpty);
      expect(fresh.rewards.xp, 40);
      expect(fresh.attempt, isNull);
      expect(fresh.progress.region, Region.country);
      expect(fresh.outfit.head, Variant.hat);
      expect(fresh.winter, isTrue);
    },
  );

  testWidgets(
    'Zoom, touch pan, mouse, pinch and transformed selection survive resize',
    (t) async {
      final p = Preferences(Memory());
      await showApp(t, p);
      final view = find.byType(InteractiveViewer);
      Matrix4 matrix() =>
          t.widget<InteractiveViewer>(view).transformationController!.value;
      await tap(t, find.byTooltip('Zoom in'));
      expect(matrix().getMaxScaleOnAxis(), greaterThan(1));
      final center = t.getCenter(view);
      final before = matrix().clone();
      await t.dragFrom(center, const Offset(-55, -35));
      await t.pumpAndSettle();
      expect(matrix(), isNot(before));
      final moved = matrix().clone();
      await t.dragFrom(
        center,
        const Offset(60, 40),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(matrix(), isNot(moved));
      final a = await t.startGesture(center - const Offset(50, 0), pointer: 5);
      final b = await t.startGesture(center + const Offset(50, 0), pointer: 6);
      await t.pump();
      for (int i = 0; i < 5; i++) {
        await a.moveBy(const Offset(-8, 0));
        await b.moveBy(const Offset(8, 0));
        await t.pump();
      }
      await a.up();
      await b.up();
      await t.pumpAndSettle();
      expect(matrix().getMaxScaleOnAxis(), greaterThan(1.25));
      await tap(t, find.byTooltip('Recenter and reset zoom'));
      expect(matrix(), Matrix4.identity());
      await tap(t, find.byTooltip('Zoom in'));
      await t.tap(pin('world.b2'));
      await t.pumpAndSettle();
      expect(p.progress.selected, 'world.b2');
      t.view.physicalSize = const Size(320, 568);
      await t.pumpAndSettle();
      expect(matrix(), Matrix4.identity());
      expect(p.progress.selected, 'world.b2');
    },
  );

  testWidgets('Keyboard selection and semantic state', (t) async {
    await showApp(t, Preferences(Memory()));
    expect(find.bySemanticsLabel('A2 · Planned'), findsOneWidget);
    Focus.of(t.element(find.text('A2'))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.textContaining('future map'), findsOneWidget);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets(
    'Kuker ignores locks, follows the route, cancels and respects reduced motion',
    (t) async {
      final p = Preferences(Memory())
        ..progress = const MapProgress().go(Region.chapter)
        ..outfit = const Outfit().equip(Variant.cocoa);
      await showApp(t, p);
      final marker = find.byType(KukerArt);
      expect(t.widget<KukerArt>(marker).outfit.fur, Variant.cocoa);
      double x() => t.getCenter(marker).dx;
      final initial = x();
      await t.tap(pin(metroId));
      await t.pumpAndSettle();
      expect(x(), initial);
      await t.tap(pin(helloId));
      await t.pumpAndSettle();
      p.update(() => p.progress = p.progress.complete(finishData(hello)));
      await t.pumpAndSettle();
      await t.tap(pin(metroId));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(x(), greaterThan(initial));
      expect(x(), lessThan(t.getCenter(pin(metroId)).dx));
      await t.tap(pin(helloId));
      await t.pumpAndSettle();
      expect(x(), initial);
      p.update(() => p.motion = Motion.on);
      await t.pumpAndSettle();
      await t.tap(pin(metroId));
      await t.pump();
      expect(x(), t.getCenter(pin(metroId)).dx);
      await t.pumpWidget(const SizedBox());
    },
  );

  for (final size in [const Size(320, 568), const Size(1280, 800)]) {
    testWidgets('Spanish map and list at 200% on $size', (t) async {
      final p = Preferences(Memory())
        ..ui = 'es'
        ..mode = ThemeMode.dark;
      await showApp(t, p, size: size, scale: 2);
      await tap(t, find.text('Explorar A1'));
      await tap(t, find.text('Explorar Sofía'));
      await tap(t, find.text('Lista'));
      await tap(t, row(guardianId));
      expect(p.progress.selected, guardianId);
      await tap(t, find.text('Mapa'));
      expect(pin(guardianId), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
