import 'package:flutter/foundation.dart';
import 'learning.dart';
import 'map_graph.dart';
import 'sofia.dart';
import 'course.dart';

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
        final pack = sofiaChapter.pack;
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
    if (!identical(graph.registry, course) ||
        !listEquals(pack.lessons, sofiaChapter.pack.lessons) ||
        !listEquals(
          route.map((n) => n.id).toList(),
          sofiaChapter.route.map((n) => n.stop).toList(),
        ) ||
        !listEquals(pack.lessons.map((l) => l.id).toList(), sequence)) {
      throw const FormatException('Incompatible chapter route');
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
