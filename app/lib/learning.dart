// Pure Dart. Keys in learner responses are scoped to one exercise revision.
typedef Copy = (String, String);

extension Translation on Copy {
  String inLanguage(String locale) => locale == 'es' ? $2 : $1;
  bool get complete => $1.trim().isNotEmpty && $2.trim().isNotEmpty;
}

typedef Option = ({String id, Copy label});
typedef Objective = ({String id, Copy goal});

enum TaskKind { choice, match, order, write }

bool _id(String id) => RegExp(r'^[a-z][a-z0-9._-]{0,79}$').hasMatch(id);
const inputLimit = 80;
String normalize(
  String text, {
  bool foldCase = false,
  bool finalQuestion = false,
}) {
  var value = text
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll('и\u0306', 'й')
      .replaceAll('И\u0306', 'Й')
      .replaceAll('и\u0300', 'ѝ')
      .replaceAll('И\u0300', 'Ѝ');
  if (finalQuestion && value.endsWith('?')) {
    value = value.substring(0, value.length - 1).trimRight();
  }
  return foldCase ? value.toLowerCase() : value;
}

class Exercise {
  Exercise(
    this.id,
    this.kind, {
    required this.prompt,
    required this.hint,
    required this.why,
    required List<String> answer,
    List<Option> options = const [],
    List<String> stems = const [],
    this.context = '',
    this.foldCase = false,
    this.finalQuestion = false,
  }) : answer = List.unmodifiable(answer),
       options = List.unmodifiable(options),
       stems = List.unmodifiable(stems);
  final String id, context;
  final TaskKind kind;
  final Copy prompt, hint, why;
  final List<String> answer, stems;
  final List<Option> options;
  final bool foldCase, finalQuestion;
  String canonical(String text) =>
      normalize(text, foldCase: foldCase, finalQuestion: finalQuestion);
  String label(String key, String lang) =>
      options.firstWhere((o) => o.id == key).label.inLanguage(lang);
  int get size => switch (kind) {
    TaskKind.choice || TaskKind.write => 1,
    _ => options.length,
  };
  bool valid(List<String> input) {
    if (input.length > size) return false;
    if (kind == TaskKind.write) {
      return input.isEmpty || input.single.length <= inputLimit;
    }
    return input.toSet().length == input.length &&
        input.every((x) => options.any((o) => o.id == x));
  }

  bool ready(List<String> input) =>
      valid(input) &&
      input.length == size &&
      (kind != TaskKind.write || input.single.trim().isNotEmpty);
  bool correct(List<String> input) {
    if (!ready(input)) return false;
    if (kind == TaskKind.write) {
      return answer.any((x) => canonical(x) == canonical(input.single));
    }
    for (final (i, key) in answer.indexed) {
      if (kind == TaskKind.order) {
        if (label(input[i], 'en') != label(key, 'en')) return false;
      } else if (input[i] != key) {
        return false;
      }
    }
    return true;
  }

  String model(String lang) => switch (kind) {
    TaskKind.write => answer.first,
    TaskKind.match => [
      for (final (i, key) in answer.indexed)
        '${stems[i]} – ${label(key, lang)}',
    ].join('\n'),
    _ => answer.map((key) => label(key, lang)).join(' '),
  };
  void validate() {
    if (!_id(id) ||
        ![prompt, hint, why].every((c) => c.complete) ||
        answer.isEmpty) {
      throw FormatException('Missing ID, translation or answer for $id');
    }
    if (kind == TaskKind.write) {
      if (options.isNotEmpty ||
          stems.isNotEmpty ||
          answer.any(
            (a) =>
                a.length > inputLimit ||
                !RegExp(
                  r'^[а-ъьюяѝА-ЪЬЮЯЍ]+(?:,? [а-ъьюяѝА-ЪЬЮЯЍ]+)*$',
                ).hasMatch(canonical(a)),
          )) {
        throw FormatException('Invalid Bulgarian variants for $id');
      }
      return;
    }
    final keys = options.map((o) => o.id).toSet();
    if (keys.length < 2 ||
        keys.length != options.length ||
        options.any((o) => !_id(o.id) || !o.label.complete) ||
        !ready(answer)) {
      throw FormatException('Invalid options or answer IDs for $id');
    }
    if (kind == TaskKind.match) {
      if (stems.length != size ||
          stems.toSet().length != size ||
          stems.any((x) => x.trim().isEmpty)) {
        throw FormatException('Invalid matching pairs for $id');
      }
    } else if (stems.isNotEmpty) {
      throw FormatException('Unexpected pairs for $id');
    }
    if (kind == TaskKind.order) {
      if (options.any((o) => o.label.$1 != o.label.$2)) {
        throw FormatException('Order tokens must be target text for $id');
      }
    } else {
      for (final lang in ['en', 'es']) {
        if (options
                .map((o) => o.label.inLanguage(lang).trim())
                .toSet()
                .length !=
            options.length) {
          throw FormatException('Ambiguous $lang choices for $id');
        }
      }
    }
  }
}

typedef Location = ({String stop, LessonData lesson});

class LessonData {
  LessonData(
    this.id,
    this.revision,
    this.title,
    this.objective,
    List<Exercise> items, {
    List<String> requires = const [],
  }) : items = List.unmodifiable(items),
       requires = List.unmodifiable(requires);
  final String id;
  final int revision;
  final Copy title;
  final Objective objective;
  final List<Exercise> items;
  final List<String> requires;
  void validate() {
    if (!_id(id) ||
        revision < 1 ||
        !title.complete ||
        !_id(objective.id) ||
        !objective.goal.complete ||
        items.isEmpty ||
        items.map((e) => e.id).toSet().length != items.length) {
      throw FormatException(
        'Invalid objective, revision or exercise IDs for $id',
      );
    }
    for (final e in items) {
      e.validate();
    }
  }
}

class DraftPack {
  DraftPack(List<LessonData> entries) : lessons = List.unmodifiable(entries) {
    final known = <String>{};
    for (final lesson in lessons) {
      lesson.validate();
      if (!known.containsAll(lesson.requires) ||
          lesson.requires.toSet().length != lesson.requires.length ||
          !known.add(lesson.id)) {
        throw FormatException(
          'Duplicate or unordered prerequisite at ${lesson.id}',
        );
      }
    }
    if (known.isEmpty) throw const FormatException('Empty draft pack');
  }
  final List<LessonData> lessons;
  bool get publishable => false;
}

class Completion {
  Completion._(this.lesson);
  final LessonData lesson;
  String get id => lesson.id;
  int get revision => lesson.revision;
}

class Attempt {
  Attempt(this.lesson);
  final LessonData lesson;
  final _solved = <List<String>>[];
  List<String> _input = const [];
  List<String> get input => _input;
  int get index => _solved.length;
  bool get recap => index == lesson.items.length;
  Exercise get item => lesson.items[index];
  bool _checked = false, _finished = false;
  bool get checked => _checked;
  // Assistance and first checks close eligibility for this attempt, even on restart.
  final _closed = <String>{};
  bool get independent => !recap && !checked && !_closed.contains(item.id);
  void revealHint() {
    if (!recap) _closed.add(item.id);
  }

  bool get correct => !recap && checked && item.correct(input);
  void restart() {
    if (_finished) return;
    _solved.clear();
    _checked = false;
    _input = const [];
  }

  bool edit(List<String> value) {
    if (recap || checked || !item.valid(value)) return false;
    _input = List.unmodifiable(value);
    return true;
  }

  bool check() {
    if (recap || checked || !item.ready(input)) return false;
    _closed.add(item.id);
    _checked = true;
    return true;
  }

  bool retry() {
    if (!checked || correct) return false;
    _input = const [];
    _checked = false;
    return true;
  }

  bool advance() {
    if (!correct) return false;
    _solved.add(input);
    _input = const [];
    _checked = false;
    return true;
  }

  Completion? finish() {
    if (!recap || _finished) return null;
    _finished = true;
    return Completion._(lesson);
  }

  Map<String, Object?> toJson() => {
    'schema': 1,
    'lesson': lesson.id,
    'revision': lesson.revision,
    'item': recap ? null : item.id,
    'solved': [
      for (final (i, value) in _solved.indexed)
        {'id': lesson.items[i].id, 'answer': value},
    ],
    'input': input,
    'checked': checked,
    'evidence': {'version': 1, 'closed': _closed.toList()},
  };
  static Attempt? restore(LessonData lesson, Object? raw) {
    if (raw is! Map ||
        raw['schema'] != 1 ||
        raw['lesson'] != lesson.id ||
        raw['revision'] != lesson.revision ||
        !raw.containsKey('item')) {
      return null;
    }
    final prior = raw['solved'];
    if (prior is! List || prior.length > lesson.items.length) return null;
    final a = Attempt(lesson);
    bool load(Object? data) =>
        data is List &&
        data.length <= (a.recap ? 0 : a.item.size) &&
        data.every((x) => x is String) &&
        (a.recap || a.edit(data.cast<String>()));
    for (final row in prior) {
      if (row is! Map ||
          row['id'] != a.item.id ||
          !load(row['answer']) ||
          !a.check() ||
          !a.advance()) {
        return null;
      }
    }
    if (raw['item'] != (a.recap ? null : a.item.id) ||
        !load(raw['input']) ||
        raw['checked'] is! bool) {
      return null;
    }
    if (raw['checked'] == true && !a.check()) return null;
    final guard = raw['evidence'];
    if (!raw.containsKey('evidence')) {
      // Legacy saves cannot prove the current response was independent.
      if (!a.recap) a._closed.add(a.item.id);
    } else {
      final known = lesson.items.map((e) => e.id).toSet();
      final rows = guard is Map && guard['version'] == 1
          ? guard['closed']
          : null;
      if (rows is List &&
          rows.length <= known.length &&
          rows.every(known.contains) &&
          rows.toSet().length == rows.length &&
          rows.toSet().containsAll(a._closed)) {
        a._closed.addAll(rows.cast<String>());
      } else {
        a._closed.addAll(known);
      }
    }
    return a;
  }
}
