import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'package:zdrasti_preview/study_catalog.dart';
import 'package:zdrasti_preview/study_practice.dart';
import 'audio_test.dart' show Rig;
import 'shell_test.dart' show Memory;
import 'kuker_test.dart' show hit;
import 'chapter_support.dart' show through;

void main() {
  test('Draft inventory, shapes, bilingual sound and official spelling', () {
    StudyCatalog.validate(alphabet, entries);
    expect(StudyCatalog.review, 'draft');
    expect(
      () => StudyCatalog.validate(alphabet.reversed.toList(), entries),
      throwsFormatException,
    );
    expect(
      () => StudyCatalog.validate(alphabet, [...entries, entries.first]),
      throwsFormatException,
    );
    const upper = 'АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЬЮЯ';
    expect(alphabet.map((l) => l.upper).join(), upper);
    expect(alphabet.map((l) => l.lower).join(), upper.toLowerCase());
    expect(
      alphabet.map((l) => l.latin).join(' '),
      'a b v g d e zh z i y k l m n o p r s t u f h ts ch sh sht a y yu ya',
    );
    expect(
      transliterate('София, България, шофьор, Йордан, ЩУКА'),
      'Sofia, Bulgaria, shofyor, Yordan, SHTUKA',
    );
    for (final l in alphabet) {
      expect(l.sound.$1, isNot(l.sound.$2));
      expect(l.sound.$2, isNot(l.latin));
      expect(l.example, contains(l.lower));
    }
    expect(
      [
        for (final g in LetterGroup.values)
          alphabet.where((l) => l.group == g).map((l) => l.upper).join(),
      ],
      ['АКМОТ', 'ВНРСУХ', 'БГДЕЖЗИЙЛПФЦЧШЩЪЬЮЯ'],
    );
    expect(sofiaEntries, hasLength(24));
    expect(entries, hasLength(35));
  });
  test('Unique recognition answers and deterministic prompts', () {
    for (final l in alphabet) {
      final e = spot(l).exercise;
      expect(
        e.options
            .where((o) => l.example.contains(o.label.$1.toLowerCase()))
            .single
            .id,
        l.id,
      );
    }
    expect(impostors, hasLength(6));
    for (final r in impostors) {
      final l = r.letters.single;
      expect(alphabet.where((x) => x.latin == l.latin).single, l);
    }
    for (final r in [
      ...alphabet.map(spot),
      ...impostors,
      ...pairs(alphabet),
      ...signs,
      ...entries.map(recall),
    ]) {
      final e = r.exercise;
      e.validate();
      expect(e.correct(e.answer), isTrue);
      expect(
        e.correct([e.options.firstWhere((o) => o.id != e.answer.first).id]),
        isFalse,
      );
      for (final lang in ['en', 'es']) {
        expect(
          e.options.map((o) => o.label.inLanguage(lang)).toSet(),
          hasLength(e.options.length),
        );
      }
    }
  });
  test(
    'Search folds case and whitespace and intersects topic and language',
    () {
      for (final q in ['  ВОДА ', 'VoDa', 'AGUA']) {
        expect(lookup(q, Topic.food, 'es').first.id, 'sofia.water');
      }
      expect(lookup('water', Topic.food, 'es'), isEmpty);
      expect(lookup('water', Topic.transport, 'en'), isEmpty);
      expect(lookup('where   IS', null, 'en'), isNotEmpty);
    },
  );
  test(
    'Revision-aware coverage is bounded and independent of existing saved work',
    () async {
      final store = Memory();
      final p = Preferences(store)
        ..progress = through(5)
        ..attempt = Attempt(metro);
      p.update(() {});
      await p.saved;
      final old = jsonDecode(store.raw!) as Map;
      old.remove('study');
      store.raw = jsonEncode(old);
      final saved = await Preferences.load(store);
      await saved.saved;
      expect(saved.study.latin, isFalse);
      final before = jsonDecode(store.raw!) as Map..remove('study');
      saved.update(() {
        saved.study.latin = true;
        for (final l in [...alphabet, ...alphabet]) {
          saved.study.record(l);
        }
      });
      await saved.saved;
      expect(jsonDecode(store.raw!) as Map..remove('study'), before);
      final restored = await Preferences.load(store);
      expect(restored.study.count, 30);
      expect(restored.study.latin, isTrue);
      final raw = restored.study.toJson()
        ..['letters'] = [alphabet.first.id, 'bogus', 42, alphabet.first.id];
      expect((StudyHistory()..restore(raw)).count, 1);
      final stale = StudyHistory()..restore(raw..['revision'] = 0);
      expect(stale.count, 0);
      expect(stale.latin, isTrue);
    },
  );

  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Study keyboard, case pairs, retry, shapes and signs at 200% $width',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, width == 320 ? 568 : 800);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final p = Preferences(Memory())
          ..mode = ThemeMode.dark
          ..winter = true
          ..motion = Motion.on;
        final rig = Rig();
        await t.pumpWidget(Zdrasti(preferences: p, createPlayer: rig.create));
        await t.pumpAndSettle();
        Future<void> tap(String title) => hit(t, find.text(title).first);
        Future<void> choose(String key) => hit(t, find.byKey(ValueKey(key)));
        await hit(
          t,
          width < 800 ? find.byTooltip('Study') : find.text('Study').first,
        );
        Focus.of(t.element(find.text('Alphabet'))).requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        await tap('Lookalikes');
        expect(find.text('А а'), findsNothing);
        expect(find.bySemanticsLabel(RegExp('Р р ·')), findsWidgets);
        await tap('Show Latin spelling');
        expect(find.text('r'), findsOneWidget);
        await choose('letter.420');
        await t.pumpAndSettle();
        expect(find.textContaining('Looks like Latin P'), findsOneWidget);
        await tap('Close');
        await t.pumpAndSettle();
        await tap('Print and handwriting');
        expect(find.textContaining('Some Bulgarian forms'), findsOneWidget);
        await tap('Spot a letter');
        await choose('letter.413');
        await tap('Check');
        final missed = p.revision['letter.412']!;
        expect(missed.stage, 0);
        await tap('Try again');
        await choose('letter.412');
        await tap('Check');
        await tap('Next');
        await tap('Back to alphabet');
        expect(p.revision['letter.412'], same(missed));
        await tap('Match letter pairs');
        for (final id in ['letter.412', 'letter.41d', 'letter.420']) {
          await choose(id);
        }
        await tap('Check');
        await tap('Next');
        await tap('Back to alphabet');
        expect(p.revision['letter.41d']!.stage, 1);
        expect(p.revision['letter.420']!.stage, 1);
        await tap('Decode lookalikes');
        await choose('letter.413');
        await tap('Check');
        expect(p.revision['letter.412'], isNot(same(missed)));
        await tap('Back to alphabet');
        await tap('Read Sofia signs');
        expect(find.text('МЕТРО'), findsOneWidget);
        await choose('sofia.metro');
        await tap('Check');
        await tap('Next');
        expect(p.revision['sofia.metro']!.stage, 1);
        expect(p.study.count, 3);
        expect(rig.players, isEmpty);
        expect(p.rewards.xp, 0);
      },
    );
  }
  testWidgets(
    'Search, reveal and recall with Spanish teaching and English controls',
    (t) async {
      final p = Preferences(Memory())..instruction = 'es';
      final rig = Rig();
      await t.pumpWidget(Zdrasti(preferences: p, createPlayer: rig.create));
      await t.pumpAndSettle();
      Future<void> tap(String title) => hit(t, find.text(title).first);
      Future<void> search(String q) async {
        await t.enterText(find.byType(TextField), q);
        await t.pumpAndSettle();
      }

      await tap('Study');
      await tap('Vocabulary');
      await search('voda');
      await tap('Reveal meaning');
      expect(find.textContaining('agua'), findsWidgets);
      expect(p.revision.plan().fresh, hasLength(65));
      await tap('Practice these cards');
      await hit(t, find.byKey(const ValueKey('sofia.water')));
      await tap('Check');
      expect(p.revision['sofia.water']!.stage, 1);
      await tap('Back to cards');
      await tap('Back to Study');
      await tap('Phrasebook');
      await tap('Food and drinks');
      await search('МЕТРО');
      expect(find.textContaining('No entries found'), findsOneWidget);
      await tap('Clear filters');
      await search('ВОДА');
      expect(find.textContaining('agua'), findsWidgets);
      expect(rig.players, isEmpty);
    },
  );
}
