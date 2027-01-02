import 'authoring.dart';
import 'curriculum.dart';
import 'learning.dart';

// Original draft. All prices below are invented for practice.
const numbersId = 'plovdiv.numbers',
    pricesId = 'plovdiv.prices',
    shopId = 'plovdiv.shop',
    cafeId = 'plovdiv.cafe',
    marketId = 'plovdiv.guardian';
const _numbers = 'plovdiv.practice.numbers',
    _prices = 'plovdiv.practice.prices',
    _shop = 'plovdiv.practice.shop',
    _cafe = 'plovdiv.practice.cafe';
const _digits = (
  'Read the number, then choose its digit.',
  'Lee el número y elige su cifra.',
);
const _currency = (
  'Keep евро after the amount.',
  'Coloca евро después de la cantidad.',
);
const _please = ('Put моля at the end.', 'Pon моля al final.');
final counting = LessonData(
  _numbers,
  1,
  ('Market stall numbers', 'Números de los puestos'),
  (
    id: 'a1.plovdiv.numbers',
    goal: (
      'Find your stall by number. Count aloud if you like. 1 едно · 2 две · 3 три · 4 четири · 5 пет · 6 шест · 7 седем · 8 осем · 9 девет · 10 десет.',
      'Busca el número de tu puesto. Si quieres, cuenta en voz alta. 1 едно · 2 две · 3 три · 4 четири · 5 пет · 6 шест · 7 седем · 8 осем · 9 девет · 10 десет.',
    ),
  ),
  [
    choose(
      'plovdiv.sign',
      'Седем',
      _digits,
      {'six': bg('6'), 'seven': bg('7'), 'eight': bg('8')},
      'seven',
      ('Look between шест and осем.', 'Busca entre шест y осем.'),
      (
        'Седем is 7. Шест is one stall earlier.',
        'Седем es 7. Шест es el puesto anterior.',
      ),
    ),
    pair(
      'plovdiv.labels',
      ['едно', 'четири', 'девет'],
      {'nine': bg('9'), 'one': bg('1'), 'four': bg('4')},
      ['one', 'four', 'nine'],
      (
        'Start with едно, the first number.',
        'Empieza por едно, el primer número.',
      ),
      (
        'Едно starts the count. Четири comes after три, and девет comes before десет.',
        'Едно inicia la cuenta. Четири sigue a три y девет precede a десет.',
      ),
    ),
    arrange(
      'plovdiv.count',
      ('Count up from 2 to 5.', 'Cuenta del 2 al 5.'),
      {'five': 'пет', 'three': 'три', 'two': 'две', 'four': 'четири'},
      ['two', 'three', 'four', 'five'],
      ('Begin with две.', 'Empieza con две.'),
      (
        'When counting, use две for 2, then три, четири and пет.',
        'Al contar, usa две para 2 y luego три, четири y пет.',
      ),
    ),
    writeWord(
      'plovdiv.ten',
      ('Write 10 in Bulgarian words.', 'Escribe 10 con letras en búlgaro.'),
      'десет',
      ('It starts with дес.', 'Empieza por дес.'),
      ('Десет is 10. Девет is 9.', 'Десет es 10. Девет es 9.'),
    ),
  ],
);

final prices = LessonData(
  _prices,
  1,
  ('Reading prices', 'Leer precios'),
  (
    id: 'a1.plovdiv.prices',
    goal: (
      'Ask Колко струва? for one item. Цена means price. Две евро is two euros. All prices in this walk are fictional.',
      'Pregunta Колко струва? por un producto. Цена significa precio. Две евро son dos euros. Todos los precios del paseo son ficticios.',
    ),
  ),
  [
    choose(
      'plovdiv.tag',
      'Цена',
      (
        'What does this heading on a shop label mean?',
        '¿Qué indica este encabezado de la etiqueta?',
      ),
      {
        'weight': ('Weight', 'Peso'),
        'price': ('Price', 'Precio'),
        'name': ('Name', 'Nombre'),
      },
      'price',
      (
        'Look above the amount in euros.',
        'Mira encima de la cantidad en euros.',
      ),
      (
        'Цена labels the price on a tag.',
        'Цена indica el precio en una etiqueta.',
      ),
    ),
    choose(
      'plovdiv.amount',
      'Шест евро',
      ('How much is the notebook?', '¿Cuánto cuesta el cuaderno?'),
      {'eight': bg('8 €'), 'four': bg('4 €'), 'six': bg('6 €')},
      'six',
      ('Шест follows пет.', 'Шест sigue a пет.'),
      (
        'Шест means six. The notebook costs six euros.',
        'Шест significa seis. El cuaderno cuesta seis euros.',
      ),
    ),
    arrange(
      'plovdiv.ask',
      (
        'Ask how much one postcard costs.',
        'Pregunta cuánto cuesta una postal.',
      ),
      {'cost': 'струва?', 'how': 'Колко'},
      ['how', 'cost'],
      (
        'Start with the question word.',
        'Empieza por la palabra interrogativa.',
      ),
      (
        'Колко asks how much. Струва refers to one item.',
        'Колко pregunta cuánto. Струва se refiere a un solo producto.',
      ),
    ),
    writeWord(
      'plovdiv.five',
      (
        'Write the missing Bulgarian word for 5 in “___ евро”.',
        'Escribe en búlgaro la palabra que falta para 5 en «___ евро».',
      ),
      'пет',
      ('Three letters, beginning with п.', 'Tres letras, empieza por п.'),
      (
        'Пет евро means five euros. The currency word stays the same.',
        'Пет евро significa cinco euros. La palabra евро no cambia.',
      ),
    ),
  ],
  requires: [_numbers],
);

final shopping = LessonData(
  _shop,
  1,
  ('At the fruit stand', 'En la frutería'),
  (
    id: 'a1.plovdiv.shop',
    goal: (
      'Ябълка is an apple. Ask for една ябълка (one apple) or две ябълки (two apples). Add моля for please. Круши are pears.',
      'Ябълка es una manzana. Pide една ябълка (una manzana) o две ябълки (dos manzanas). Añade моля para decir por favor. Круши son peras.',
    ),
  ),
  [
    choose(
      'plovdiv.basket',
      'Ябълка',
      ('Which fruit is on the label?', '¿Qué fruta indica la etiqueta?'),
      {
        'apple': ('Apple', 'Manzana'),
        'pear': ('Pear', 'Pera'),
        'plum': ('Plum', 'Ciruela'),
      },
      'apple',
      ('Look for the stem ябълк.', 'Busca la raíz ябълк.'),
      (
        'Ябълка means one apple. The plural is ябълки.',
        'Ябълка significa manzana. El plural es ябълки.',
      ),
    ),
    pair(
      'plovdiv.bags',
      ['една ябълка', 'две ябълки', 'три круши'],
      {
        'pears': ('Three pears', 'Tres peras'),
        'two': ('Two apples', 'Dos manzanas'),
        'one': ('One apple', 'Una manzana'),
      },
      ['one', 'two', 'pears'],
      (
        'Check both the number and the fruit.',
        'Comprueba el número y la fruta.',
      ),
      (
        'Една goes with singular ябълка. Две and три accompany plural fruit names here.',
        'Една acompaña al singular ябълка. Aquí две y три llevan el nombre de la fruta en plural.',
      ),
    ),
    arrange(
      'plovdiv.request',
      ('Ask for two apples, please.', 'Pide dos manzanas, por favor.'),
      {'fruit': 'ябълки,', 'please': 'моля.', 'two': 'Две'},
      ['two', 'fruit', 'please'],
      _please,
      (
        'Две ябълки gives the quantity and fruit. Моля makes the request polite.',
        'Две ябълки indica la cantidad y la fruta. Моля añade cortesía.',
      ),
    ),
    writeWord(
      'plovdiv.single',
      (
        'Complete “___ ябълка, моля.” with the word for one.',
        'Completa «___ ябълка, моля.» con la palabra para una.',
      ),
      'една',
      ('Ябълка is feminine.', 'Ябълка es femenino.'),
      (
        'Use една before the feminine noun ябълка. Save едно for a neuter noun.',
        'Usa една con el sustantivo femenino ябълка. Reserva едно para un sustantivo neutro.',
      ),
    ),
  ],
  requires: [_prices],
);

final cafe = LessonData(
  _cafe,
  1,
  ('A café break', 'Una pausa en el café'),
  (
    id: 'a1.plovdiv.cafe',
    goal: (
      'Order едно кафе (one coffee) or един чай (one tea). Add една баница (one banitsa pastry). Сметката, моля. asks for the bill.',
      'Pide едно кафе (un café) o един чай (un té). Añade една баница (una banitsa, un pastel salado). Сметката, моля. sirve para pedir la cuenta.',
    ),
  ),
  [
    choose(
      'plovdiv.cup',
      'Един чай, моля.',
      ('What would the guest like?', '¿Qué desea el cliente?'),
      {
        'coffee': ('Coffee', 'Café'),
        'tea': ('Tea', 'Té'),
        'water': ('Water', 'Agua'),
      },
      'tea',
      ('The drink follows един.', 'La bebida sigue a един.'),
      (
        'Чай means tea. Use един because чай is masculine.',
        'Чай significa té. Usa един porque чай es masculino.',
      ),
    ),
    pair(
      'plovdiv.menu',
      ['един чай', 'едно кафе', 'една баница'],
      {
        'pastry': ('One pastry', 'Una banitsa'),
        'tea': ('One tea', 'Un té'),
        'coffee': ('One coffee', 'Un café'),
      },
      ['tea', 'coffee', 'pastry'],
      (
        'Look at the noun after the number.',
        'Fíjate en el sustantivo después del número.',
      ),
      (
        'For one, match един to чай, едно to кафе and една to баница.',
        'Para pedir una unidad, combina един con чай, едно con кафе y една con баница.',
      ),
    ),
    arrange(
      'plovdiv.break',
      (
        'Order one coffee and one pastry, in that order, please.',
        'Pide un café y una banitsa, en ese orden, por favor.',
      ),
      {
        'pastry': 'една баница,',
        'please': 'моля.',
        'and': 'и',
        'coffee': 'Едно кафе',
      },
      ['coffee', 'and', 'pastry', 'please'],
      ('И joins the two items.', 'И une los dos productos.'),
      (
        'Name the drink first, join the food with и and finish politely with моля.',
        'Nombra primero la bebida, une la comida con и y termina con моля.',
      ),
    ),
    writeWord(
      'plovdiv.bill',
      (
        'Complete “___, моля.” to ask for the bill.',
        'Completa «___, моля.» para pedir la cuenta.',
      ),
      'сметката',
      (
        'Start with смет and include the ending -та.',
        'Empieza por смет e incluye la terminación -та.',
      ),
      (
        'Сметката means the bill. The ending -та makes it definite.',
        'Сметката significa la cuenta. La terminación -та funciona como artículo definido.',
      ),
    ),
  ],
  requires: [_shop],
);

final marketWalk = LessonData(
  'plovdiv.practice.guardian',
  1,
  ('From market to café', 'Del mercado al café'),
  (
    id: 'a1.plovdiv.guardian',
    goal: (
      'Meet a friend at the market, read a fictional price, buy fruit and order a snack. Use the phrases you practiced.',
      'Encuentra a una amiga en el mercado, lee un precio ficticio, compra fruta y pide una merienda. Usa las frases practicadas.',
    ),
  ),
  [
    choose(
      'plovdiv.meeting',
      'Осем',
      (
        'Your friend sends a stall number. Where do you meet?',
        'Tu amiga te envía el número de un puesto. ¿Dónde quedáis?',
      ),
      {'seven': bg('7'), 'ten': bg('10'), 'eight': bg('8')},
      'eight',
      ('It comes just before девет.', 'Va justo antes de девет.'),
      ('Осем is 8. Седем is 7.', 'Осем es 8. Седем es 7.'),
    ),
    arrange(
      'plovdiv.total',
      (
        'Say the price on a gift tag marked 9 €.',
        'Di el precio de una etiqueta de regalo que marca 9 €.',
      ),
      {'euro': 'евро', 'nine': 'девет'},
      ['nine', 'euro'],
      _currency,
      (
        'Девет евро is nine euros. Десет would mean ten.',
        'Девет евро son nueve euros. Десет sería diez.',
      ),
    ),
    writeWord(
      'plovdiv.pears',
      (
        'Complete “___ круши, моля.” to ask for three pears.',
        'Completa «___ круши, моля.» para pedir tres peras.',
      ),
      'три',
      ('Count one step past две.', 'Cuenta un paso más después de две.'),
      (
        'Три круши means three pears. The fruit name is plural.',
        'Три круши significa tres peras. El nombre de la fruta va en plural.',
      ),
    ),
    pair(
      'plovdiv.trays',
      ['една баница', 'две ябълки', 'един чай'],
      {
        'tea': ('One tea', 'Un té'),
        'pie': ('One banitsa', 'Una banitsa'),
        'fruit': ('Two apples', 'Dos manzanas'),
      },
      ['pie', 'fruit', 'tea'],
      (
        'Check the last word on each order.',
        'Comprueba la última palabra de cada pedido.',
      ),
      (
        'Баница is a pastry, ябълки are apples and чай is tea.',
        'Баница es un pastel salado, ябълки son manzanas y чай es té.',
      ),
    ),
    arrange(
      'plovdiv.leave',
      (
        'You are ready to pay. Ask for the bill, please.',
        'Ya quieres pagar. Pide la cuenta, por favor.',
      ),
      {'please': 'моля.', 'bill': 'Сметката,'},
      ['bill', 'please'],
      _please,
      (
        'Сметката, моля. is a short polite request for the bill.',
        'Сметката, моля. es una forma breve y cortés de pedir la cuenta.',
      ),
    ),
  ],
  requires: [_numbers, _prices, _shop, _cafe],
);

final plovdivChapter = Chapter(
  id: 'bg.a1.plovdiv',
  packId: 'zdrasti.plovdiv',
  title: ('Plovdiv', 'Plovdiv'),
  source: 'A1_PLOVDIV_CURRICULUM.md',
  route: [
    (stop: numbersId, lesson: counting),
    (stop: pricesId, lesson: prices),
    (stop: shopId, lesson: shopping),
    (stop: cafeId, lesson: cafe),
    (stop: marketId, lesson: marketWalk),
  ],
  guardian: marketId,
  links: const [
    (
      lesson: _numbers,
      revision: 1,
      item: 'plovdiv.sign',
      option: 'seven',
      entry: 'plovdiv.seven',
      studyRevision: 1,
    ),
    (
      lesson: _prices,
      revision: 1,
      item: 'plovdiv.tag',
      option: 'price',
      entry: 'plovdiv.price',
      studyRevision: 1,
    ),
    (
      lesson: _shop,
      revision: 1,
      item: 'plovdiv.basket',
      option: 'apple',
      entry: 'plovdiv.apple',
      studyRevision: 1,
    ),
  ],
);
