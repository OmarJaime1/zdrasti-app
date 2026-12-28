import 'chapter_support.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:zdrasti_preview/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/demo_pack.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/shell.dart';
import 'shell_test.dart' show Memory;
import 'kuker_test.dart' show FakeNetwork, hit, art;
import 'offline_test.dart' show Blocked;
import 'package:zdrasti_preview/network.dart';

final lesson = metro;
void solve(Attempt a) {
  final e = a.item;
  expect(
    a.edit(e.kind == TaskKind.write ? [e.answer.first] : e.answer),
    isTrue,
  );
  expect(a.check(), isTrue);
  expect(a.advance(), isTrue);
}

void main() {
  testWidgets('Keyboard matching and ordering, active replay and map reset', (
    t,
  ) async {
    final store = Memory();
    final a = Attempt(lesson);
    solve(a);
    final p = Preferences(store)
      ..attempt = a
      ..progress = through(2)
      ..winter = true;
    await t.pumpWidget(Zdrasti(preferences: p));
    await t.pumpAndSettle();
    await hit(t, find.text('Continue'));
    Future<void> key(String id) async {
      final button = find.byKey(ValueKey(id));
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      for (var i = 0; i < 15; i++) {
        final context = FocusManager.instance.primaryFocus?.context;
        if (context?.findAncestorWidgetOfExactType<OutlinedButton>()?.key ==
            ValueKey(id)) {
          break;
        }
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
      }
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
    }

    await key('where');
    expect(a.input, ['where']);
    await hit(t, find.text('Clear answer'));
    expect(a.input, isEmpty);
    await key('where');
    await key('transport');
    await hit(t, find.text('Check'));
    await hit(t, find.text('Next'));
    await key('excuse');
    expect(a.input, ['excuse']);
    await t.pageBack();
    await t.pumpAndSettle();
    await hit(t, find.text('Reset map preview progress'));
    await hit(t, find.text('Reset preview'));
    await p.saved;
    final fresh = await Preferences.load(store);
    expect(fresh.attempt, isNull);
    expect(fresh.winter, isTrue);
    expect(fresh.progress.done, isEmpty);
  });
  test(
    'Stale attempt is discarded independently of prior map and outfit',
    () async {
      final store = Memory()
        ..raw = jsonEncode({
          'attempt': {...Attempt(lesson).toJson(), 'revision': 0},
          'map': through(2).toJson(),
          'outfit': {'head': 'head.hat'},
          'ui': 'es',
        });
      final p = await Preferences.load(store);
      expect(p.attempt, isNull);
      expect(p.progress.done, {helloId, metroId});
      expect(p.ui, 'es');
      expect(p.outfit.head.id, 'head.hat');
    },
  );
  test('Only a complete draft can run and it cannot publish', () {
    expect(DemoPack.read(DemoPack.manifest, 'es').publishable, isFalse);
    for (final field in [
      {'target': 'en'},
      {'source': ''},
      {'review': 'approved'},
      {'content': []},
    ]) {
      expect(
        DemoPack.supports({...DemoPack.manifest, ...field}, 'en'),
        isFalse,
      );
    }
    LessonData sample(
      String id,
      List<Exercise> items, [
      List<String> deps = const [],
    ]) => LessonData(
      id,
      1,
      lesson.title,
      lesson.objective,
      items,
      requires: deps,
    );
    final e = lesson.items.first;
    expect(() => DraftPack([lesson, lesson]), throwsFormatException);
    expect(
      () => DraftPack([
        sample('bad', [e, e]),
      ]),
      throwsFormatException,
    );
    expect(
      () => DraftPack([
        sample('bad', [e], ['missing']),
      ]),
      throwsFormatException,
    );
    expect(
      () => DraftPack([
        sample('a', [e], ['b']),
        sample('b', [e], ['a']),
      ]),
      throwsFormatException,
    );
    for (final bad in [
      Exercise(
        '',
        TaskKind.choice,
        prompt: e.prompt,
        hint: e.hint,
        why: e.why,
        options: e.options,
        answer: e.answer,
      ),
      Exercise(
        'x',
        TaskKind.choice,
        prompt: ('Prompt', ''),
        hint: e.hint,
        why: e.why,
        options: e.options,
        answer: e.answer,
      ),
      Exercise(
        'x',
        TaskKind.choice,
        prompt: e.prompt,
        hint: e.hint,
        why: e.why,
        options: [...e.options, e.options.first],
        answer: e.answer,
      ),
      Exercise(
        'x',
        TaskKind.choice,
        prompt: e.prompt,
        hint: e.hint,
        why: e.why,
        options: e.options,
        answer: ['unknown'],
      ),
      Exercise(
        'x',
        TaskKind.match,
        prompt: e.prompt,
        hint: e.hint,
        why: e.why,
        options: e.options,
        answer: ['metro', 'park', 'bakery'],
        stems: ['one'],
      ),
      Exercise(
        'x',
        TaskKind.order,
        prompt: e.prompt,
        hint: e.hint,
        why: e.why,
        options: lesson.items[2].options,
        answer: ['is', 'is', 'place', 'where'],
      ),
      for (final answers in <List<String>>[
        [],
        ['metro'],
        [''],
        ['метрото', '???'],
      ])
        Exercise(
          'x',
          TaskKind.write,
          prompt: e.prompt,
          hint: e.hint,
          why: e.why,
          answer: answers,
        ),
    ]) {
      expect(bad.validate, throwsFormatException);
    }
  });
  test('Choice IDs, one-to-one pairs and order including repeated words', () {
    for (final e in lesson.items.take(3)) {
      expect(e.correct(e.answer), isTrue);
      expect(e.correct(['?']), isFalse);
      expect(e.correct([e.answer.first, e.answer.first]), isFalse);
      expect(
        e.correct(
          e.kind == TaskKind.choice ? ['park'] : e.answer.reversed.toList(),
        ),
        isFalse,
      );
    }
    final e = lesson.items[2];
    final same = Exercise(
      'repeat',
      TaskKind.order,
      prompt: e.prompt,
      hint: e.hint,
      why: e.why,
      options: [(id: 'a', label: ('е', 'е')), (id: 'b', label: ('е', 'е'))],
      answer: ['a', 'b'],
    );
    same.validate();
    expect(same.correct(['b', 'a']), isTrue);
    expect(same.correct(['a', 'a']), isFalse);
  });
  test(
    'Explicit Cyrillic variants, canonical marks and conservative punctuation',
    () {
      final e = lesson.items.last;
      for (final input in [
        '  КЪДЕ   е\tМЕТРОТО ? ',
        'Извинете, къде е метрото',
        'Къде е метрото?',
      ]) {
        expect(e.correct([input]), isTrue);
      }
      for (final input in [
        'Къде е метрото??',
        'Къде е метрото!',
        'Къде е мeтрото',
        'Kade e metroto',
        'Къде е парка',
        'Къде е метрото\u0300',
        'къде е метрото0',
      ]) {
        expect(e.correct([input]), isFalse);
      }
      expect(normalize('И\u0300 и\u0306'), 'Ѝ й');
      expect(normalize('ѝ'), isNot(normalize('и')));
      expect(normalize('Къде?'), 'Къде?');
    },
  );
  test('Restore replays answers in order and cannot bypass recap', () {
    final a = Attempt(lesson);
    expect(a.advance(), isFalse);
    expect(a.check(), isFalse);
    expect(a.finish(), isNull);
    a.edit(['park']);
    a.check();
    expect(a.edit(['metro']), isFalse);
    expect(a.advance(), isFalse);
    final retry = Attempt.restore(lesson, a.toJson())!;
    expect(retry.correct, isFalse);
    expect(retry.retry(), isTrue);
    solve(retry);
    for (final change in <Map<String, Object?>>[
      {'lesson': 'old'},
      {'revision': 2},
      {'item': 'write'},
      {
        'input': ['unknown'],
      },
      {
        'input': [null],
      },
      {'checked': true},
      {'solved': []},
      {
        'solved': [
          {
            'id': 'place',
            'answer': ['park'],
          },
        ],
      },
      {
        'solved': [
          {
            'id': 'words',
            'answer': ['metro'],
          },
        ],
      },
    ]) {
      expect(Attempt.restore(lesson, {...retry.toJson(), ...change}), isNull);
    }
    while (!retry.recap) {
      expect(retry.finish(), isNull);
      solve(retry);
    }
    final recap = Attempt.restore(
      lesson,
      jsonDecode(jsonEncode(retry.toJson())),
    )!;
    final result = recap.finish()!;
    expect(result.id, lesson.id);
    expect(result.revision, lesson.revision);
    expect(recap.finish(), isNull);
  });
  testWidgets('Cold offline reconstruction at 200%, writing, hints and recap', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1280, 800);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final store = Memory();
    final p = Preferences(store)
      ..progress = through(1)
      ..mode = ThemeMode.dark
      ..motion = Motion.on
      ..ui = 'es';
    final a = Attempt(lesson);
    for (var i = 0; i < 3; i++) {
      solve(a);
    }
    p.update(() => p.attempt = a);
    final network = FakeNetwork()..initial = LinkState.offline;
    Future<void> start(Preferences prefs) async {
      await t.pumpWidget(Zdrasti(preferences: prefs, network: network));
      await t.pumpAndSettle();
      await hit(t, find.text('Continuar'));
    }

    await start(p);
    await hit(t, find.text('Ver pista'));
    expect(find.textContaining('Use Cyrillic'), findsOneWidget);
    expect(art(t).cap, isTrue);
    await t.enterText(find.byType(TextField), 'къде е');
    await t.pumpWidget(const SizedBox());
    await p.saved;
    final copy = await Preferences.load(store);
    await start(copy);
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text,
      'къде е',
    );
    await network.send(t, false);
    expect(art(t).cap, isFalse);
    await hit(t, find.text('Comprobar'));
    expect(find.textContaining('Model answer'), findsOneWidget);
    await hit(t, find.text('Reintentar'));
    await t.enterText(find.byType(TextField), 'Къде е метрото?');
    await t.pump();
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await hit(t, find.text('Resumen'));
    expect(copy.progress.done, {helloId});
    await hit(t, find.text('Finalizar'));
    await copy.saved;
    final saved = await Preferences.load(store);
    expect(saved.attempt, isNull);
    expect(saved.progress.done, {helloId, metroId});
    expect(saved.ui, 'es');
    expect(saved.instruction, 'en');
  });
  testWidgets('Invalid pack blocks entry and preserves prior progress', (
    t,
  ) async {
    final p = Preferences(Memory())..progress = through(2);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Shell(preferences: p, pack: null),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('unavailable in this build'), findsWidgets);
    expect(p.progress.done, {helloId, metroId});
    expect(p.attempt, isNull);
  });
  testWidgets(
    'Failed attempt writes remain visible and restart requires consent',
    (t) async {
      final p = Preferences(Blocked())..progress = through(1);
      await t.pumpWidget(Zdrasti(preferences: p));
      await t.pumpAndSettle();
      await hit(t, find.text('Continue'));
      await hit(t, find.text('The metro'));
      expect(find.textContaining('Local storage unavailable'), findsOneWidget);
      await hit(t, find.byTooltip('Restart lesson'));
      await hit(t, find.text('Cancel'));
      expect(p.attempt!.input, ['metro']);
      await hit(t, find.byTooltip('Restart lesson'));
      await hit(t, find.widgetWithText(FilledButton, 'Restart lesson'));
      expect(p.attempt!.input, isEmpty);
    },
  );
}
