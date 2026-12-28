import 'chapter_support.dart';
import 'package:flutter/material.dart';
import 'lesson_steps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:flutter/services.dart';

class SlowStore extends Memory {
  int writes = 0;
  @override
  Future<void> write(String value) async {
    if (writes++ == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await super.write(value);
  }
}

class Memory implements PreferenceStore {
  String? raw;
  @override
  Future<String?> read() async => raw;
  @override
  Future<void> write(String value) async {
    raw = value;
  }
}

Future<void> start(
  WidgetTester tester,
  Size size, {
  double scale = 1,
  int completed = 0,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    Zdrasti(preferences: Preferences(Memory())..progress = through(completed)),
  );
  await tester.pumpAndSettle();
}

void main() {
  test(
    'Rapid edits restore the newest snapshot even with a slow first write',
    () async {
      final store = SlowStore();
      final p = Preferences(store);
      p.update(() => p.music = .1);
      p.update(() => p.music = .9);
      await p.saved;
      expect((await Preferences.load(store)).music, .9);
    },
  );
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Bulgaria to Sofia and back, Teacher links to Study', (t) async {
    await start(t, const Size(768, 1024));
    expect(find.text('Bulgaria'), findsOneWidget);
    expect(find.text('Everyday Bulgarian'), findsOneWidget);
    await tap(t, find.text('Explore A1'));
    await tap(t, find.text('Explore Sofia'));
    expect(find.text('Greetings'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Explore the capital'), findsOneWidget);
    await tap(t, find.byTooltip('Teacher'));
    await tap(t, find.text('Explore free study'));
    expect(find.text('Phrasebook'), findsOneWidget);
  });

  testWidgets('Profile persists all settings through reconstruction', (
    t,
  ) async {
    final store = Memory();
    final p = Preferences(store);
    await t.pumpWidget(Zdrasti(preferences: p));
    await t.pumpAndSettle();
    await tap(t, find.text('Profile'));
    await tap(t, find.text('Spanish').last);
    expect(p.ui, 'en');
    expect(p.instruction, 'es');
    await tap(t, find.text('Dark'));
    await tap(t, find.text('Winter accents'));
    await tap(t, find.text('On'));
    await tap(t, find.text('Mute music'));
    for (final (i, value) in [.2, .9].indexed) {
      t.widget<Slider>(find.byType(Slider).at(i)).onChanged!(value);
    }
    await tap(t, find.text('ES'));
    expect(find.text('Perfil'), findsWidgets);
    await p.saved;
    await t.pumpWidget(const SizedBox());
    final restored = await Preferences.load(store);
    await t.pumpWidget(Zdrasti(preferences: restored));
    await t.pumpAndSettle();
    expect(find.text('Aventura'), findsWidgets);
    expect(find.byIcon(Icons.ac_unit), findsOneWidget);
    expect(restored.instruction, 'es');
    expect(restored.mode, ThemeMode.dark);
    expect(restored.motion, Motion.on);
    expect(restored.music, .2);
    expect(restored.effects, .9);
    expect(restored.muteMusic, isTrue);
    expect(restored.muteEffects, isFalse);
    restored.update(() {
      restored.winter = false;
      restored.muteEffects = true;
    });
    await restored.saved;
    final last = await Preferences.load(store);
    expect(last.winter, isFalse);
    expect(last.muteEffects, isTrue);
  });

  test('Missing, malformed and out-of-range values are safe', () async {
    final store = Memory();
    for (final value in [
      null,
      '{',
      '[]',
      '{"ui":23,"winter":"yes","music":2,"effects":-1,"mode":"never","motion":42}',
    ]) {
      store.raw = value;
      final p = await Preferences.load(store);
      expect(p.ui, 'en');
      expect(p.music, .6);
      expect(p.effects, .6);
      expect(p.mode, ThemeMode.system);
      expect(p.winter, isFalse);
      expect(p.reduced(true), isTrue);
      expect(p.reduced(false), isFalse);
      p.motion = Motion.off;
      expect(p.reduced(true), isFalse);
    }
  });

  testWidgets(
    'Spanish guidance with English chrome, retry, resume and finish',
    (t) async {
      await start(t, const Size(320, 568), scale: 2, completed: 1);
      await tap(t, find.byTooltip('Profile'));
      await tap(t, find.text('Spanish').last);
      await tap(t, find.byTooltip('Adventure'));
      await tap(t, find.text('Continue'));
      expect(find.text('¿Qué busca la persona?'), findsOneWidget);
      await tap(t, find.text('Una panadería'));
      await tap(t, find.text('Check'));
      expect(find.textContaining('Inténtalo'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await tap(t, find.text('Continue'));
      expect(find.textContaining('Inténtalo'), findsOneWidget);
      await tap(t, find.text('Try again'));
      await tap(t, find.text('El metro'));
      await tap(t, find.text('Check'));
      expect(find.textContaining('¡Correcto!'), findsOneWidget);
      await completeRemaining(t);
      await tap(t, find.text('Finish'));
      expect(find.text('Continue'), findsOneWidget);
    },
  );

  testWidgets('Keyboard selection, labels and minimum targets', (t) async {
    await start(t, const Size(360, 800));
    expect(find.bySemanticsLabel(RegExp('Study')), findsWidgets);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await tap(t, find.text('Continue'));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    for (int i = 0; i < 6; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      if (FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<OutlinedButton>() !=
          null) {
        break;
      }
    }
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(
      t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('Winter keeps readable functional colors and motion override', (
    t,
  ) async {
    final p = Preferences(Memory());
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      p.update(() {
        p.mode = mode;
        p.winter = false;
        p.motion = Motion.on;
      });
      await t.pumpWidget(Zdrasti(preferences: p));
      await t.pumpAndSettle();
      final context = t.element(find.byType(Scaffold));
      final colors = Theme.of(context).colorScheme;
      p.update(() => p.winter = true);
      await t.pumpAndSettle();
      expect(Theme.of(context).colorScheme, colors);
      expect(MediaQuery.disableAnimationsOf(context), isTrue);
      for (final pair in [
        (colors.onSurface, colors.surface),
        (colors.onPrimary, colors.primary),
        (colors.secondary, colors.surface),
      ]) {
        final a = pair.$1.computeLuminance() + .05,
            b = pair.$2.computeLuminance() + .05;
        expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
      }
    }
  });

  testWidgets('Adventure opens a demo and supports back', (tester) async {
    await start(tester, const Size(360, 640));
    expect(find.text('Bulgaria'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('New neighbors · 1 / 4'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  for (final size in [const Size(320, 568), const Size(1280, 800)]) {
    testWidgets('All destinations at $size with large text', (tester) async {
      await start(tester, size, scale: 2);
      expect(
        find.byType(NavigationBar),
        size.width < 800 ? findsOneWidget : findsNothing,
      );
      for (final entry in {
        Icons.menu_book_outlined: 'Study',
        Icons.forum_outlined: 'Teacher',
        Icons.pets_outlined: 'Kuker',
        Icons.person_outline: 'Profile',
        Icons.explore_outlined: 'Adventure',
      }.entries) {
        final target = find.byIcon(entry.key).first;
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.text(entry.value),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Locale and selection survive resizing', (tester) async {
    await start(tester, const Size(1200, 800), scale: 1.5);
    await tester.tap(find.text('Teacher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ES'));
    await tester.pumpAndSettle();
    expect(find.text('Aventura'), findsOneWidget);
    expect(find.textContaining('Prémium'), findsOneWidget);
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    expect(find.textContaining('Prémium'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Premium'), findsOneWidget);
  });

  testWidgets('System brightness with explicit overrides', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await start(tester, const Size(420, 820));
    Brightness current() =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;
    expect(current(), Brightness.dark);
    for (final option in ['Light', 'Dark', 'System']) {
      await tester.tap(find.byTooltip('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
      expect(current(), option == 'Light' ? Brightness.light : Brightness.dark);
    }
  });
}
