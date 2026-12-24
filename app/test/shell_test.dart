import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/main.dart';

void main() {
  Future<void> start(WidgetTester tester, Size size, {double scale = 1}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const Zdrasti());
    await tester.pumpAndSettle();
  }

  testWidgets('Adventure opens a demo and supports back', (tester) async {
    await start(tester, const Size(360, 640));
    expect(find.text('Sofia • Map placeholder'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Adventure preview'), findsOneWidget);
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
    expect(find.textContaining('prémium'), findsOneWidget);
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    expect(find.textContaining('prémium'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('premium'), findsOneWidget);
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
