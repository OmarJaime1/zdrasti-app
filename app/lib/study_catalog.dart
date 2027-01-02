import 'learning.dart';

enum LetterGroup { familiar, lookalikes, discoveries }

enum Topic { greetings, places, transport, food, polite, numbers, shopping }

class Letter {
  const Letter(
    this.upper,
    this.name,
    this.latin,
    this.example,
    this.meaning,
    this.sound,
  );
  final String upper, name, latin, example;
  final Copy meaning, sound;
  String get lower => upper.toLowerCase();
  String get id => 'letter.${upper.codeUnitAt(0).toRadixString(16)}';
  LetterGroup get group => 'АКМОТ'.contains(upper)
      ? LetterGroup.familiar
      : 'ВНРСУХ'.contains(upper)
      ? LetterGroup.lookalikes
      : LetterGroup.discoveries;
  Copy get shape => switch (lower) {
    'т' => (
      'Some Bulgarian forms look like Latin m. This is still т. Cyrillic м is a different letter.',
      'Algunas formas búlgaras parecen una m latina. Sigue siendo т. La м cirílica es otra letra.',
    ),
    'и' => (
      'A rounded и can resemble Latin u. Look for the rising stroke in upright print.',
      'Una и redondeada puede parecer una u latina. Busca la diagonal ascendente en letra de imprenta.',
    ),
    'п' => (
      'A curved top can make п look like Latin n. In upright print look for a flat roof.',
      'Un arco puede hacer que п parezca una n latina. En letra de imprenta busca un techo plano.',
    ),
    _ => (
      'Compare both cases. Shape and stroke endings vary with the typeface.',
      'Compara ambas formas. El dibujo y los remates varían según la tipografía.',
    ),
  };
}

class StudyEntry {
  const StudyEntry(this.id, this.topic, this.bg, this.meaning, this.use);
  final String id, bg;
  final Topic topic;
  final Copy meaning, use;
  String get latin => transliterate(bg);
}

// STD-001 internal draft, article 4 table and original explanations.
// IDs use the uppercase Unicode scalar, independent of display order.
const alphabet = [
  Letter(
    'А',
    'а',
    'a',
    'автобус',
    ('bus', 'autobús'),
    (
      'Open your mouth for a short, steady vowel. Think of the a in father without stretching it.',
      'Abre la boca como para la a de casa, sin alargarla.',
    ),
  ),
  Letter(
    'Б',
    'бъ',
    'b',
    'билет',
    ('ticket', 'billete'),
    (
      'Close both lips as in bus. At the end of a word it can sound like p.',
      'Junta los labios como en la b de un barco. Al final puede sonar como p.',
    ),
  ),
  Letter(
    'В',
    'въ',
    'v',
    'вода',
    ('water', 'agua'),
    (
      'Looks like Latin B. Touch your lower lip to your upper teeth and use your voice, as in van.',
      'Parece una B latina. Apoya los dientes superiores en el labio inferior y haz vibrar la voz, como una f sonora.',
    ),
  ),
  Letter(
    'Г',
    'гъ',
    'g',
    'гара',
    ('station', 'estación'),
    (
      'Use the hard g of go, even before е.',
      'Como la g de gato, también delante de е.',
    ),
  ),
  Letter(
    'Д',
    'дъ',
    'd',
    'ден',
    ('day', 'día'),
    (
      'Use a clear d with your tongue near your upper teeth. At word end it can sound like t.',
      'Como la d de un día, con la lengua junto a los dientes. Al final puede sonar como t.',
    ),
  ),
  Letter(
    'Е',
    'е',
    'e',
    'метро',
    ('metro', 'metro'),
    (
      'A single vowel close to e in bed. No automatic y sound before it.',
      'Una vocal parecida a la e de mesa. No añadas una i delante.',
    ),
  ),
  Letter(
    'Ж',
    'жъ',
    'zh',
    'жена',
    ('woman', 'mujer'),
    (
      'Use the voiced consonant in measure. Keep the air flowing.',
      'Haz el sonido de pedir silencio y añade vibración en la garganta. No es la jota española.',
    ),
  ),
  Letter(
    'З',
    'зъ',
    'z',
    'зала',
    ('hall', 'sala'),
    (
      'Like z in zoo. Your throat vibrates, unlike s.',
      'Una s con vibración en la garganta. No es la z de zapato.',
    ),
  ),
  Letter(
    'И',
    'и',
    'i',
    'име',
    ('name', 'nombre'),
    (
      'A steady vowel like ee in see. It can carry a syllable, unlike й.',
      'Vocal como la i de vino. Puede formar una sílaba, a diferencia de й.',
    ),
  ),
  Letter(
    'Й',
    'и кратко',
    'y',
    'трамвай',
    ('tram', 'tranvía'),
    (
      'A quick glide like y in yes. At the end of трамвай it slides off the vowel without adding a syllable.',
      'Un deslizamiento breve como la y final de hay. En трамвай no añade otra sílaba.',
    ),
  ),
  Letter(
    'К',
    'къ',
    'k',
    'кафе',
    ('coffee', 'café'),
    (
      'A crisp k as in ski, without a strong puff of air.',
      'Como la c de casa, incluso delante de е o и.',
    ),
  ),
  Letter(
    'Л',
    'лъ',
    'l',
    'ляво',
    ('left', 'izquierda'),
    (
      'The tongue touches near the upper teeth. It can sound darker before а or о and lighter before и.',
      'La lengua toca cerca de los dientes superiores. Puede sonar más oscura ante а u о y más clara ante и.',
    ),
  ),
  Letter(
    'М',
    'мъ',
    'm',
    'моля',
    ('please', 'por favor'),
    (
      'Close your lips for m as in map. Keep it distinct from a handwritten т.',
      'Cierra los labios como para la m de mapa. Distingue esta letra de la т manuscrita.',
    ),
  ),
  Letter(
    'Н',
    'нъ',
    'n',
    'наляво',
    ('to the left', 'a la izquierda'),
    (
      'Looks like Latin H. Use n as in nose, with air passing through the nose.',
      'Parece una H latina. Suena como la n de nube, con aire por la nariz.',
    ),
  ),
  Letter(
    'О',
    'о',
    'o',
    'осем',
    ('eight', 'ocho'),
    (
      'When stressed, round your lips for one steady o. Avoid the glide at the end of English go.',
      'Con acento, redondea los labios como para la o de dos. Sin acento puede acercarse a у.',
    ),
  ),
  Letter(
    'П',
    'пъ',
    'p',
    'парк',
    ('park', 'parque'),
    (
      'Close and release your lips for p as in spin. A handwritten п may resemble Latin n.',
      'Como la p de pan. En letra manuscrita п puede parecer una n latina.',
    ),
  ),
  Letter(
    'Р',
    'ръ',
    'r',
    'река',
    ('river', 'río'),
    (
      'Looks like Latin P but maps to R. Tap or trill the tip of your tongue instead of using an English r.',
      'Parece una P latina, pero corresponde a R. La punta de la lengua vibra, como en una r simple o múltiple.',
    ),
  ),
  Letter(
    'С',
    'съ',
    's',
    'спирка',
    ('stop', 'parada'),
    (
      'Looks like Latin C. Use the clear s of sun, never a hard k.',
      'Parece una C latina. Suena como la s de sol, nunca como la c de casa.',
    ),
  ),
  Letter(
    'Т',
    'тъ',
    't',
    'такси',
    ('taxi', 'taxi'),
    (
      'A short t near your upper teeth. The m-like lowercase form still stands for т.',
      'Como la t de taxi. La minúscula que parece una m sigue siendo т.',
    ),
  ),
  Letter(
    'У',
    'у',
    'u',
    'улица',
    ('street', 'calle'),
    (
      'Looks like Latin Y. Round your lips for a vowel like oo in food.',
      'Parece una Y latina. Es una vocal como la u de luna.',
    ),
  ),
  Letter(
    'Ф',
    'фъ',
    'f',
    'фурна',
    ('oven', 'horno'),
    (
      'Like f in fish. Air passes between the upper teeth and lower lip.',
      'Como la f de faro. Deja pasar aire entre los dientes superiores y el labio inferior.',
    ),
  ),
  Letter(
    'Х',
    'хъ',
    'h',
    'хляб',
    ('bread', 'pan'),
    (
      'Looks like Latin X. Written h, but usually rougher than English h, like ch in Scottish loch.',
      'Parece una X latina. Se escribe h, pero suena como la jota de caja en variedades con jota fuerte.',
    ),
  ),
  Letter(
    'Ц',
    'цъ',
    'ts',
    'цена',
    ('price', 'precio'),
    (
      'TS means t then s in one release, as at the end of cats. Keep that order.',
      'TS une t y s en ese orden, como al inicio de tsunami si pronuncias la t.',
    ),
  ),
  Letter(
    'Ч',
    'чъ',
    'ch',
    'чай',
    ('tea', 'té'),
    (
      'Like ch in church. Start with a brief closure, then release the air.',
      'Como la ch de chico. Cierra un instante y suelta el aire.',
    ),
  ),
  Letter(
    'Ш',
    'шъ',
    'sh',
    'шоколад',
    ('chocolate', 'chocolate'),
    (
      'Like sh in shoe. Let the air flow without voice.',
      'Como el sonido que haces para pedir silencio, sin vibración de la voz.',
    ),
  ),
  Letter(
    'Щ',
    'щъ',
    'sht',
    'поща',
    ('post office', 'oficina de correos'),
    (
      'Bulgarian SHT is sh followed by t. Say the end of wished slowly and listen for both parts.',
      'En búlgaro SHT une el sonido de pedir silencio con una t final. Pronuncia las dos partes.',
    ),
  ),
  Letter(
    'Ъ',
    'ер голям',
    'a',
    'къде',
    ('where', 'dónde'),
    (
      'A distinct vowel with the tongue drawn back and lips unrounded. There is no exact English match. Latin a is a spelling convention.',
      'Vocal propia, con la lengua hacia atrás y los labios sin redondear. No tiene equivalente exacto en español. La a latina solo indica cómo se escribe.',
    ),
  ),
  Letter(
    'Ь',
    'ер малък',
    'y',
    'шофьор',
    ('driver', 'conductor'),
    (
      'No sound on its own. In ьо it softens the preceding consonant before о. Do not add a syllable.',
      'No tiene sonido propio. En ьо suaviza la consonante anterior a la о. No añadas otra sílaba.',
    ),
  ),
  Letter(
    'Ю',
    'ю',
    'yu',
    'юг',
    ('south', 'sur'),
    (
      'At the start or after a vowel, glide into у as in you. After a consonant it can signal a softened consonant plus у.',
      'Al inicio o tras vocal, desliza una i breve hacia la u. Tras consonante puede indicar que se suaviza antes de у.',
    ),
  ),
  Letter(
    'Я',
    'я',
    'ya',
    'ябълка',
    ('apple', 'manzana'),
    (
      'At the start or after a vowel, glide into а as in the start of yard. After a consonant it can signal softening before а.',
      'Al inicio o tras vocal, desliza una i breve hacia la a. Tras consonante puede indicar que se suaviza antes de а.',
    ),
  ),
];
const sofiaEntries = [
  StudyEntry(
    'sofia.hello',
    Topic.greetings,
    'Здравейте!',
    ('Hello!', '¡Hola!'),
    (
      'Polite greeting for a stranger or a group.',
      'Saludo cortés para un desconocido o un grupo.',
    ),
  ),
  StudyEntry(
    'sofia.friend',
    Topic.greetings,
    'Здрасти!',
    ('Hi!', '¡Buenas!'),
    ('Informal, for a friend.', 'Informal, para una amistad.'),
  ),
  StudyEntry(
    'sofia.name',
    Topic.greetings,
    'Казвам се Мира.',
    ('My name is Mira.', 'Me llamo Mira.'),
    (
      'Introduce yourself as Mira in a role-play.',
      'Preséntate como Mira en una conversación de práctica.',
    ),
  ),
  StudyEntry(
    'sofia.excuse',
    Topic.polite,
    'Извинете!',
    ('Excuse me!', '¡Disculpe!'),
    (
      'Get a stranger’s attention politely.',
      'Llama la atención de un desconocido con cortesía.',
    ),
  ),
  StudyEntry(
    'sofia.please',
    Topic.polite,
    'моля',
    ('please', 'por favor'),
    (
      'Add it after a request at the counter.',
      'Añádelo al final de tu pedido.',
    ),
  ),
  StudyEntry(
    'sofia.thanks',
    Topic.polite,
    'Благодаря!',
    ('Thank you!', '¡Gracias!'),
    (
      'Thank someone who gave you directions.',
      'Agradece las indicaciones que te han dado.',
    ),
  ),
  StudyEntry(
    'sofia.where',
    Topic.places,
    'къде',
    ('where', 'dónde'),
    (
      'Start a question about a location.',
      'Empieza una pregunta sobre un lugar.',
    ),
  ),
  StudyEntry(
    'sofia.location',
    Topic.places,
    'Къде е метрото?',
    ('Where is the metro?', '¿Dónde está el metro?'),
    (
      'A short question once you have someone’s attention.',
      'Pregunta breve cuando ya tienes la atención de alguien.',
    ),
  ),
  StudyEntry(
    'sofia.politemetro',
    Topic.polite,
    'Извинете, къде е метрото?',
    ('Excuse me, where is the metro?', 'Disculpe, ¿dónde está el metro?'),
    (
      'A polite way to ask a passerby.',
      'Forma cortés de preguntar a un peatón.',
    ),
  ),
  StudyEntry(
    'sofia.left',
    Topic.places,
    'наляво',
    ('to the left', 'a la izquierda'),
    ('Turn left at the crossing.', 'Gira a la izquierda en el cruce.'),
  ),
  StudyEntry(
    'sofia.right',
    Topic.places,
    'надясно',
    ('to the right', 'a la derecha'),
    ('Turn right at the corner.', 'Gira a la derecha en la esquina.'),
  ),
  StudyEntry(
    'sofia.straight',
    Topic.places,
    'направо',
    ('straight ahead', 'todo recto'),
    ('Continue without turning.', 'Sigue sin girar.'),
  ),
  StudyEntry(
    'sofia.here',
    Topic.places,
    'тук',
    ('here', 'aquí'),
    ('Point to this spot on a map.', 'Señala este punto en el mapa.'),
  ),
  StudyEntry(
    'sofia.park',
    Topic.places,
    'парк',
    ('park', 'parque'),
    ('Look for a green space on the map.', 'Busca una zona verde en el mapa.'),
  ),
  StudyEntry(
    'sofia.metro',
    Topic.transport,
    'метро',
    ('metro', 'metro'),
    (
      'Look for this sign at an underground entrance.',
      'Busca este letrero en una entrada del metro.',
    ),
  ),
  StudyEntry(
    'sofia.stop',
    Topic.transport,
    'спирка',
    ('stop', 'parada'),
    ('The place to wait for a tram.', 'Lugar donde esperas el tranvía.'),
  ),
  StudyEntry(
    'sofia.tram',
    Topic.transport,
    'трамвай',
    ('tram', 'tranvía'),
    (
      'Look for this vehicle on rails in the street.',
      'Busca este vehículo sobre raíles en la calle.',
    ),
  ),
  StudyEntry(
    'sofia.ticket',
    Topic.transport,
    'билет',
    ('ticket', 'billete'),
    ('Ask for this at a ticket counter.', 'Pídelo en la taquilla.'),
  ),
  StudyEntry(
    'sofia.one',
    Topic.transport,
    'Един билет, моля.',
    ('One ticket, please.', 'Un billete, por favor.'),
    (
      'A polite request for one ticket.',
      'Petición cortés para comprar un billete.',
    ),
  ),
  StudyEntry(
    'sofia.pastry',
    Topic.food,
    'баница',
    ('banitsa pastry', 'pastel salado de banitsa'),
    ('Look for this name at the bakery.', 'Busca este nombre en la panadería.'),
  ),
  StudyEntry(
    'sofia.banitsa',
    Topic.food,
    'Една баница, моля.',
    ('One banitsa, please.', 'Una banitsa, por favor.'),
    ('Order one pastry politely.', 'Pide una pieza con cortesía.'),
  ),
  StudyEntry(
    'sofia.water',
    Topic.food,
    'вода',
    ('water', 'agua'),
    ('Find this word on a bottle.', 'Busca esta palabra en una botella.'),
  ),
  StudyEntry(
    'sofia.drink',
    Topic.food,
    'Вода, моля.',
    ('Water, please.', 'Agua, por favor.'),
    (
      'Ask for a drink with your pastry.',
      'Pide una bebida para acompañar la banitsa.',
    ),
  ),
  StudyEntry(
    'sofia.price',
    Topic.food,
    'Колко струва?',
    ('How much does it cost?', '¿Cuánto cuesta?'),
    (
      'Point to one item and ask its price.',
      'Señala un producto y pregunta su precio.',
    ),
  ),
];

const plovdivEntries = [
  StudyEntry(
    'plovdiv.seven',
    Topic.numbers,
    'седем',
    ('seven', 'siete'),
    ('Read stall number 7.', 'Lee el número del puesto 7.'),
  ),
  StudyEntry(
    'plovdiv.eight',
    Topic.numbers,
    'осем',
    ('eight', 'ocho'),
    ('Look for table 8.', 'Busca la mesa 8.'),
  ),
  StudyEntry(
    'plovdiv.ten',
    Topic.numbers,
    'десет',
    ('ten', 'diez'),
    ('Count up to ten.', 'Cuenta hasta diez.'),
  ),
  StudyEntry(
    'plovdiv.price',
    Topic.shopping,
    'цена',
    ('price', 'precio'),
    (
      'Look above an amount on a label.',
      'Busca la palabra sobre el importe en una etiqueta.',
    ),
  ),
  StudyEntry(
    'plovdiv.amount',
    Topic.shopping,
    'две евро',
    ('two euros', 'dos euros'),
    ('Read an example price aloud.', 'Lee en voz alta un precio de ejemplo.'),
  ),
  StudyEntry(
    'plovdiv.apple',
    Topic.shopping,
    'ябълка',
    ('apple', 'manzana'),
    ('Ask for one with една ябълка.', 'Para pedir una, di една ябълка.'),
  ),
  StudyEntry(
    'plovdiv.apples',
    Topic.shopping,
    'Две ябълки, моля.',
    ('Two apples, please.', 'Dos manzanas, por favor.'),
    ('Use две with the plural ябълки.', 'Usa две con el plural ябълки.'),
  ),
  StudyEntry(
    'plovdiv.pears',
    Topic.shopping,
    'три круши',
    ('three pears', 'tres peras'),
    (
      'Name the quantity before the fruit.',
      'Di la cantidad antes de la fruta.',
    ),
  ),
  StudyEntry(
    'plovdiv.tea',
    Topic.food,
    'чай',
    ('tea', 'té'),
    ('Order one with един чай.', 'Pide uno con един чай.'),
  ),
  StudyEntry(
    'plovdiv.coffee',
    Topic.food,
    'Едно кафе, моля.',
    ('One coffee, please.', 'Un café, por favor.'),
    (
      'Use едно with the neuter word кафе.',
      'Usa едно con el sustantivo neutro кафе.',
    ),
  ),
  StudyEntry(
    'plovdiv.bill',
    Topic.food,
    'Сметката, моля.',
    ('The bill, please.', 'La cuenta, por favor.'),
    (
      'Ask politely when you are ready to pay.',
      'Pídela con cortesía cuando quieras pagar.',
    ),
  ),
];
const entries = [...sofiaEntries, ...plovdivEntries];

const _upper = 'АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЬЮЯ';
final _latin = {for (final l in alphabet) l.lower: l.latin};

/// Forward spelling aid for the curated Bulgarian text only (articles 4–6).
String transliterate(String text) =>
    text.replaceAllMapped(RegExp('[А-Яа-я]+'), (m) {
      final original = m[0]!, word = original.toLowerCase();
      final allCaps = original.length > 1 && original == original.toUpperCase();
      if (word == 'българия') return allCaps ? 'BULGARIA' : 'Bulgaria';
      final out = StringBuffer();
      for (var i = 0; i < word.length; i++) {
        final initial = original[i] != word[i];
        var part = _latin[word[i]]!;
        if (word.startsWith('ия', i) && i == word.length - 2) {
          part = 'ia';
          i++;
        } else if (word.startsWith('ьо', i) || word.startsWith('йо', i)) {
          part = 'yo';
          i++;
        }
        out.write(
          allCaps
              ? part.toUpperCase()
              : initial
              ? part[0].toUpperCase() + part.substring(1)
              : part,
        );
      }
      return out.toString();
    });

List<StudyEntry> lookup(String query, Topic? topic, String lang) {
  String fold(String value) => normalize(value, foldCase: true);
  final q = fold(query);
  return entries
      .where(
        (e) =>
            (topic == null || e.topic == topic) &&
            [
              e.bg,
              e.latin,
              e.meaning.inLanguage(lang),
            ].any((s) => fold(s).contains(q)),
      )
      .toList();
}

abstract final class StudyCatalog {
  static const revision = 1,
      review = 'draft',
      source =
          'A1_SOFIA_CURRICULUM.md · STD-001 / A1_PLOVDIV_CURRICULUM.md · A1-001';
  static void validate(List<Letter> letters, List<StudyEntry> items) {
    final ids = <String>{};
    if (letters.map((l) => l.upper).join() != _upper ||
        letters.length != 30 ||
        letters.any(
          (l) =>
              !ids.add(l.id) ||
              l.name.isEmpty ||
              l.latin.isEmpty ||
              !l.example.contains(l.lower) ||
              !l.sound.complete ||
              !l.shape.complete ||
              !l.meaning.complete,
        ) ||
        items.isEmpty ||
        items.any(
          (e) =>
              !ids.add(e.id) ||
              !RegExp(r'^[a-z][a-z0-9_]*\.[a-z]+$').hasMatch(e.id) ||
              e.bg.isEmpty ||
              e.latin.isEmpty ||
              !e.meaning.complete ||
              !e.use.complete,
        ) ||
        Topic.values.any((t) => !items.any((e) => e.topic == t))) {
      throw const FormatException('Invalid Study inventory');
    }
  }
}

class StudyHistory {
  bool latin = false;
  final _seen = <String>{};
  bool practiced(Letter letter) => _seen.contains(letter.id);
  void record(Letter letter) {
    if (alphabet.contains(letter)) _seen.add(letter.id);
  }

  int get count => _seen.length;
  Map<String, Object> toJson() => {
    'schema': 1,
    'revision': StudyCatalog.revision,
    'latin': latin,
    'letters': _seen.toList(),
  };
  void restore(Object? raw) {
    if (raw is! Map || raw['schema'] != 1) return;
    latin = raw['latin'] == true;
    final rows = raw['letters'];
    if (raw['revision'] != StudyCatalog.revision || rows is! List) return;
    final known = alphabet.map((l) => l.id).toSet();
    _seen.addAll(rows.take(30).whereType<String>().where(known.contains));
  }
}
