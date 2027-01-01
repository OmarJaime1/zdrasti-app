import 'learning.dart';

Copy bg(String word) => (word, word);
Exercise choose(
  String id,
  String context,
  Copy prompt,
  Map<String, Copy> choices,
  String key,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.choice,
  context: context,
  prompt: prompt,
  hint: hint,
  why: why,
  options: [
    for (final option in choices.entries) (id: option.key, label: option.value),
  ],
  answer: [key],
);

Exercise arrange(
  String id,
  Copy prompt,
  Map<String, String> words,
  List<String> answer,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.order,
  prompt: prompt,
  options: [
    for (final word in words.entries) (id: word.key, label: bg(word.value)),
  ],
  answer: answer,
  hint: hint,
  why: why,
);

Exercise writeWord(
  String id,
  Copy prompt,
  String answer,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.write,
  prompt: prompt,
  hint: hint,
  why: why,
  foldCase: true,
  answer: [answer],
);

Exercise pair(
  String id,
  List<String> stems,
  Map<String, Copy> meanings,
  List<String> answer,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.match,
  prompt: (
    'Pick the meaning of each highlighted word in turn.',
    'Elige el significado de cada palabra destacada por turno.',
  ),
  stems: stems,
  options: [for (final m in meanings.entries) (id: m.key, label: m.value)],
  answer: answer,
  hint: hint,
  why: why,
);
