import 'chapter_support.dart';
import 'dart:convert';
import 'dart:async';
import 'package:zdrasti_preview/network.dart';
import 'package:flutter/material.dart';
import 'lesson_steps.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/kuker_art.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'shell_test.dart' show Memory, SlowStore;

Future<void> hit(WidgetTester t, Finder target) async {
  await t.ensureVisible(target);
  await t.pump();
  await t.tap(target);
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

KukerArt art(WidgetTester t) => t.widget<KukerArt>(find.byType(KukerArt));

class FakeNetwork implements NetworkSource {
  final events = StreamController<LinkState>.broadcast(sync: true);
  LinkState initial = LinkState.available;
  @override
  Stream<LinkState> get changes => events.stream;
  @override
  Future<LinkState> check() async => initial;
  Future<void> send(WidgetTester t, bool offline) async {
    events.add(offline ? LinkState.offline : LinkState.available);
    await t.pump();
  }
}

void main() {
  testWidgets('Static poses schedule no animation frames', (t) async {
    for (final pose in Pose.values) {
      await t.pumpWidget(
        KukerArt(
          pose: pose,
          outfit: const Outfit(),
          cap: true,
          reduced: true,
          sequence: pose.index,
        ),
      );
      expect(t.binding.transientCallbackCount, 0);
      expect(t.binding.hasScheduledFrame, isFalse);
    }
  });
  testWidgets(
    'Small Spanish wardrobe and controls remain usable at double scale',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final p = Preferences(Memory())..ui = 'es';
      final network = FakeNetwork();
      await t.pumpWidget(Zdrasti(preferences: p, network: network));
      await t.pumpAndSettle();
      await hit(t, find.byTooltip('Kuker'));
      await hit(t, find.text('Sombrero verde'));
      await hit(t, find.text('Aplicar'));
      expect(art(t).outfit.head, Variant.hat);
      await network.send(t, true);
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(art(t).cap, isTrue);
      await hit(t, find.text('Prueba una reacción'));
      await t.pumpAndSettle();
      await hit(t, find.text('Animar'));
      expect(art(t).pose, Pose.encourage);
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('Replacement, priority, expiry, wake and disposal', (t) async {
    final c = KukerController();
    expect(c.pose, Pose.idle);
    c.setOffline(true);
    expect(c.pose, Pose.sleepy);
    c.react(Pose.wave);
    await t.pump(const Duration(seconds: 1));
    c.react(Pose.wave);
    await t.pump(const Duration(milliseconds: 1100));
    expect(c.pose, Pose.wave);
    c.react(Pose.encourage);
    c.react(Pose.happy);
    c.setOffline(false);
    expect(c.pose, Pose.happy);
    c.setOffline(true);
    await t.pump(KukerController.duration);
    expect(c.pose, Pose.sleepy);
    c.setOffline(false);
    expect(c.pose, Pose.wake);
    await t.pump(KukerController.duration);
    expect(c.pose, Pose.idle);
    c.react(Pose.thinking);
    c.dispose();
    await t.pump(KukerController.duration);
    expect(t.takeException(), isNull);
  });

  test('Old snapshots and incompatible slots retain valid values', () async {
    final store = Memory()..raw = '{"ui":"es","winter":true}';
    final old = await Preferences.load(store);
    expect(old.outfit.fur, Variant.cream);
    expect(old.ui, 'es');
    store.raw =
        '{"music":0.2,"outfit":{"head":"cap","fur":"head.hat","sash":"sash.teal"}}';
    final p = await Preferences.load(store);
    expect(p.music, .2);
    expect(p.outfit.head, Variant.none);
    expect(p.outfit.fur, Variant.cream);
    expect(p.outfit.sash, Variant.teal);
  });

  test(
    'Ordered preference writes preserve the last outfit and other settings',
    () async {
      final store = SlowStore();
      final p = Preferences(store);
      for (final v in Catalog.browse(collection: Collection.starter)) {
        p.update(() => p.outfit = p.outfit.equip(v));
      }
      p.update(() => p.instruction = 'es');
      await p.saved;
      final copy = await Preferences.load(store);
      expect(copy.instruction, 'es');
      expect(copy.outfit.toJson(), {
        'fur': 'fur.cocoa',
        'sash': 'sash.teal',
        'head': 'head.hat',
      });
    },
  );

  testWidgets('Wardrobe, offline study and restart with the saved hat', (
    t,
  ) async {
    final store = Memory();
    final p = Preferences(store)
      ..progress = through(1)
      ..motion = Motion.on;
    final network = FakeNetwork();
    await t.pumpWidget(Zdrasti(preferences: p, network: network));
    await t.pumpAndSettle();
    await hit(t, find.text('Kuker'));
    for (final v in [
      Variant.cocoa,
      Variant.cream,
      Variant.cocoa,
      Variant.teal,
      Variant.red,
      Variant.teal,
      Variant.hat,
      Variant.none,
      Variant.hat,
    ]) {
      await hit(t, find.byKey(ValueKey(v.id)));
      await hit(t, find.text('Apply'));
      expect(art(t).outfit.at(v.slot), v);
    }
    await network.send(t, true);
    expect(art(t).cap, isTrue);
    expect(art(t).pose, Pose.sleepy);
    await p.saved;
    final raw = store.raw;
    expect(jsonDecode(raw!)['outfit']['head'], 'head.hat');
    await hit(t, find.text('Try a reaction'));
    await t.pumpAndSettle();
    await hit(t, find.text('Wave'));
    expect(art(t).pose, Pose.wave);
    expect(art(t).cap, isTrue);
    await hit(t, find.text('Adventure').first);
    expect(art(t).pose, Pose.sleepy);
    await network.send(t, false);
    expect(art(t).cap, isFalse);
    await network.send(t, true);
    expect(art(t).cap, isTrue);
    await hit(t, find.text('Continue'));
    await network.send(t, false);
    expect(art(t).outfit.head, Variant.hat);
    expect(art(t).cap, isFalse);
    await network.send(t, true);
    expect(art(t).pose, Pose.sleepy);
    expect(find.text('Offline'), findsOneWidget);
    expect(art(t).outfit.head, Variant.hat);
    await hit(t, find.text('A bakery'));
    await hit(t, find.text('Check'));
    expect(art(t).pose, Pose.encourage);
    expect(art(t).cap, isTrue);
    await hit(t, find.text('Try again'));
    expect(art(t).pose, Pose.thinking);
    await hit(t, find.text('The metro'));
    await hit(t, find.text('Check'));
    expect(art(t).pose, Pose.happy);
    expect(art(t).cap, isTrue);
    await t.pump(KukerController.duration);
    expect(art(t).pose, Pose.sleepy);
    await completeRemaining(t);
    await hit(t, find.text('Finish'));
    await hit(t, find.text('Kuker'));
    expect(art(t).cap, isTrue);
    await network.send(t, false);
    expect(art(t).pose, Pose.wake);
    expect(art(t).cap, isFalse);
    expect(art(t).outfit.head, Variant.hat);
    await network.send(t, true);
    await t.pumpWidget(const SizedBox());
    await p.saved;
    final before = jsonDecode(raw) as Map;
    final after = jsonDecode(store.raw!) as Map;
    expect(after.remove('map')['done'], {
      'sofia.neighbors': 1,
      'sofia.metro': 1,
    });
    before.remove('map');
    expect(before.remove('rewards')['milestones'], isEmpty);
    expect(after.remove('rewards')['milestones'], [
      'sofia.neighbors',
      'sofia.metro',
    ]);
    expect(after, before);
    final copy = await Preferences.load(store);
    await t.pumpWidget(Zdrasti(preferences: copy));
    await t.pumpAndSettle();
    await hit(t, find.text('Kuker'));
    expect(art(t).pose, Pose.idle);
    expect(art(t).cap, isFalse);
    expect(art(t).outfit.toJson(), p.outfit.toJson());
  });

  testWidgets('Reduced motion, keyboard activation, live status and Spanish', (
    t,
  ) async {
    final p = Preferences(Memory())..motion = Motion.on;
    await t.pumpWidget(Zdrasti(preferences: p));
    await t.pumpAndSettle();
    await hit(t, find.text('Kuker'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Fluffy Kuker')), findsOneWidget);
    expect(art(t).reduced, isTrue);
    await hit(t, find.text("Try a reaction"));
    await t.pumpAndSettle();
    final target = find.widgetWithText(OutlinedButton, 'Wave');
    await t.ensureVisible(target);
    Focus.of(t.element(find.text('Wave'))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 500));
    expect(art(t).pose, Pose.wave);
    await t.pump(const Duration(milliseconds: 500));
    expect(
      find.descendant(
        of: find.byType(KukerArt),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    p.update(() {
      p.ui = 'es';
      p.mode = ThemeMode.dark;
    });
    await t.pumpAndSettle();
    expect(find.text('Prototipo de Kuker'), findsOneWidget);
    await hit(t, find.text('Celebrar'));
    expect(find.text('Celebrando'), findsOneWidget);
    await hit(t, find.text('Descansar'));
    expect(art(t).pose, Pose.idle);
    await hit(t, find.text('Pensar'));
    expect(art(t).pose, Pose.thinking);
    await hit(t, find.text('Animar'));
    expect(art(t).pose, Pose.encourage);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Motion policy follows system and explicit override', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final p = Preferences(Memory());
    await t.pumpWidget(Zdrasti(preferences: p));
    await t.pumpAndSettle();
    await hit(t, find.text('Kuker'));
    expect(art(t).reduced, isTrue);
    p.update(() => p.motion = Motion.off);
    await t.pump();
    expect(art(t).reduced, isFalse);
    await t.pumpWidget(const SizedBox());
  });
}
