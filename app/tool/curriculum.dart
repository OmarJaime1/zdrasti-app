import 'dart:convert';
import 'dart:io';
import 'package:zdrasti_preview/audio_catalog.dart';
import 'package:zdrasti_preview/course.dart';
import 'package:zdrasti_preview/curriculum.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/revision.dart';
import 'package:zdrasti_preview/study_catalog.dart';

typedef Row = Map<String, Object?>;
Row copy(Copy value) => {'en': value.$1, 'es': value.$2};
const pending = {
  'bgNative': 'pending',
  'en': 'pending',
  'es': 'pending',
  'pedagogy': 'pending',
};

Row exercise(Exercise e, int revision) => {
  'id': e.id,
  'revision': revision,
  'kind': e.kind.name,
  'prompt': copy(e.prompt),
  'context': e.context,
  'stems': e.stems,
  'options': {for (final o in e.options) o.id: copy(o.label)},
  'accepted': e.answer,
  'model': copy((e.model('en'), e.model('es'))),
  'foldCase': e.foldCase,
  'finalQuestion': e.finalQuestion,
  'hint': copy(e.hint),
  'feedback': copy(e.why),
  'review': pending,
};

Row chapter(Chapter c) {
  final form = c.assessment;
  return {
    'id': c.id,
    'title': copy(c.title),
    'pack': c.packId,
    'revision': c.revision,
    'status': c.review,
    'source': c.source,
    'review': pending,
    'publishable': c.publishable,
    'discoveries': c.discoveries,
    'guardian': c.guardian,
    'route': [
      for (final n in c.route)
        {
          'stop': n.stop,
          'lesson': n.lesson.id,
          'revision': n.lesson.revision,
          'title': copy(n.lesson.title),
          'requires': n.lesson.requires,
          'objective': n.lesson.objective.id,
          'goal': copy(n.lesson.objective.goal),
          'items': [
            for (final e in n.lesson.items) exercise(e, n.lesson.revision),
          ],
        },
    ],
    if (form != null)
      'assessment': {
        'id': form.id,
        'revision': form.revision,
        'form': form.form,
        'title': copy(form.title),
        'instructions': copy(form.instructions),
        'target': form.target,
        'minimum': form.minimum,
        'perObjective': form.perObjective,
        'skills': {for (final s in form.skills.entries) s.key: copy(s.value)},
        'requires': form.lessons.map((l) => l.id).toList(),
        'empiricalValidation': 'pending',
        'items': [
          for (final q in form.items)
            {'objective': q.objective, ...exercise(q.exercise, form.revision)},
        ],
      },
    'evidence': [
      for (final l in c.links)
        {
          'lesson': l.lesson,
          'revision': l.revision,
          'item': l.item,
          'option': l.option,
          'entry': l.entry,
          'studyRevision': l.studyRevision,
        },
    ],
    'audio': [
      for (final a in c.audio)
        {
          'id': a.clip.id,
          'revision': a.revision,
          'path': a.clip.path,
          'channel': a.clip.channel.name,
          'status': a.clip.review,
          'source': a.clip.source,
          'license': a.clip.license,
          'provenanceReview': 'pending',
          'lesson': a.clip.lesson,
          'lessonRevision': a.lessonRevision,
          'item': a.clip.item,
          'transcript': a.clip.transcript,
          if (meanings.containsKey(a.clip))
            'listening': exercise(listeningExercise(a.clip), a.revision),
          if (a.clip.channel == Channel.speech)
            'pronunciation': 'rejected fixture, replacement and review pending',
        },
    ],
  };
}

/// No preferences, device services or learner records.
Row inventory([String? selected]) {
  final registry = course;
  if (selected != null && !registry.chapters.containsKey(selected)) {
    throw FormatException('Unknown chapter $selected');
  }
  StudyCatalog.validate(alphabet, entries);
  AudioCatalog.validate(
    registry.chapters.values.expand((c) => c.audio.map((a) => a.clip)),
    registry.lessons,
  );
  if (reviewCards.length != alphabet.length + entries.length) {
    throw const FormatException('Incomplete review catalog');
  }
  return {
    'course': registry.id,
    'schema': registry.schema,
    'target': registry.target,
    'instructions': registry.languages,
    'worlds': [
      for (final w in registry.worlds)
        if (selected == null || w.chapters.any((c) => c.id == selected))
          {
            'id': w.id,
            'level': w.level.name,
            'planned': w.chapters.isEmpty,
            'plannedRegions': w.planned,
            'chapters': [
              for (final c in w.chapters)
                if (selected == null || selected == c.id) chapter(c),
            ],
          },
    ],
    'study': {
      'revision': StudyCatalog.revision,
      'status': StudyCatalog.review,
      'source': StudyCatalog.source,
      'review': pending,
      'letters': [
        for (final l in alphabet)
          {
            'id': l.id,
            'upper': l.upper,
            'lower': l.lower,
            'name': l.name,
            'latin': l.latin,
            'group': l.group.name,
            'example': l.example,
            'meaning': copy(l.meaning),
            'sound': copy(l.sound),
            'shape': copy(l.shape),
          },
      ],
      'entries': [
        for (final e in entries)
          {
            'id': e.id,
            'topic': e.topic.name,
            'bg': e.bg,
            'latin': e.latin,
            'meaning': copy(e.meaning),
            'use': copy(e.use),
          },
      ],
      'cards': [
        for (final c in reviewCards.values)
          {'target': c.id, 'question': exercise(c.round.exercise, c.revision)},
      ],
    },
  };
}

void main(List<String> args) {
  if (args.length > 1) {
    throw const FormatException('Expected an optional chapter ID');
  }
  final result = inventory(args.firstOrNull);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(result));
}
