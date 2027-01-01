import 'package:zdrasti_preview/revision.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/assessment.dart';
import 'package:zdrasti_preview/sofia_assessment.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/network.dart';
import 'chapter_support.dart';
import 'kuker_test.dart' show FakeNetwork, art, hit;
import 'shell_test.dart' show Memory;
import 'offline_test.dart' show Blocked;

List<String> answer(Exercise e) =>
    e.kind == TaskKind.write ? [e.answer.first] : e.answer;
AssessmentAttempt complete(Set<int> skips) {
  final a = AssessmentAttempt(sofiaCheck);
  while (!a.recap) {
    if (!skips.contains(a.index)) expect(a.edit(answer(a.item)), isTrue);
    expect(a.submit(skip: skips.contains(a.index)), isTrue);
  }
  return a;
}

MapProgress atGate(int n) => through(n).select(atlas.nodes[guardianId]!);
void main() {
  final d = sofiaCheck;
  test(
    'Draft inventory, ordered prerequisites, coverage, duplicate keys and policy',
    () {
      expect(d.publishable, isFalse);
      expect(d.items.length, 10);
      expect(d.lessons, chapterLessons.take(5));
      expect(
        d.items.map((q) => q.exercise.kind).toSet(),
        TaskKind.values.toSet(),
      );
      void validate(List<Question> rows, {int target = 8}) => Assessment(
        id: d.id,
        form: d.form,
        skills: d.skills,
        revision: 1,
        title: d.title,
        instructions: d.instructions,
        target: target,
        perObjective: 2,
        minimum: 1,
        prerequisites: d.lessons,
        questions: rows,
      );
      expect(() => validate(d.items, target: 11), throwsFormatException);
      expect(() => validate(d.items.skip(1).toList()), throwsFormatException);
      expect(
        () => validate([...d.items]..[5] = d.items.first),
        throwsFormatException,
      );
      expect(
        () => validate(
          [...d.items]
            ..[0] = (objective: 'bad', exercise: d.items.first.exercise),
        ),
        throwsFormatException,
      );
    },
  );
  test(
    'Target depends on every objective, wrong order earns zero, finish once',
    () {
      for (final (misses, target) in <(Set<int>, bool)>[
        ({}, true),
        ({0, 1}, true),
        ({0, 5}, false),
        ({2, 3, 4}, false),
        ({for (int i = 0; i < 10; i++) i}, false),
      ]) {
        final a = complete(misses);
        expect(a.submit(skip: true), isFalse);
        final r = a.finish()!;
        expect(r, isNot(isA<Completion>()));
        expect(a.finish(), isNull);
        expect(r.count(), 10 - misses.length);
        expect(r.reached, target);
        expect(
          r.recommendations.map((l) => l.objective.id).toSet(),
          misses.map((i) => d.items[i].objective).toSet(),
        );
      }
      final a = AssessmentAttempt(d);
      for (int i = 0; i < 3; i++) {
        a.submit(skip: true);
      }
      expect(a.edit(['a', 'a']), isFalse);
      a.edit(['a', 'b', 'c']);
      a.submit();
      while (!a.recap) {
        a.submit(skip: true);
      }
      expect(a.finish()!.count(), 0);
    },
  );
  test('Lock and bounded restore, normalization and score forgery', () {
    final a = AssessmentAttempt(d);
    expect(a.finish(), isNull);
    expect(a.edit(['unknown']), isFalse);
    expect(a.submit(), isFalse);
    a.edit(['a']);
    a.submit();
    expect(a.submit(), isFalse);
    expect(a.item.correct(['Kъде е метрото?']), isFalse);
    expect(a.edit(['я' * 81]), isFalse);
    a.edit([' Извинете,  КЪДЕ е метрото ']);
    expect(a.item.correct(a.input), isTrue);
    final raw = a.toJson();
    expect(AssessmentAttempt.restore(d, raw)!.input, a.input);
    for (final invalid in [
      {'form': 'bad'},
      {'revision': 2},
      {'current': 'bad'},
      {'rows': List.filled(11, null)},
      {
        'input': [4],
      },
      {
        'rows': [
          {
            'id': 'counter',
            'answer': ['a'],
            'skip': true,
          },
        ],
      },
    ]) {
      expect(AssessmentAttempt.restore(d, {...raw, ...invalid}), isNull);
    }
    final r = complete({0, 5}).finish()!.toJson();
    expect(
      AssessmentResult.restore(d, {
        ...r,
        'score': 10,
        'reached': true,
      })!.reached,
      isFalse,
    );
    expect(AssessmentResult.restore(d, {...r, 'revision': 0}), isNull);
    expect(AssessmentResult.restore(d, complete({}).toJson()), isNull);
    expect(AssessmentResult.restore(d, {...raw, 'finished': true}), isNull);
  });
  test('Independent saves, reset eligibility and stale fields', () async {
    final store = Memory();
    final p = Preferences(store)
      ..progress = atGate(5)
      ..attempt = Attempt(hello)
      ..assessment = complete({1});
    final session = p.assessment!;
    expect(p.finishAssessment(session), isTrue);
    expect(p.finishAssessment(session), isFalse);
    p.beginAssessment();
    await p.saved;
    final raw = jsonDecode(store.raw!) as Map;
    final restored = await Preferences.load(store);
    expect(restored.latest!.count(), 9);
    expect(restored.assessment!.index, 0);
    expect(restored.attempt!.lesson, hello);
    store.raw = jsonEncode({...raw, 'assessment': false});
    expect((await Preferences.load(store)).latest!.count(), 9);
    store.raw = jsonEncode({...raw, 'latestAssessment': []});
    expect((await Preferences.load(store)).assessment, isNotNull);
    store.raw = jsonEncode({...raw, 'map': atGate(4).toJson()});
    final stale = await Preferences.load(store);
    expect(stale.latest, isNull);
    expect(stale.assessment, isNull);
  });
  testWidgets(
    'Gate, keyboard, offline pause, neutral answers, delayed feedback, review, retake and reset',
    (t) async {
      final store = Memory()
        ..raw = jsonEncode({
          'map': atGate(4).toJson(),
          'attempt': Attempt(metro).toJson(),
          'outfit': {'head': 'head.winter'},
          'motion': 'on',
        });
      var p = await Preferences.load(store);
      final network = FakeNetwork()..initial = LinkState.offline;
      Future<void> start() async {
        await t.pumpWidget(Zdrasti(preferences: p, network: network));
        await t.pumpAndSettle();
      }

      Future<void> tap(String label) => hit(t, find.text(label).last);
      await start();
      expect(find.text('Start optional check'), findsNothing);
      p.update(() => p.progress = atGate(5));
      await t.pumpAndSettle();
      expect(find.text('Meet the guardian'), findsOneWidget);
      await tap('Start optional check');
      expect(
        find.textContaining('8/10 or more. Minimum correct per objective · 1.'),
        findsOneWidget,
      );
      expect(art(t).cap, isTrue);
      expect(art(t).reduced, isTrue);
      await network.send(t, false);
      expect(art(t).outfit.head, Variant.winter);
      expect(art(t).cap, isFalse);
      await network.send(t, true);
      final option = find.text('Здрасти!');
      await t.ensureVisible(option);
      Focus.of(t.element(option)).requestFocus();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(p.assessment!.input, ['a']);
      await tap('Submit answer');
      await t.enterText(find.byType(TextField), 'Къде');
      await tap('Return to map');
      await p.saved;
      await t.pumpWidget(const SizedBox());
      p = await Preferences.load(store);
      await start();
      expect(p.attempt!.lesson, metro);
      await tap('Resume independent practice');
      expect(find.text('Къде'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Къде е метрото?');
      await tap('Submit answer');
      await tap('Skip question');
      await tap('Cancel');
      expect(p.assessment!.index, 2);
      await tap('Skip question');
      await tap('Skip question');
      while (!p.assessment!.recap) {
        final a = p.assessment!;
        expect(art(t).pose, Pose.sleepy);
        expect(find.text('Show hint'), findsNothing);
        expect(find.textContaining('Model answer'), findsNothing);
        expect(find.textContaining('Latest draft result'), findsNothing);
        if (a.item.kind == TaskKind.write) {
          await t.enterText(find.byType(TextField), a.item.answer.first);
        } else {
          for (final id in a.item.answer) {
            await hit(t, find.byKey(ValueKey(id)));
          }
        }
        await tap('Submit answer');
      }
      expect(find.text('Answered · 9'), findsOneWidget);
      expect(p.latest, isNull);
      await tap('Finish practice');
      await tap('Finish practice');
      expect(p.latest!.count(), 8);
      expect(p.latest!.reached, isTrue);
      expect(p.progress.finished, isFalse);
      expect(p.rewards.xp, 100);
      expect(find.textContaining('Model answer'), findsNWidgets(10));
      await tap('Review lesson · New neighbors');
      await t.pumpAndSettle();
      expect(find.text('Switch lessons?'), findsOneWidget);
      await hit(t, find.byType(TextButton).last);
      await t.pumpAndSettle();
      expect(p.attempt!.lesson, metro);
      await tap('Latest draft result');
      await tap('Retake practice');
      expect(p.latest!.count(), 8);
      await tap('Return to map');
      final round = reviewCards.values.first.round;
      p.update(
        () => p.revision.observe(Observation(round), round.exercise.answer),
      );
      await tap('Reset map preview progress');
      await tap('Reset preview');
      await p.saved;
      final fresh = await Preferences.load(store);
      expect(fresh.revision.toJson(), p.revision.toJson());
      expect(fresh.assessment, isNull);
      expect(fresh.latest, isNull);
      expect(fresh.outfit.head, Variant.winter);
      expect(fresh.rewards.xp, 100);
    },
  );
  for (final size in [const Size(320, 568), const Size(1280, 800)]) {
    testWidgets(
      'English controls, Spanish instruction, blocked storage and 200% ${size.width}',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final p = Preferences(Blocked())
          ..progress = atGate(5)
          ..instruction = 'es'
          ..mode = ThemeMode.dark
          ..winter = true;
        await t.pumpWidget(Zdrasti(preferences: p));
        await t.pumpAndSettle();
        await hit(t, find.text('Start optional check'));
        expect(find.text(d.title.$2), findsOneWidget);
        expect(
          find.textContaining('Local storage unavailable'),
          findsOneWidget,
        );
        await hit(t, find.text('Return to map'));
        p.update(() {
          p.assessment = complete({1});
          p.ui = 'es';
          p.instruction = 'en';
        });
        await t.pumpAndSettle();
        await hit(t, find.text('Continuar práctica independiente'));
        await hit(t, find.text('Finalizar práctica'));
        await hit(t, find.text('Finalizar práctica').last);
        expect(
          find.textContaining('Último resultado provisional'),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            '8/10 o más. Mínimo de aciertos por objetivo · 1.',
          ),
          findsOneWidget,
        );
        expect(find.text(d.items.first.exercise.why.$1), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }
}
