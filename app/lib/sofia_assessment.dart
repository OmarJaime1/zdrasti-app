import 'assessment.dart';
import 'learning.dart';
import 'sofia_lessons.dart';
import 'authoring.dart';

// Original draft. Bump the form revision for any item or scoring change.
// Exercise requires a hint for guided use. This mode never renders one.
const _unused = ('Independent practice', 'Práctica independiente');
Question _q(LessonData l, Exercise e) =>
    (objective: l.objective.id, exercise: e);
final sofiaCheck = Assessment(
  id: 'sofia.independent',
  form: 'sofia.walk',
  revision: 1,
  title: ('Sofia · Independent practice', 'Sofía · Práctica independiente'),
  instructions: (
    'Ten questions. Submitting or skipping locks each answer. Corrections appear only after you finish. Pause with Back. Retake freely without XP or penalties.',
    'Diez preguntas. Al enviar u omitir una respuesta, queda bloqueada. Verás las correcciones al finalizar. Usa Atrás para pausar. Puedes repetir sin XP ni penalizaciones.',
  ),
  skills: const {
    'a1.sofia.greet': ('Greetings', 'Saludos'),
    'a1.sofia.where': (
      'Asking where a place is',
      'Preguntar dónde está un lugar',
    ),
    'a1.sofia.directions': ('Following directions', 'Seguir indicaciones'),
    'a1.sofia.transport': ('Public transport', 'Transporte público'),
    'a1.sofia.food': ('Ordering food and drinks', 'Pedir comida y bebida'),
  },
  target: 8,
  perObjective: 2,
  minimum: 1,
  prerequisites: regularStops.map((n) => n.lesson).toList(),
  questions: [
    _q(
      hello,
      choose(
        'counter',
        '',
        (
          'Greet a stranger at a ticket counter politely.',
          'Saluda con cortesía a un desconocido en la taquilla.',
        ),
        {'a': bg('Здрасти!'), 'b': bg('Здравейте!'), 'c': bg('Моля.')},
        'b',
        _unused,
        (
          'Здравейте is polite with a stranger. Здрасти is informal.',
          'Здравейте es cortés con desconocidos. Здрасти es informal.',
        ),
      ),
    ),
    _q(
      metro,
      Exercise(
        'station',
        TaskKind.write,
        prompt: (
          'Ask where the metro is in Bulgarian. You may add a polite opening.',
          'Pregunta en búlgaro dónde está el metro. Puedes empezar con una fórmula de cortesía.',
        ),
        hint: _unused,
        why: (
          'Къде е asks where one place is. Use a comma after Извинете.',
          'Къде е pregunta dónde está un lugar. Escribe una coma después de Извинете.',
        ),
        answer: ['Къде е метрото?', 'Извинете, къде е метрото?'],
        foldCase: true,
        finalQuestion: true,
      ),
    ),
    _q(
      park,
      choose(
        'crossing',
        'Наляво. Направо.',
        (
          'After the first turn, what comes next?',
          'Después del primer giro, ¿qué haces?',
        ),
        {
          'a': ('Turn right', 'Girar a la derecha'),
          'b': ('Turn left', 'Girar a la izquierda'),
          'c': ('Go straight', 'Seguir recto'),
        },
        'c',
        _unused,
        (
          'Наляво means left. The second instruction, направо, means straight ahead.',
          'Наляво significa a la izquierda. La segunda indicación, направо, significa todo recto.',
        ),
      ),
    ),
    _q(
      ticket,
      arrange(
        'fare',
        (
          'At the tram kiosk, ask for one ticket, please.',
          'En el quiosco del tranvía, pide un billete por favor.',
        ),
        {'a': 'билет,', 'b': 'моля.', 'c': 'Един'},
        ['c', 'a', 'b'],
        _unused,
        (
          'Билет is masculine, so use един. End the request with моля.',
          'Билет es masculino y lleva един. Termina la petición con моля.',
        ),
      ),
    ),
    _q(
      food,
      choose(
        'drink',
        '',
        (
          'Which request gets you water at the bakery?',
          '¿Con qué frase pides agua en la panadería?',
        ),
        {
          'a': bg('Вода, моля.'),
          'b': bg('Една баница, моля.'),
          'c': bg('Колко струва?'),
        },
        'a',
        _unused,
        (
          'Вода is water. Баница is a pastry and Колко струва? asks the price.',
          'Вода es agua. Баница es un pastel salado y Колко струва? pregunta el precio.',
        ),
      ),
    ),
    _q(
      hello,
      arrange(
        'introduce',
        (
          'Introduce yourself as Ana to a neighbor.',
          'Preséntate como Ana ante un vecino.',
        ),
        {'a': 'се', 'b': 'Казвам', 'c': 'Ана.'},
        ['b', 'a', 'c'],
        _unused,
        (
          'Казвам се means my name is. The name follows се.',
          'Казвам се significa me llamo. El nombre va después de се.',
        ),
      ),
    ),
    _q(
      metro,
      choose(
        'opening',
        '___, къде е метрото?',
        (
          'Which word means “Excuse me” when asking a passerby?',
          '¿Qué palabra significa «Disculpe» al preguntar a un peatón?',
        ),
        {'a': bg('Извинете'), 'b': bg('Здрасти'), 'c': bg('Тук')},
        'a',
        _unused,
        (
          'Извинете politely gets someone’s attention before a question.',
          'Извинете sirve para llamar la atención con cortesía antes de preguntar.',
        ),
      ),
    ),
    _q(
      park,
      Exercise(
        'turn',
        TaskKind.write,
        prompt: (
          'Write the Bulgarian direction word for “to the right” in Cyrillic, without punctuation.',
          'Escribe en cirílico la palabra búlgara para «a la derecha», sin puntuación.',
        ),
        hint: _unused,
        why: (
          'Надясно indicates a right turn. Use я after д.',
          'Надясно indica un giro a la derecha. Escribe я después de д.',
        ),
        answer: ['надясно'],
        foldCase: true,
      ),
    ),
    _q(
      ticket,
      pair(
        'signs',
        ['Спирка', 'Билет'],
        {'a': ('Ticket', 'Billete'), 'b': ('Stop', 'Parada')},
        ['b', 'a'],
        _unused,
        (
          'Спирка is the place to wait. Билет is the ticket you need for the ride.',
          'Спирка es el lugar donde esperas. Билет es el billete para viajar.',
        ),
      ),
    ),
    _q(
      food,
      arrange(
        'snack',
        (
          'Ask politely for one banitsa after your ride.',
          'Después del viaje, pide una banitsa con cortesía.',
        ),
        {'a': 'моля.', 'b': 'Една', 'c': 'баница,'},
        ['b', 'c', 'a'],
        _unused,
        (
          'Баница takes the feminine form една. Моля adds please.',
          'Баница lleva la forma femenina една. Моля añade por favor.',
        ),
      ),
    ),
  ],
);
