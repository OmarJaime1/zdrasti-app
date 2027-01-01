import 'course.dart';
import 'learning.dart';
import 'study_catalog.dart';
import 'study_practice.dart';

enum ReviewGroup { letters, words }

enum Batch { due, fresh, early }

class ReviewCard {
  ReviewCard._(this.id, this.label, this.group, this.round);
  final String id, label;
  final ReviewGroup group;
  final Round round;
  int get revision => round.revision;
}

Map<String, ReviewCard> _catalog() {
  StudyCatalog.validate(alphabet, entries);
  final cards = <String, ReviewCard>{};
  for (final c in [
    for (final l in alphabet)
      ReviewCard._(l.id, l.upper, ReviewGroup.letters, spot(l)),
    for (final e in entries)
      ReviewCard._(e.id, e.bg, ReviewGroup.words, recall(e)),
  ]) {
    final round = c.round;
    round.exercise.validate();
    if (cards.containsKey(c.id) ||
        round.targets.single != c.id ||
        round.exercise.answer.single != c.id ||
        c.revision != StudyCatalog.revision) {
      throw StateError('Invalid review mapping: ${c.id}');
    }
    cards[c.id] = c;
  }
  return Map.unmodifiable(cards);
}

final reviewCards = _catalog();

class Schedule {
  static const intervals = [
    Duration(minutes: 10),
    Duration(days: 1),
    Duration(days: 3),
    Duration(days: 7),
    Duration(days: 14),
    Duration(days: 30),
  ];
  Schedule._(this.stage, this.last) : due = last.add(intervals[stage]);
  final int stage;
  final DateTime last, due;
  bool get correct => stage != 0;
  bool ready(DateTime now) => !now.isBefore(due);

  Map<String, Object> encode(ReviewCard card) => {
    'revision': card.revision,
    'stage': stage,
    'last': last.millisecondsSinceEpoch,
    'due': due.millisecondsSinceEpoch,
    'correct': correct,
  };
  static Schedule? decode(ReviewCard card, Object? value) {
    if (value is! Map || value['revision'] != card.revision) return null;
    final stage = value['stage'], last = value['last'];
    if (stage is! int ||
        stage < 0 ||
        stage >= intervals.length ||
        last is! int ||
        last < 0 ||
        last > 253399622399999 ||
        value['due'] is! int) {
      return null;
    }
    final row = Schedule._(
      stage,
      DateTime.fromMillisecondsSinceEpoch(last, isUtc: true),
    );
    return value['due'] == row.due.millisecondsSinceEpoch &&
            value['correct'] == row.correct
        ? row
        : null;
  }
}

/// A question owns this token until the learner moves on, including retries.
class Observation {
  Observation(this.round);
  final Round round;
  bool _used = false;
  bool _changed = false;
  bool get changed => _changed;
  bool get used => _used;
}

class Revision {
  Revision({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final DateTime Function() _clock;
  DateTime get now => DateTime.fromMillisecondsSinceEpoch(
    _clock().millisecondsSinceEpoch,
    isUtc: true,
  );
  final _rows = <String, Schedule>{};
  Schedule? operator [](String id) => _rows[id];

  /// Returns true only for the first valid check. No unchecked or retry evidence.
  bool observe(Observation token, List<String> input, {bool skip = false}) {
    final round = token.round, e = round.exercise;
    if (token.used ||
        (skip
            ? input.isNotEmpty || round.targets.length != 1
            : !e.ready(input))) {
      return false;
    }
    final ids = round.targets;
    if (ids.length != e.answer.length || ids.toSet().length != ids.length) {
      return false;
    }
    for (final (i, id) in ids.indexed) {
      final card = reviewCards[id];
      if (card == null ||
          card.revision != round.revision ||
          e.answer[i] != id ||
          (round.entry != null
              ? card.round.entry != round.entry
              : card.round.letters.single != round.letters[i])) {
        return false;
      }
    }
    token._used = true;
    final time = now;
    for (final (i, id) in ids.indexed) {
      if (_record(id, !skip && input[i] == id, time)) token._changed = true;
    }
    return true;
  }

  /// The UI cannot choose the target card or supply a success flag.
  bool checkGuided(Attempt attempt) {
    final link = attempt.independent
        ? course.linkFor(attempt.lesson, attempt.item)
        : null;
    if (!attempt.check()) return false;
    if (link != null) _record(link.entry, attempt.correct, now);
    return true;
  }

  bool _record(String id, bool success, DateTime time) {
    final old = _rows[id];
    if (success && old != null && !old.ready(time)) return false;
    _rows[id] = Schedule._(
      success
          ? ((old?.stage ?? 0) + 1).clamp(1, Schedule.intervals.length - 1)
          : 0,
      time,
    );
    return true;
  }

  ReviewPlan plan([ReviewGroup? group]) {
    final time = now;
    final plan = ReviewPlan._();
    for (final card in reviewCards.values) {
      if (group != null && card.group != group) continue;
      final row = _rows[card.id];
      if (row == null) {
        plan.fresh.add(card);
        continue;
      }
      if (!row.correct) plan.difficult++;
      (row.ready(time) ? plan.due : plan.early).add(card);
    }
    int compare(ReviewCard a, ReviewCard b) {
      final x = _rows[a.id]!, y = _rows[b.id]!;
      final stage = x.stage.compareTo(y.stage), due = x.due.compareTo(y.due);
      return stage != 0
          ? stage
          : due != 0
          ? due
          : a.id.compareTo(b.id);
    }

    // Mix starter sessions without changing the order within each inventory.
    final letters = plan.fresh
        .where((c) => c.group == ReviewGroup.letters)
        .toList();
    final words = plan.fresh
        .where((c) => c.group == ReviewGroup.words)
        .toList();
    plan.fresh.clear();
    for (var i = 0; i < letters.length || i < words.length; i++) {
      if (i < letters.length) plan.fresh.add(letters[i]);
      if (i < words.length) plan.fresh.add(words[i]);
    }
    plan.due.sort(compare);
    plan.early.sort((a, b) {
      final order = _rows[a.id]!.due.compareTo(_rows[b.id]!.due);
      return order != 0 ? order : compare(a, b);
    });
    if (plan.early.isNotEmpty) plan.next = _rows[plan.early.first.id]!.due;
    return plan;
  }

  Map<String, Object> toJson() => {
    'schema': 1,
    'policy': 1,
    'rows': {
      for (final r in _rows.entries) r.key: r.value.encode(reviewCards[r.key]!),
    },
  };
  void restore(Object? raw) {
    if (raw is! Map || raw['schema'] != 1 || raw['policy'] != 1) return;
    final rows = raw['rows'];
    if (rows is! Map) return;
    for (final card in reviewCards.values) {
      final row = Schedule.decode(card, rows[card.id]);
      if (row != null) _rows[card.id] = row;
    }
  }
}

class ReviewPlan {
  ReviewPlan._();
  final due = <ReviewCard>[], fresh = <ReviewCard>[], early = <ReviewCard>[];
  int difficult = 0;
  DateTime? next;
  List<Round> session(Batch batch) {
    final cards = switch (batch) {
      Batch.due => due,
      Batch.early => early,
      Batch.fresh => fresh,
    };
    return List.unmodifiable(cards.take(10).map((c) => c.round));
  }
}
