import 'map_graph.dart';

/// Compiled alongside the existing sample and translations on every target.
abstract final class DemoPack {
  static const manifest = {
    'id': 'zdrasti.demo',
    'schema': 1,
    'version': 1,
    'instructions': ['en', 'es'],
    'bundled': true,
    'content': [directionsContent],
  };

  static bool supports(Object? data, String language) {
    if (data is! Map) return false;
    return switch (data) {
      {
        'id': 'zdrasti.demo',
        'schema': 1,
        'version': 1,
        'bundled': true,
        'instructions': ['en', 'es'],
        'content': [directionsContent],
      } =>
        (language == 'en' || language == 'es') &&
            atlas.nodes[metroId]?.content == directionsContent,
      _ => false,
    };
  }
}
