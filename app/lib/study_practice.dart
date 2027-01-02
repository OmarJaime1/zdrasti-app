import 'learning.dart';
import 'study_catalog.dart';

class Round {
  Round._({required this.exercise, List<Letter> letters = const [], this.entry})
    : letters = List.unmodifiable(letters);
  final Exercise exercise;
  final List<Letter> letters;
  final StudyEntry? entry;
  final int revision = StudyCatalog.revision;
  List<String> get targets => [
    for (final l in letters) l.id,
    if (entry != null) entry!.id,
  ];
}

Copy _bg(String value) => (value, value);

/// Use actual word membership, never invert ambiguous Latin spellings.
Round spot(Letter l) {
  final index = alphabet.indexOf(l);
  final others = [
    ...alphabet.skip(index + 1),
    ...alphabet.take(index),
  ].where((x) => !l.example.contains(x.lower)).take(2).toList();
  final choices = [...others]..insert(index % 3, l);
  return Round._(
    letters: [l],
    exercise: Exercise(
      'spot.${l.id}',
      TaskKind.choice,
      context: l.example,
      prompt: (
        'Which capital matches a letter in this word?',
        '¿Qué mayúscula corresponde a una letra de esta palabra?',
      ),
      hint: ('Look at the lowercase letters.', 'Fíjate en las minúsculas.'),
      why: (
        '${l.upper} ${l.lower} · ${l.meaning.$1}. ${l.sound.$1}',
        '${l.upper} ${l.lower} · ${l.meaning.$2}. ${l.sound.$2}',
      ),
      options: [for (final v in choices) (id: v.id, label: _bg(v.upper))],
      answer: [l.id],
    ),
  );
}

final impostors = List<Round>.unmodifiable([
  for (final l in alphabet.where((l) => l.group == LetterGroup.lookalikes))
    Round._(
      letters: [l],
      exercise: Exercise(
        'decode.${l.id}',
        TaskKind.choice,
        prompt: (
          'Which Cyrillic letter is written “${l.latin}” in Latin spelling?',
          '¿Qué letra cirílica se escribe «${l.latin}» en alfabeto latino?',
        ),
        hint: _bg(l.example),
        why: l.sound,
        options: spot(l).exercise.options,
        answer: [l.id],
      ),
    ),
]);

List<Round> pairs(List<Letter> group) {
  final rounds = <Round>[];
  for (var i = 0; i < group.length; i += 3) {
    final set = group.skip(i).take(3).toList();
    if (set.length == 1) set.add(group.first);
    final ordered = [...set.skip(1), set.first];
    rounds.add(
      Round._(
        letters: set,
        exercise: Exercise(
          'pair.${set.first.id}',
          TaskKind.match,
          stems: [for (final l in set) l.upper],
          prompt: (
            'Tap the lowercase partner for each capital in turn.',
            'Elige la minúscula de cada mayúscula por orden.',
          ),
          hint: ('Check each pair.', 'Comprueba cada pareja.'),
          why: _bg(set.map((l) => '${l.upper} ${l.lower}').join(' · ')),
          options: [for (final l in ordered) (id: l.id, label: _bg(l.lower))],
          answer: [for (final l in set) l.id],
        ),
      ),
    );
  }
  return rounds;
}

Round recall(StudyEntry item, {bool sign = false}) {
  // Keep the original distractors and their order stable across additions.
  final pool = sofiaEntries.contains(item) ? sofiaEntries : plovdivEntries;
  final i = pool.indexOf(item);
  final alternatives = [...pool.skip(i + 1), ...pool.take(i)].take(2).toList()
    ..insert(i % 3, item);
  return Round._(
    entry: item,
    exercise: Exercise(
      'recall.${item.id}',
      TaskKind.choice,
      context: sign ? item.bg.toUpperCase() : item.bg,
      prompt: sign
          ? ('What does this sign mean?', '¿Qué significa este letrero?')
          : ('Which meaning fits?', '¿Qué significa?'),
      hint: item.use,
      why: item.use,
      options: [for (final v in alternatives) (id: v.id, label: v.meaning)],
      answer: [item.id],
    ),
  );
}

final signs = List<Round>.unmodifiable([
  for (final id in ['sofia.metro', 'sofia.stop', 'sofia.pastry', 'sofia.water'])
    recall(entries.singleWhere((e) => e.id == id), sign: true),
]);
