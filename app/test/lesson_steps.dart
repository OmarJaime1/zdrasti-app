import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> completeRemaining(WidgetTester t) async {
  Future<void> tap(Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> next() => tap(find.text('Next'));
  Future<void> check() => tap(find.text('Check'));
  await next();
  for (final group in [
    ['where', 'transport'],
    ['excuse', 'where', 'is', 'place'],
  ]) {
    for (final key in group) {
      await tap(find.byKey(ValueKey(key)));
    }
    await check();
    await next();
  }
  await t.enterText(find.byType(TextField), 'къде е метрото');
  await t.pumpAndSettle();
  await check();
  await tap(find.text('Recap'));
  expect(find.textContaining('Recap · 4 / 4'), findsOneWidget);
}
