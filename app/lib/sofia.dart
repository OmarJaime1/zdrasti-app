import 'learning.dart';

// Original internal draft based on A1_SOFIA_CURRICULUM.md and the LRN-001 metro fixture.
// Bump the relevant revision for any change to an exercise or its answer keys.
const helloContent = 'sofia.practice.hello',
    whereContent = 'sofia.practice.where',
    parkContent = 'sofia.practice.park',
    ticketContent = 'sofia.practice.ticket',
    foodContent = 'sofia.practice.food',
    challengeContent = 'sofia.practice.guardian';
const sequence = [
  helloContent,
  whereContent,
  parkContent,
  ticketContent,
  foodContent,
  challengeContent,
];

Copy bg(String word) => (word, word);
Exercise choose(
  String id,
  String context,
  Copy prompt,
  Map<String, Copy> choices,
  String key,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.choice,
  context: context,
  prompt: prompt,
  hint: hint,
  why: why,
  options: [
    for (final option in choices.entries) (id: option.key, label: option.value),
  ],
  answer: [key],
);

Exercise arrange(
  String id,
  Copy prompt,
  Map<String, String> words,
  List<String> answer,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.order,
  prompt: prompt,
  options: [
    for (final word in words.entries) (id: word.key, label: bg(word.value)),
  ],
  answer: answer,
  hint: hint,
  why: why,
);

Exercise writeWord(
  String id,
  Copy prompt,
  String answer,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.write,
  prompt: prompt,
  hint: hint,
  why: why,
  foldCase: true,
  answer: [answer],
);

Exercise pair(
  String id,
  List<String> stems,
  Map<String, Copy> meanings,
  List<String> answer,
  Copy hint,
  Copy why,
) => Exercise(
  id,
  TaskKind.match,
  prompt: (
    'Pick the meaning of each highlighted word in turn.',
    'Elige el significado de cada palabra destacada por turno.',
  ),
  stems: stems,
  options: [for (final m in meanings.entries) (id: m.key, label: m.value)],
  answer: answer,
  hint: hint,
  why: why,
);

final hello = LessonData(
  helloContent,
  1,
  ('New neighbors', 'Nuevos vecinos'),
  (
    id: 'a1.sofia.greet',
    goal: (
      'Meet a neighbor as Mira. Здравейте is polite. Здрасти is for friends. Казвам се means my name is.',
      'Conoce a un vecino como Mira. Здравейте es cortés. Здрасти es para amigos. Казвам се significa me llamo.',
    ),
  ),
  [
    choose(
      'neighbor',
      'Здравейте! Казвам се Мира.',
      ('Who is introducing herself?', '¿Quién se presenta?'),
      {'mira': bg('Мира'), 'ana': bg('Ана')},
      'mira',
      ('Look after се.', 'Mira después de се.'),
      (
        'Мира is Mira. Cyrillic р sounds like r.',
        'Мира es Mira. La р cirílica suena como r.',
      ),
    ),
    pair(
      'register',
      ['Здравейте', 'Здрасти'],
      {
        'friend': ('Hi, to a friend', 'Hola, entre amigos'),
        'formal': ('Hello, politely', 'Hola, con cortesía'),
      },
      ['formal', 'friend'],
      (
        'The longer form works for a group too.',
        'La forma larga también sirve para un grupo.',
      ),
      (
        'Use Здравейте with a stranger. Keep Здрасти for informal settings.',
        'Usa Здравейте con desconocidos. Reserva Здрасти para situaciones informales.',
      ),
    ),
    arrange(
      'name',
      ('Introduce yourself as Mira.', 'Preséntate como Mira.'),
      {'name': 'Мира.', 'self': 'се', 'call': 'Казвам'},
      ['call', 'self', 'name'],
      ('Keep Казвам се together.', 'Mantén juntas las palabras Казвам се.'),
      ('Put the name after Казвам се.', 'El nombre va después de Казвам се.'),
    ),
    choose(
      'friend',
      'Ана',
      (
        'Ana is a close friend. Which greeting is informal?',
        'Ana es una amiga cercana. ¿Qué saludo es informal?',
      ),
      {'polite': bg('Здравейте!'), 'casual': bg('Здрасти!')},
      'casual',
      ('Think of a short hi.', 'Piensa en un saludo corto.'),
      (
        'Здрасти is a friendly greeting between people who know each other.',
        'Здрасти es un saludo informal entre conocidos.',
      ),
    ),
  ],
);
final metro = LessonData(
  whereContent,
  1,
  ('At the metro', 'En el metro'),
  (
    id: 'a1.sofia.where',
    goal: (
      'At a station, open politely with Извинете (excuse me). Къде е means where is. Look for метро (metro).',
      'En la estación, empieza con Извинете (disculpe). Къде е significa dónde está. Busca метро (metro).',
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
  requires: [helloContent],
);
final park = LessonData(
  parkContent,
  1,
  ('Through the park', 'Por el parque'),
  (
    id: 'a1.sofia.directions',
    goal: (
      'Follow the park signs. Наляво means left, надясно means right and направо means straight ahead. Тук means here.',
      'Sigue las señales del parque. Наляво significa a la izquierda, надясно a la derecha y направо todo recto. Тук significa aquí.',
    ),
  ),
  [
    choose(
      'fork',
      'Надясно',
      ('Which way at the fork?', '¿Por dónde sigues en la bifurcación?'),
      {
        'left': ('Left', 'Izquierda'),
        'right': ('Right', 'Derecha'),
        'ahead': ('Straight ahead', 'Todo recto'),
      },
      'right',
      ('Look for дясно.', 'Busca дясно.'),
      (
        'Надясно points right. The letter я appears after д.',
        'Надясно indica la derecha. La letra я va después de д.',
      ),
    ),
    pair(
      'signs',
      ['наляво', 'направо', 'тук'],
      {
        'here': ('here', 'aquí'),
        'left': ('left', 'izquierda'),
        'ahead': ('straight ahead', 'todo recto'),
      },
      ['left', 'ahead', 'here'],
      ('Ляво indicates the left side.', 'Ляво indica el lado izquierdo.'),
      (
        'Направо keeps you on the same path. Тук marks this spot.',
        'Направо indica seguir por el mismo camino. Тук señala este lugar.',
      ),
    ),
    writeWord(
      'left',
      (
        'Type the Bulgarian direction for “to the left”.',
        'Escribe en búlgaro la indicación «a la izquierda».',
      ),
      'наляво',
      ('Join на and ляво.', 'Une на y ляво.'),
      ('Use я after л in наляво.', 'En наляво escribe я después de л.'),
    ),
    choose(
      'path',
      'Направо. Наляво.',
      (
        'What do you do after going straight?',
        '¿Qué haces después de seguir recto?',
      ),
      {
        'right': ('Turn right', 'Girar a la derecha'),
        'left': ('Turn left', 'Girar a la izquierda'),
      },
      'left',
      ('Read the second sign.', 'Lee la segunda señal.'),
      (
        'Наляво is the second instruction, so turn left.',
        'Наляво es la segunda indicación, así que gira a la izquierda.',
      ),
    ),
  ],
  requires: [whereContent],
);

final ticket = LessonData(
  ticketContent,
  1,
  ('At the tram stop', 'En la parada del tranvía'),
  (
    id: 'a1.sofia.transport',
    goal: (
      'Look for спирка (stop). Ask for a ticket with Един билет, моля. This means one ticket, please.',
      'Busca спирка (parada). Pide un billete con Един билет, моля. Significa un billete, por favor.',
    ),
  ),
  [
    choose(
      'stop',
      'Спирка',
      ('What have you found?', '¿Qué has encontrado?'),
      {'stop': ('A stop', 'Una parada'), 'ticket': ('A ticket', 'Un billete')},
      'stop',
      ('The first letter С sounds like s.', 'La primera letra С suena como s.'),
      (
        'Спирка names the place where you wait.',
        'Спирка nombra el lugar donde esperas.',
      ),
    ),
    pair(
      'counter',
      ['билет', 'моля'],
      {'please': ('please', 'por favor'), 'ticket': ('ticket', 'billete')},
      ['ticket', 'please'],
      ('Б sounds like b.', 'Б suena como b.'),
      (
        'Билет is what you want. Моля makes the request polite.',
        'Билет es lo que pides. Моля expresa cortesía.',
      ),
    ),
    arrange(
      'request',
      ('Ask for one ticket, please.', 'Pide un billete, por favor.'),
      {'please': 'моля.', 'one': 'Един', 'ticket': 'билет,'},
      ['one', 'ticket', 'please'],
      ('Start with Един.', 'Empieza por Един.'),
      (
        'Use един with the masculine noun билет. End with моля.',
        'Usa един con el sustantivo masculino билет. Termina con моля.',
      ),
    ),
    writeWord(
      'machine',
      (
        'A machine asks which item you want. Type the word for ticket.',
        'Una máquina te pregunta qué quieres. Escribe la palabra para billete.',
      ),
      'билет',
      ('Start with би.', 'Empieza por би.'),
      (
        'Билет is the single item. Спирка is the stop.',
        'Билет es el billete. Спирка es la parada.',
      ),
    ),
  ],
  requires: [parkContent],
);
final food = LessonData(
  foodContent,
  1,
  ('Bakery break', 'Pausa en la panadería'),
  (
    id: 'a1.sofia.food',
    goal: (
      'Order a pastry with Една баница, моля. Ask for water with Вода, моля. Колко струва? asks how much it costs.',
      'Pide un pastel salado con Една баница, моля. Pide agua con Вода, моля. Колко струва? pregunta cuánto cuesta.',
    ),
  ),
  [
    choose(
      'drink',
      'Вода, моля.',
      ('What drink is requested?', '¿Qué bebida se pide?'),
      {'milk': ('Milk', 'Leche'), 'water': ('Water', 'Agua')},
      'water',
      ('Cyrillic В sounds like v.', 'La В cirílica corresponde al sonido v.'),
      (
        'Вода means water. Моля adds please.',
        'Вода significa agua. Моля añade por favor.',
      ),
    ),
    pair(
      'menu',
      ['баница', 'Колко струва?'],
      {
        'price': ('How much is it?', '¿Cuánto cuesta?'),
        'food': ('banitsa pastry', 'pastel de banitsa'),
      },
      ['food', 'price'],
      ('Look for the question mark.', 'Busca el signo de interrogación.'),
      (
        'Баница names the pastry. Ask Колко струва? about its price.',
        'Баница nombra el pastel. Pregunta Колко струва? para saber su precio.',
      ),
    ),
    arrange(
      'pastry',
      ('Order one banitsa, please.', 'Pide una banitsa, por favor.'),
      {'item': 'баница,', 'please': 'моля.', 'one': 'Една'},
      ['one', 'item', 'please'],
      ('Start with Една.', 'Empieza por Една.'),
      (
        'Use една with feminine баница, just as един goes with masculine билет.',
        'Usa една con el femenino баница y един con el masculino билет.',
      ),
    ),
    choose(
      'cost',
      'Една баница, моля.',
      (
        'You also want to know the price. What do you ask?',
        'También quieres saber el precio. ¿Qué preguntas?',
      ),
      {'price': bg('Колко струва?'), 'place': bg('Къде е метрото?')},
      'price',
      ('Колко asks how much.', 'Колко pregunta cuánto.'),
      (
        'Колко струва? asks about cost. Къде asks about location.',
        'Колко струва? pregunta el precio. Къде pregunta por el lugar.',
      ),
    ),
  ],
  requires: [ticketContent],
);

final guardian = LessonData(
  challengeContent,
  1,
  ('Sofia guardian', 'Guardián de Sofía'),
  (
    id: 'a1.sofia.guardian',
    goal: (
      'Help Ana cross Sofia for a snack. Guided draft practice only. No score or certification.',
      'Ayuda a Ana a cruzar Sofía para merendar. Práctica guiada en borrador, sin nota ni certificación.',
    ),
  ),
  [
    choose(
      'meet',
      'Казвам се Ана.',
      (
        'Ana meets a stranger. Add a polite greeting first.',
        'Ana conoce a una persona desconocida. Añade primero un saludo cortés.',
      ),
      {
        'friend': bg('Здрасти!'),
        'polite': bg('Здравейте!'),
        'request': bg('Моля.'),
      },
      'polite',
      ('Use the longer greeting.', 'Usa el saludo más largo.'),
      (
        'Здравейте is polite with someone new.',
        'Здравейте es cortés con alguien que acabas de conocer.',
      ),
    ),
    arrange(
      'station',
      (
        'Ask where the metro is without an opening greeting.',
        'Pregunta dónde está el metro sin saludo inicial.',
      ),
      {'place': 'метрото?', 'where': 'Къде', 'is': 'е'},
      ['where', 'is', 'place'],
      (
        'Start with the question word.',
        'Empieza por la palabra interrogativa.',
      ),
      ('Къде е comes before the place.', 'Къде е va antes del lugar.'),
    ),
    choose(
      'turn',
      'Наляво. Надясно.',
      (
        'After the first turn, where does Ana turn next?',
        'Tras el primer giro, ¿hacia dónde gira Ana?',
      ),
      {
        'ahead': ('Straight ahead', 'Todo recto'),
        'left': ('Left', 'Izquierda'),
        'right': ('Right', 'Derecha'),
      },
      'right',
      ('Check the last word.', 'Mira la última palabra.'),
      (
        'Надясно is right. Наляво was the first turn.',
        'Надясно indica la derecha. Наляво era el primer giro.',
      ),
    ),
    choose(
      'ride',
      'Спирка',
      (
        'Ana needs one ticket. Choose her request.',
        'Ana necesita un billete. Elige su petición.',
      ),
      {
        'ride': bg('Един билет, моля.'),
        'drink': bg('Вода, моля.'),
        'snack': bg('Една баница, моля.'),
      },
      'ride',
      ('Find билет.', 'Busca билет.'),
      (
        'Един билет is one ticket. Моля keeps it polite.',
        'Един билет es un billete. Моля expresa cortesía.',
      ),
    ),
    arrange(
      'snack',
      (
        'Ana has her pastry. Ask for water, please.',
        'Ana ya tiene su banitsa. Pide agua, por favor.',
      ),
      {'please': 'моля.', 'water': 'Вода,'},
      ['water', 'please'],
      ('Put the drink first.', 'Pon primero la bebida.'),
      (
        'Вода, моля. is a short polite request for water.',
        'Вода, моля. es una petición breve y cortés de agua.',
      ),
    ),
  ],
  requires: sequence.take(5).toList(),
);
final chapterLessons = List<LessonData>.unmodifiable([
  hello,
  metro,
  park,
  ticket,
  food,
  guardian,
]);
final byContent = Map<String, LessonData>.unmodifiable({
  for (final lesson in chapterLessons) lesson.id: lesson,
});
