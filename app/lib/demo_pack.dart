import 'package:flutter/foundation.dart';
import 'learning.dart';
import 'map_graph.dart';
import 'sofia.dart';

abstract final class DemoPack {
  static const manifest = {
    'id': 'zdrasti.sofia',
    'schema': 1,
    'version': 1,
    'target': 'bg',
    'review': 'draft',
    'source': 'A1_SOFIA_CURRICULUM.md',
    'instructions': ['en', 'es'],
    'bundled': true,
    'content': sequence,
  };
  static DraftPack read(Object? data, String language) {
    if (data case {
      'id': 'zdrasti.sofia',
      'schema': 1,
      'version': 1,
      'target': 'bg',
      'review': 'draft',
      'source': 'A1_SOFIA_CURRICULUM.md',
      'instructions': ['en', 'es'],
      'bundled': true,
      'content': List ids,
    }) {
      if ((language == 'en' || language == 'es') && listEquals(ids, sequence)) {
        final pack = DraftPack(chapterLessons);
        validate(pack, atlas);
        return pack;
      }
    }
    throw const FormatException(
      'Unsupported Sofia content, review, version or locale',
    );
  }

  static void validate(DraftPack pack, MapGraph graph) {
    final route = graph
        .inRegion(Region.chapter)
        .where((n) => n.completable)
        .toList();
    if (route.length != sequence.length ||
        pack.lessons.length != route.length) {
      throw const FormatException('Incomplete Sofia route');
    }
    for (final (i, n) in route.indexed) {
      final l = pack.lessons[i];
      final required = i == 0
          ? <String>[]
          : i == 5
          ? sequence.take(5).toList()
          : [sequence[i - 1]];
      if (n.planned ||
          n.content != sequence[i] ||
          l.id != n.content ||
          l.revision != byContent[l.id]?.revision ||
          (n.kind == StopKind.guardian) != (i == 5) ||
          !listEquals(l.requires, required) ||
          !listEquals(
            n.requires.map((id) => graph.nodes[id]?.content).toList(),
            required,
          )) {
        throw FormatException('Invalid Sofia route at ${n.id}');
      }
    }
  }

  static bool supports(Object? data, String language) {
    try {
      read(data, language);
      return true;
    } on FormatException {
      return false;
    }
  }
}
