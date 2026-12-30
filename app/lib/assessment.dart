import 'learning.dart';

typedef Question = ({String objective, Exercise exercise});

/// Only internal drafts are supported. Each question has one point.
class Assessment {
  Assessment({
    required this.id,
    required this.form,
    required this.revision,
    required this.title,
    required this.instructions,
    required this.target,
    required this.perObjective,
    required this.minimum,
    required List<LessonData> prerequisites,
    required List<Question> questions,
    required Map<String, Copy> skills,
  }) : skills = Map.unmodifiable(skills),
       lessons = List.unmodifiable(prerequisites),
       items = List.unmodifiable(questions) {
    DraftPack(lessons);
    final ids = <String>{};
    final objectives = lessons.map((l) => l.objective.id).toSet();
    if ([
          id,
          form,
        ].any((s) => !RegExp(r'^[a-z][a-z0-9._-]{0,79}$').hasMatch(s)) ||
        revision < 1 ||
        !title.complete ||
        !instructions.complete ||
        objectives.length != lessons.length ||
        skills.length != objectives.length ||
        objectives.any((o) => skills[o]?.complete != true) ||
        perObjective < 1 ||
        minimum < 1 ||
        minimum > perObjective ||
        items.length != lessons.length * perObjective ||
        target < 1 ||
        target > items.length ||
        objectives.any(
          (o) => items.where((q) => q.objective == o).length != perObjective,
        )) {
      throw const FormatException('Invalid form or objective coverage');
    }
    for (final q in items) {
      final e = q.exercise;
      e.validate();
      if (!ids.add(e.id) ||
          !objectives.contains(q.objective) ||
          (e.kind == TaskKind.write &&
              e.answer.map(e.canonical).toSet().length != e.answer.length)) {
        throw FormatException('Invalid assessment item ${e.id}');
      }
    }
  }
  final String id, form;
  final Copy title, instructions;
  final int revision, target, perObjective, minimum;
  final Map<String, Copy> skills;
  final List<LessonData> lessons;
  final List<Question> items;
  bool get publishable => false;
  String get review => 'draft';
}

class AssessmentAttempt {
  AssessmentAttempt(this.definition);
  final Assessment definition;
  final _rows = <List<String>?>[];
  List<String> _input = const [];
  List<String> get input => _input;
  int get index => _rows.length;
  int get skipped => _rows.where((r) => r == null).length;
  bool get recap => index == definition.items.length;
  Exercise get item => definition.items[index].exercise;
  bool _finished = false;
  bool edit(List<String> value) {
    if (recap || !item.valid(value)) return false;
    _input = List.unmodifiable(value);
    return true;
  }

  // Lock and advance in one operation. Null is an explicit skip.
  bool submit({bool skip = false}) {
    if (recap || (!skip && !item.ready(input))) return false;
    _rows.add(skip ? null : input);
    _input = const [];
    return true;
  }

  AssessmentResult? finish() {
    if (!recap || _finished) return null;
    _finished = true;
    return AssessmentResult._(definition, List.unmodifiable(_rows));
  }

  Map<String, Object?> toJson() => _snapshot(definition, _rows, input, false);
  static AssessmentAttempt? restore(Assessment d, Object? raw) =>
      _read(d, raw, false);
}

class AssessmentResult {
  AssessmentResult._(this.definition, this.responses);
  final Assessment definition;
  final List<List<String>?> responses;
  bool correct(int i) =>
      definition.items[i].exercise.correct(responses[i] ?? const []);
  int count([String? objective]) => definition.items.indexed
      .where(
        (pair) =>
            (objective == null || pair.$2.objective == objective) &&
            correct(pair.$1),
      )
      .length;
  bool get reached =>
      count() >= definition.target &&
      definition.lessons.every(
        (l) => count(l.objective.id) >= definition.minimum,
      );
  Iterable<LessonData> get recommendations => definition.lessons.where(
    (l) => count(l.objective.id) < definition.perObjective,
  );
  Map<String, Object?> toJson() =>
      _snapshot(definition, responses, const [], true);
  static AssessmentResult? restore(Assessment d, Object? raw) =>
      _read(d, raw, true)?.finish();
}

Map<String, Object?> _snapshot(
  Assessment d,
  List<List<String>?> rows,
  List<String> input,
  bool finished,
) => {
  'schema': 1,
  'assessment': d.id,
  'form': d.form,
  'revision': d.revision,
  'finished': finished,
  'rows': [
    for (final (i, row) in rows.indexed)
      {
        'id': d.items[i].exercise.id,
        if (row == null) 'skip': true else 'answer': row,
      },
  ],
  'current': rows.length == d.items.length
      ? null
      : d.items[rows.length].exercise.id,
  'input': input,
};

AssessmentAttempt? _read(Assessment d, Object? raw, bool finished) {
  if (raw is! Map ||
      raw['schema'] != 1 ||
      raw['assessment'] != d.id ||
      raw['form'] != d.form ||
      raw['revision'] != d.revision ||
      raw['finished'] != finished ||
      !raw.containsKey('current')) {
    return null;
  }
  final rows = raw['rows'];
  if (rows is! List || rows.length > d.items.length) return null;
  final a = AssessmentAttempt(d);
  bool load(Object? v) =>
      v is List &&
      v.length <= (a.recap ? 0 : a.item.size) &&
      v.every((x) => x is String && x.length <= inputLimit) &&
      (a.recap || a.edit(v.cast<String>()));
  for (final row in rows) {
    if (row is! Map || row['id'] != a.item.id) return null;
    if (row.containsKey('skip')) {
      if (row['skip'] != true ||
          row.containsKey('answer') ||
          !a.submit(skip: true)) {
        return null;
      }
    } else if (!load(row['answer']) || !a.submit()) {
      return null;
    }
  }
  if (raw['current'] != (a.recap ? null : a.item.id) ||
      !load(raw['input']) ||
      (finished && !a.recap)) {
    return null;
  }
  return a;
}
