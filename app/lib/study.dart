import 'dart:async';
import 'revision.dart';
import 'package:flutter/material.dart';
import 'audio_controller.dart';
import 'audio_widgets.dart';
import 'destinations.dart';
import 'exercise_input.dart';
import 'l10n/app_localizations.dart';
import 'learning.dart';
import 'preferences.dart';
import 'study_catalog.dart';
import 'study_practice.dart';
import 'theme.dart';

part 'review.dart';

enum StudySection { home, alphabet, vocabulary, phrases, listening, review }

const _bg = Locale('bg');

class Study extends StatelessWidget {
  const Study({
    super.key,
    required this.audio,
    required this.section,
    required this.open,
  });
  final AudioController audio;
  final StudySection section;
  final ValueChanged<StudySection> open;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final p = audio.preferences;
    final text = Theme.of(context).textTheme;
    final sections = {
      StudySection.alphabet: (Icons.translate, s.alphabet, s.letterIntro),
      StudySection.vocabulary: (Icons.style_outlined, s.vocab, s.vocabIntro),
      StudySection.phrases: (
        Icons.chat_bubble_outline,
        s.phrases,
        s.phraseIntro,
      ),
      StudySection.listening: (Icons.headphones, s.studyAudio, s.demoIntro),
      StudySection.review: (Icons.history, s.review, s.reviewIntro),
    };
    if (section == StudySection.home) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.free),
          Space.gap,
          LayoutBuilder(
            builder: (_, box) => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final entry in sections.entries)
                  SizedBox(
                    width: box.maxWidth >= 700
                        ? (box.maxWidth - 12) / 2
                        : box.maxWidth,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => open(entry.key),
                        child: Padding(
                          padding: Space.inset,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    entry.value.$1,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      entry.value.$2,
                                      style: text.titleLarge,
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(entry.value.$3),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Planned(Icons.auto_stories_outlined, s.grammar),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => open(StudySection.home),
            child: Text(s.studyBack),
          ),
        ),
        Semantics(
          header: true,
          child: Text(sections[section]!.$2, style: text.headlineSmall),
        ),
        if (section == StudySection.listening)
          ListeningPractice(audio)
        else ...[
          Text(s.unreviewed),
          Text(s.noRecording),
          if (section == StudySection.review)
            _Review(p, () => open(StudySection.home))
          else ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.latinAid),
              subtitle: Text(s.latinNote),
              value: p.study.latin,
              onChanged: (v) => p.update(() => p.study.latin = v),
            ),
            Space.gap,
            if (section == StudySection.alphabet)
              _Alphabet(p)
            else
              _Dictionary(p, section == StudySection.vocabulary),
          ],
        ],
      ],
    );
  }
}

class _Alphabet extends StatefulWidget {
  const _Alphabet(this.p);
  final Preferences p;
  @override
  State<_Alphabet> createState() => _AlphabetState();
}

class _AlphabetState extends State<_Alphabet> {
  LetterGroup? group;
  List<Round>? rounds;
  String get lang => widget.p.instruction;
  final anchor = GlobalKey();
  void practice(List<Round>? value) {
    setState(() => rounds = value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(anchor.currentContext!);
    });
  }

  void detail(Letter l) {
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final i = l.example.indexOf(l.lower);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(
          '${l.upper} ${l.lower}',
          locale: _bg,
          style: theme.textTheme.headlineLarge,
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.letterName} · ${l.name}'),
            if (widget.p.study.latin) Text('${s.latinForm} · ${l.latin}'),
            Space.gap,
            Text(s.soundCue, style: theme.textTheme.titleMedium),
            Text(l.sound.inLanguage(lang)),
            Space.gap,
            Text(s.exampleWord, style: theme.textTheme.titleMedium),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l.example.substring(0, i)),
                  TextSpan(
                    text: l.lower,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  TextSpan(text: l.example.substring(i + 1)),
                ],
              ),
              locale: _bg,
              semanticsLabel:
                  '${l.example} · ${s.letterPosition} ${i + 1} · ${l.lower}',
              style: theme.textTheme.headlineSmall,
            ),
            if (widget.p.study.latin) Text(transliterate(l.example)),
            Text(l.meaning.inLanguage(lang)),
            Space.gap,
            Text(l.shape.inLanguage(lang)),
            if ('тип'.contains(l.lower)) _Sketch(l),
            Space.gap,
            Text(s.noRecording, style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.studyClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final history = widget.p.study;
    final letters = alphabet
        .where((l) => group == null || l.group == group)
        .toList();
    return Column(
      key: anchor,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rounds != null)
          _Quiz(widget.p, rounds!, () => practice(null), s.letterBack)
        else ...[
          Text(
            '${s.practiced} · ${history.count} / 30',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          _Filters<LetterGroup>(
            {
              null: s.allLetters,
              LetterGroup.familiar: s.familiar,
              LetterGroup.lookalikes: s.lookalikes,
              LetterGroup.discoveries: s.discoveries,
            },
            group,
            (v) => setState(() => group = v),
          ),
          Space.gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final l in letters)
                OutlinedButton(
                  key: ValueKey(l.id),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(68, 58),
                    padding: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => detail(l),
                  child: Column(
                    children: [
                      Text(
                        '${l.upper} ${l.lower}',
                        locale: _bg,
                        style: Theme.of(context).textTheme.titleLarge,
                        semanticsLabel: '${l.upper} ${l.lower} · ${l.name}',
                      ),
                      if (history.latin) Text(l.latin),
                      if (history.practiced(l))
                        Icon(Icons.check, size: 18, semanticLabel: s.practiced),
                    ],
                  ),
                ),
            ],
          ),
          Space.gap,
          Text(s.tryGroup, style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => practice(letters.map(spot).toList()),
                child: Text(s.spotLetter),
              ),
              FilledButton(
                onPressed: () => practice(pairs(letters)),
                child: Text(s.matchCases),
              ),
            ],
          ),
          Space.gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () => practice(impostors),
                child: Text(s.decodeLetters),
              ),
              FilledButton.tonal(
                onPressed: () => practice(signs),
                child: Text(s.signs),
              ),
            ],
          ),
          Space.gap,
          Card(
            child: ExpansionTile(
              title: Text(s.forms),
              children: [
                Padding(
                  padding: Space.inset,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (
                          'Upright print can look like small capitals. Some Bulgarian typefaces borrow rounded strokes from handwriting, even in upright text. Italics may change the shape or simply lean. The letters stay the same.',
                          'La imprenta recta puede parecerse a mayúsculas pequeñas. Algunas tipografías búlgaras usan curvas manuscritas incluso en letra recta. La cursiva puede cambiar el dibujo o solo inclinarlo. La letra sigue siendo la misma.',
                        ).inLanguage(lang),
                      ),
                      for (final l in alphabet.where(
                        (l) => 'тип'.contains(l.lower),
                      )) ...[_Sketch(l), Text(l.shape.inLanguage(lang))],
                      Space.gap,
                      Text(
                        (
                          'Say the sound, not the whole letter name. Stress can change vowels, and a voiced consonant can lose its voice at the end of a word. Sound cues are approximate.',
                          'Usa el sonido, no el nombre entero de la letra. Las vocales pueden cambiar sin acento y una consonante sonora puede perder la voz al final. Las pistas son aproximadas.',
                        ).inLanguage(lang),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Sketch extends StatelessWidget {
  const _Sketch(this.letter);
  final Letter letter;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Wrap(
      spacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${letter.upper} ${letter.lower}',
          locale: _bg,
          style: t.textTheme.headlineMedium,
        ),
        Text(
          letter.lower,
          locale: _bg,
          style: t.textTheme.headlineMedium?.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ),
        Semantics(
          image: true,
          label:
              '${AppLocalizations.of(context)!.formSketch} · ${letter.lower}',
          child: CustomPaint(
            size: const Size(70, 54),
            painter: _Strokes(letter.lower, t.colorScheme.primary),
          ),
        ),
      ],
    );
  }
}

// Original stroke diagrams of three lowercase Bulgarian handwritten forms.
class _Strokes extends CustomPainter {
  _Strokes(this.letter, this.color);
  final String letter;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3.5;
    final p = Path();
    if (letter == 'и') {
      p.moveTo(20, 12);
      p.cubicTo(12, 48, 17, 50, 37, 29);
      p.lineTo(41, 12);
      p.cubicTo(32, 47, 38, 47, 53, 35);
    } else {
      final x = letter == 'т' ? 11.0 : 20.0;
      p.moveTo(x, 12);
      p.relativeLineTo(-6, 30);
      for (var j = 0; j < (letter == 'т' ? 2 : 1); j++) {
        p.relativeCubicTo(7, -38, 28, -41, 21, -12);
        p.relativeLineTo(-2, 12);
      }
      p.relativeQuadraticBezierTo(7, 2, 14, -7);
    }
    canvas.drawPath(p, pen);
  }

  @override
  bool shouldRepaint(_Strokes oldDelegate) =>
      letter != oldDelegate.letter || color != oldDelegate.color;
}

class _Filters<T extends Enum> extends StatelessWidget {
  const _Filters(this.options, this.selected, this.choose);
  final Map<T?, String> options;
  final T? selected;
  final ValueChanged<T?> choose;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final e in options.entries)
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            backgroundColor: selected == e.key
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            foregroundColor: selected == e.key
                ? Theme.of(context).colorScheme.onPrimaryContainer
                : null,
          ),
          onPressed: () => choose(e.key),
          child: Semantics(
            selected: selected == e.key,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (selected == e.key) const Icon(Icons.check, size: 20),
                Text(e.value),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Dictionary extends StatefulWidget {
  const _Dictionary(this.p, this.cards);
  final Preferences p;
  final bool cards;
  @override
  State<_Dictionary> createState() => _DictionaryState();
}

class _DictionaryState extends State<_Dictionary> {
  final search = TextEditingController();
  Topic? topic;
  int page = 0;
  bool reveal = false;
  List<Round>? quiz;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void filter(Topic? t) {
    setState(() {
      topic = t;
      page = 0;
      reveal = false;
    });
  }

  void turn(int by) {
    setState(() {
      page += by;
      reveal = false;
    });
  }

  final anchor = GlobalKey();
  void practice(List<Round>? value) {
    setState(() => quiz = value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(anchor.currentContext!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final p = widget.p;
    final lang = p.instruction;
    final matches = lookup(search.text, topic, lang);
    final size = widget.cards ? 1 : 4;
    final pages = (matches.length / size).ceil();
    final current = page < pages ? page : 0;
    final labels = {
      Topic.greetings: s.greets,
      Topic.places: s.placesTopic,
      Topic.transport: s.transportTopic,
      Topic.food: s.foodTopic,
      Topic.polite: s.politeTopic,
      Topic.numbers: s.numbersTopic,
      Topic.shopping: s.shoppingTopic,
    };
    final text = Theme.of(context).textTheme;
    return Column(
      key: anchor,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (quiz != null)
          _Quiz(p, quiz!, () => practice(null), s.studyDone)
        else ...[
          TextField(
            controller: search,
            onChanged: (_) => filter(topic),
            decoration: InputDecoration(
              labelText: s.studySearch,
              helperText: s.studySearchHint,
              helperMaxLines: 4,
              border: const OutlineInputBorder(),
            ),
          ),
          Space.gap,
          _Filters<Topic>({null: s.allItems, ...labels}, topic, filter),
          if (search.text.isNotEmpty || topic != null)
            TextButton(
              onPressed: () {
                search.clear();
                filter(null);
              },
              child: Text(s.resetFilters),
            ),
          Space.gap,
          if (matches.isEmpty)
            Semantics(liveRegion: true, child: Text(s.noMatch))
          else ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: current > 0 ? () => turn(-1) : null,
                  child: Text(s.previousCard),
                ),
                Semantics(
                  liveRegion: true,
                  child: Text('${current + 1} / $pages'),
                ),
                TextButton(
                  onPressed: current + 1 < pages ? () => turn(1) : null,
                  child: Text(widget.cards ? s.nextItem : s.studyMore),
                ),
              ],
            ),
            for (final e in matches.skip(current * size).take(size))
              Card(
                child: Padding(
                  padding: Space.inset,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(labels[e.topic]!, style: text.labelLarge),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          e.bg,
                          locale: _bg,
                          style: text.headlineSmall,
                        ),
                      ),
                      if (p.study.latin) Text(e.latin),
                      if (widget.cards)
                        TextButton(
                          onPressed: () => setState(() => reveal = !reveal),
                          child: Text(reveal ? s.hideCard : s.revealCard),
                        ),
                      if (!widget.cards || reveal) ...[
                        const Divider(),
                        Text(
                          e.meaning.inLanguage(lang),
                          style: text.titleMedium,
                        ),
                        Text(e.use.inLanguage(lang)),
                      ],
                    ],
                  ),
                ),
              ),
            if (widget.cards) ...[
              Space.gap,
              FilledButton(
                onPressed: () => practice(matches.map(recall).toList()),
                child: Text(s.cardRecall),
              ),
            ],
          ],
        ],
      ],
    );
  }
}

class _Quiz extends StatefulWidget {
  const _Quiz(this.p, this.rounds, this.exit, this.back, {this.finishReview});
  final VoidCallback? finishReview;
  final Preferences p;
  final List<Round> rounds;
  final VoidCallback exit;
  final String back;
  @override
  State<_Quiz> createState() => _QuizState();
}

class _QuizState extends State<_Quiz> {
  final writing = TextEditingController();
  late Observation observation = Observation(widget.rounds.first);
  final misses = <String>[];
  int generation = 0;
  bool summary = false;
  bool get reviewing => widget.finishReview != null;
  int index = 0;
  List<String> input = [];
  bool checked = false;
  final anchor = GlobalKey();
  @override
  void dispose() {
    writing.dispose();
    super.dispose();
  }

  void reset(int next, {bool retry = false}) {
    generation++;
    if (!retry) {
      if (reviewing && next == widget.rounds.length) {
        setState(() => summary = true);
        revealTop();
        return;
      }
      next %= widget.rounds.length;
      observation = Observation(widget.rounds[next]);
    }
    setState(() {
      index = next;
      input = [];
      checked = false;
    });
    revealTop();
  }

  void revealTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(anchor.currentContext!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final lang = widget.p.instruction;
    final copy = lookupAppLocalizations(Locale(lang));
    if (summary) {
      final total = widget.rounds.length;
      return Column(
        key: anchor,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              s.revDone,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Text('${s.revCount} · $total'),
          Text('${s.revRight} · ${total - misses.length}'),
          Text('${s.revAgain} · ${misses.length}'),
          for (final id in misses) Text(reviewCards[id]!.label, locale: _bg),
          Space.gap,
          FilledButton(onPressed: widget.finishReview, child: Text(s.finish)),
          TextButton(onPressed: widget.exit, child: Text(s.revMore)),
        ],
      );
    }
    final turn = generation;
    bool active() => mounted && generation == turn;
    void submit({bool skip = false}) {
      if (!active() || checked) return;
      final r = observation.round;
      if (!skip && !r.exercise.ready(input)) return;
      if (!observation.used) {
        final p = widget.p;
        if (!p.revision.observe(
          observation,
          skip ? const [] : input,
          skip: skip,
        )) {
          return;
        }
        if (reviewing && (skip || !r.exercise.correct(input))) {
          misses.add(r.targets.single);
        }
        if (observation.changed ||
            r.letters.any((l) => !p.study.practiced(l))) {
          p.update(() {
            if (!skip) {
              for (final l in r.letters) {
                p.study.record(l);
              }
            }
          });
        }
      }
      setState(() {
        if (skip) input = [];
        checked = true;
        generation++;
      });
    }

    final round = widget.rounds[index];
    final e = round.exercise;
    final correct = checked && e.correct(input);
    final last = index + 1 == widget.rounds.length;
    return Column(
      key: anchor,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(onPressed: widget.exit, child: Text(widget.back)),
        Semantics(
          liveRegion: true,
          child: Text('${index + 1} / ${widget.rounds.length}'),
        ),
        ...exerciseInput(e, s, Theme.of(context), lang, writing, input, (v) {
          if (active() && !checked) setState(() => input = v);
        }, locked: checked),
        if (!checked && e.kind == TaskKind.match)
          TextButton(
            onPressed: input.isEmpty ? null : () => setState(() => input = []),
            child: Text(s.clearAnswer),
          ),
        Space.gap,
        if (checked)
          Semantics(
            liveRegion: true,
            child: Card(
              child: Padding(
                padding: Space.inset,
                child: Text(
                  '${correct ? copy.positive : copy.correction}\n${e.model(lang)}\n${e.why.inLanguage(lang)}',
                ),
              ),
            ),
          ),
        if (checked && reviewing && widget.p.study.latin)
          Text('${s.latinForm} · ${transliterate(e.context)}'),
        FilledButton(
          onPressed: checked
              ? () {
                  if (!active()) return;
                  if (correct) {
                    reset(index + 1);
                  } else {
                    reset(index, retry: true);
                  }
                }
              : e.ready(input)
              ? () => submit()
              : null,
          child: Text(
            !checked
                ? s.check
                : !correct
                ? s.retry
                : last
                ? (reviewing ? s.revSummary : s.repeatSet)
                : s.nextItem,
          ),
        ),
        if (reviewing) ...[
          if (!checked && !observation.used)
            TextButton(
              onPressed: () => submit(skip: true),
              child: Text(s.revSkip),
            ),
          if (!correct && (checked || observation.used))
            TextButton(
              onPressed: () {
                if (active()) reset(index + 1);
              },
              child: Text(last ? s.revSummary : s.revContinue),
            ),
          Text(s.revLeave),
        ] else if (checked && correct && last)
          TextButton(onPressed: widget.exit, child: Text(s.finish)),
      ],
    );
  }
}
