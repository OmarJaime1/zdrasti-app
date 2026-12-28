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
        StopKind.checkpoint,
        CopyKey.tram,
        Offset(x, .3),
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
    'Only eligible demo stops count, without duplicates or discovery gates',
    () {
      const start = MapProgress();
      for (final n in stops.where((n) => n.id != metroId)) {
        expect(start.complete(n.id), same(start));
      }
      final one = start.complete(metroId);
      expect(one.complete(metroId), same(one));
      expect(one.status(atlas.nodes[guardianId]!), Availability.locked);
      final both = one.complete(tramId);
      expect(both.status(atlas.nodes[guardianId]!), Availability.available);
      expect(both.complete(guardianId), same(both));
      expect(both.done, hasLength(2));
    },
  );
  test(
    'Restore checks version, region, selected ID and prerequisite closure',
    () {
      for (final raw in [
        null,
        {},
        {
          'version': 2,
          'done': [metroId],
        },
        {'version': 1, 'done': 'metro'},
        {
          'version': 1,
          'region': 'bad',
          'selected': tramId,
          'done': [tramId, guardianId, '?', null, 1],
        },
      ]) {
        final p = MapProgress.restore(raw);
        expect(p.done, isEmpty);
        expect(p.region, Region.country);
        expect(p.selected, 'world.a1');
      }
      final p = MapProgress.restore({
        'version': 1,
        'region': Region.chapter.id,
        'selected': 'bad',
        'done': [tramId, metroId, metroId, '?'],
      });
      expect(p.done, {metroId, tramId});
      expect(p.selected, guardianId);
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
        find.textContaining('Finish the directions sample and'),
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
        ..winter = true
        ..outfit = const Outfit().equip(Variant.hat);
      await showApp(t, p);
      Future<void> press(String text) => tap(t, find.text(text));
      await press('Continue');
      await press('A bakery');
      await press('Check');
      expect(p.progress.done, isEmpty);
      await press('Try again');
      await press('The metro');
      await press('Check');
      expect(p.progress.done, isEmpty);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(p.progress.done, isEmpty);
      await press('Continue');
      await completeRemaining(t);
      await press('Finish');
      expect(p.progress.done, {metroId});
      await press('Replay sample');
      await press('The metro');
      await press('Check');
      await completeRemaining(t);
      await press('Finish');
      expect(p.progress.done, {metroId});
      await press('Bulgaria');
      await press('Continue');
      expect(p.progress.selected, tramId);
      await press('Complete test checkpoint');
      await press('Preview guardian');
      expect(find.textContaining('No assessment'), findsOneWidget);
      await p.saved;
      final copy = await Preferences.load(store);
      expect(copy.progress.selected, guardianId);
      expect(copy.progress.done, {metroId, tramId});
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
      await t.tap(pin(tramId));
      await t.pumpAndSettle();
      expect(x(), initial);
      await t.tap(pin(metroId));
      await t.pumpAndSettle();
      p.update(() => p.progress = p.progress.complete(metroId));
      await t.pumpAndSettle();
      await t.tap(pin(tramId));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(x(), greaterThan(initial));
      expect(x(), lessThan(t.getCenter(pin(tramId)).dx));
      await t.tap(pin(metroId));
      await t.pumpAndSettle();
      expect(x(), initial);
      p.update(() => p.motion = Motion.on);
      await t.pumpAndSettle();
      await t.tap(pin(tramId));
      await t.pump();
      expect(x(), t.getCenter(pin(tramId)).dx);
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
