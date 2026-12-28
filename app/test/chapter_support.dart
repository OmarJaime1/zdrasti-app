import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/sofia.dart';

Completion finishData(LessonData l) {
  final attempt = Attempt(l);
  for (final e in l.items) {
    attempt.edit(e.kind == TaskKind.write ? [e.answer.first] : e.answer);
    attempt.check();
    attempt.advance();
  }
  return attempt.finish()!;
}

MapProgress through(int count) {
  var p = const MapProgress();
  for (final l in chapterLessons.take(count)) {
    p = p.complete(finishData(l));
  }
  return p;
}
