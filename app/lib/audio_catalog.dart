import 'learning.dart';
import 'sofia_lessons.dart';

enum Channel { speech, music, effects }

enum ClipId {
  metro(
    'bg.metro',
    Channel.speech,
    'metro',
    revision: 1,
    transcript: 'Извинете, къде е метрото?',
    lesson: whereContent,
    item: 'place',
  ),
  right(
    'bg.right',
    Channel.speech,
    'right',
    transcript: 'Надясно',
    lesson: parkContent,
    item: 'fork',
  ),
  water(
    'bg.water',
    Channel.speech,
    'water',
    transcript: 'Вода, моля.',
    lesson: foodContent,
    item: 'drink',
  ),
  breeze('music.breeze', Channel.music, 'breeze'),
  tap('effects.tap', Channel.effects, 'tap');

  const ClipId(
    this.id,
    this.channel,
    this.file, {
    this.transcript,
    this.lesson,
    this.item,
    this.revision = 1,
  });
  final String id, file;
  final String? transcript, lesson, item;
  final Channel channel;
  final int revision;
  String get path => 'audio/$file.wav';
  String? get locale => channel == Channel.speech ? 'bg' : null;
  String get source => locale == null
      ? 'Zdrasti procedural fixture'
      : 'eSpeak NG zls/bg · Echogarden 0.3.5';
  String get license => locale == null
      ? 'Original fixture'
      : 'Freely usable synthesis output · see AUDIO.md';
  String get review => locale == null ? 'temporary' : 'draft';
}

abstract final class AudioCatalog {
  static const revision = 1;
  static ClipId? forItem(LessonData l, Exercise e) {
    for (final c in ClipId.values) {
      if (c.lesson == l.id && c.item == e.id && e.context == c.transcript) {
        return c;
      }
    }
    return null;
  }

  static void validate(
    Iterable<ClipId> clips,
    Map<String, LessonData> content,
  ) {
    final ids = <String>{}, paths = <String>{}, links = <String>{};
    for (final c in clips) {
      if (!RegExp(r'^[a-z]+\.[a-z]+$').hasMatch(c.id) ||
          !ids.add(c.id) ||
          !paths.add(c.path) ||
          !RegExp(r'^audio/[a-z]+\.wav$').hasMatch(c.path) ||
          c.revision < 1) {
        throw FormatException('Invalid clip ${c.id}');
      }
      if (c.channel == Channel.speech) {
        final lesson = content[c.lesson];
        if (lesson == null ||
            c.transcript == null ||
            !links.add('${c.lesson}:${c.item}') ||
            !lesson.items.any(
              (e) => e.id == c.item && e.context == c.transcript,
            )) {
          throw FormatException('Invalid speech link ${c.id}');
        }
      }
    }
    if (ids.length != ClipId.values.length) {
      throw const FormatException('Incomplete catalog');
    }
  }
}

const meanings = {
  ClipId.metro: (
    'Excuse me, where is the metro?',
    'Disculpe, ¿dónde está el metro?',
  ),
  ClipId.right: ('To the right', 'A la derecha'),
  ClipId.water: ('Water, please', 'Agua, por favor'),
};

Exercise listeningExercise(ClipId clip) {
  final meaning = meanings[clip];
  if (meaning == null) throw ArgumentError.value(clip);
  return Exercise(
    'listen.${clip.file}',
    TaskKind.choice,
    prompt: ('Which meaning fits the phrase?', '¿Qué significa la frase?'),
    hint: (
      'Listen again or read the text.',
      'Escucha otra vez o lee el texto.',
    ),
    why: meaning,
    options: [
      for (final entry in meanings.entries)
        (id: entry.key.id, label: entry.value),
    ],
    answer: [clip.id],
  );
}
