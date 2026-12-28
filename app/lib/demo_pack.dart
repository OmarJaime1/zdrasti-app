import 'learning.dart';
import 'map_graph.dart';

/// Adapted from the existing directions sample and the unreviewed Sofia brief.
abstract final class DemoPack {
  static const manifest = {
    'id': 'zdrasti.demo',
    'schema': 1,
    'version': 1,
    'target': 'bg',
    'review': 'draft',
    'source': 'A1_SOFIA_CURRICULUM.md',
    'instructions': ['en', 'es'],
    'bundled': true,
    'content': [directionsContent],
  };
  static final lesson = LessonData(
    directionsContent,
    2,
    ('At the metro', 'En el metro'),
    (
      id: 'a1.sofia.where',
      goal: (
        'Ask politely where the metro is.',
        'Pregunta con cortesía dónde está el metro.',
      ),
    ),
    [
      Exercise(
        'place',
        TaskKind.choice,
        context: 'Извинете, къде е метрото?',
        prompt: ('What is the speaker looking for?', '¿Qué busca la persona?'),
        hint: (
          'Look for “метрото” near the end.',
          'Fíjate en «метрото» al final.',
        ),
        why: (
          '“Извинете” is a polite opening. The question means “Excuse me, where is the metro?”',
          '«Извинете» es una forma cortés de empezar. La pregunta significa «Disculpe, ¿dónde está el metro?».',
        ),
        options: [
          (id: 'bakery', label: ('A bakery', 'Una panadería')),
          (id: 'metro', label: ('The metro', 'El metro')),
          (id: 'park', label: ('A park', 'Un parque')),
        ],
        answer: ['metro'],
      ),
      Exercise(
        'words',
        TaskKind.match,
        prompt: (
          'Pick the meaning of each highlighted word in turn.',
          'Elige el significado de cada palabra destacada por turno.',
        ),
        hint: ('“Къде” asks about a place.', '«Къде» pregunta por un lugar.'),
        why: (
          '“Къде” means “where”. In “метрото”, the ending -то adds “the”.',
          '«Къде» significa «dónde». En «метрото», la terminación -то añade el artículo «el».',
        ),
        stems: ['къде', 'метрото'],
        options: [
          (id: 'transport', label: ('the metro', 'el metro')),
          (id: 'where', label: ('where', 'dónde')),
        ],
        answer: ['where', 'transport'],
      ),
      Exercise(
        'build',
        TaskKind.order,
        prompt: (
          'Build “Excuse me, where is the metro?”',
          'Forma «Disculpe, ¿dónde está el metro?».',
        ),
        hint: (
          'Start politely with “Извинете,”.',
          'Empieza con «Извинете,» por cortesía.',
        ),
        why: (
          'Put “е” (is) after “къде” (where), before the place.',
          'Coloca «е» (está) después de «къде» (dónde), antes del lugar.',
        ),
        options: [
          (id: 'is', label: ('е', 'е')),
          (id: 'place', label: ('метрото?', 'метрото?')),
          (id: 'excuse', label: ('Извинете,', 'Извинете,')),
          (id: 'where', label: ('къде', 'къде')),
        ],
        answer: ['excuse', 'where', 'is', 'place'],
      ),
      Exercise(
        'write',
        TaskKind.write,
        prompt: (
          'Type “Where is the metro?” in Bulgarian. You may include the opening “Excuse me”.',
          'Escribe «¿Dónde está el metro?» en búlgaro. Puedes empezar con «Disculpe».',
        ),
        hint: (
          'Use Cyrillic. “Къде” has ъ after к. If you add “Извинете”, follow it with a comma.',
          'Usa el alfabeto cirílico. «Къде» lleva ъ después de к. Si añades «Извинете», escribe una coma después.',
        ),
        why: (
          'Use “Къде е” to ask where one place is. The polite opening “Извинете,” is optional here.',
          'Usa «Къде е» para preguntar dónde está un lugar. Aquí puedes añadir «Извинете,» al principio.',
        ),
        foldCase: true,
        finalQuestion: true,
        answer: ['Къде е метрото?', 'Извинете, къде е метрото?'],
      ),
    ],
  );

  static DraftPack read(Object? data, String language) {
    if (data case {
      'id': 'zdrasti.demo',
      'schema': 1,
      'version': 1,
      'target': 'bg',
      'review': 'draft',
      'source': 'A1_SOFIA_CURRICULUM.md',
      'instructions': ['en', 'es'],
      'bundled': true,
      'content': [directionsContent],
    }) {
      if ((language == 'en' || language == 'es') &&
          atlas.nodes[metroId]?.content == lesson.id) {
        return DraftPack([lesson]);
      }
    }
    throw const FormatException(
      'Unsupported demo version, language, review status or content reference',
    );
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
