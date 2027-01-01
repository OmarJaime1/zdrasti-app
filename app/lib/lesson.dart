import 'package:flutter/material.dart';
import 'exercise_input.dart';
import 'l10n/app_localizations.dart';
import 'audio_controller.dart';
import 'audio_catalog.dart';
import 'audio_widgets.dart';
import 'theme.dart';
import 'learning.dart';
import 'kuker.dart';
import 'network.dart';
import 'kuker_state.dart';
import 'preferences.dart';

class Lesson extends StatefulWidget {
  const Lesson({
    super.key,
    required this.session,
    required this.audio,
    required this.preferences,
    required this.instruction,
    required this.outfit,
    required this.network,
  });
  final AudioController audio;
  final Outfit outfit;
  final NetworkMonitor? network;
  final Attempt session;
  final Preferences preferences;
  final String instruction;
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  final companion = KukerController();
  final scroll = ScrollController();
  final feedback = GlobalKey();
  final writing = TextEditingController();
  Attempt get a => widget.session;
  String get lang => widget.instruction;
  bool hint = false;
  @override
  void initState() {
    super.initState();
    if (!a.recap && a.item.kind == TaskKind.write && a.input.isNotEmpty) {
      writing.text = a.input.single;
    }
    widget.network?.addListener(_changed);
    _sync();
  }

  void _sync() =>
      companion.setOffline(widget.network?.value == LinkState.offline);
  void _changed() => setState(_sync);
  @override
  void dispose() {
    widget.network?.removeListener(_changed);
    companion.dispose();
    scroll.dispose();
    writing.dispose();
    super.dispose();
  }

  void save(VoidCallback change) =>
      setState(() => widget.preferences.update(change));
  void clear() {
    writing.clear();
    save(() => a.edit([]));
  }

  void resetView() {
    widget.audio.stop(Channel.speech);
    widget.audio.stop(Channel.effects);
    FocusScope.of(context).unfocus();
    writing.clear();
    hint = false;
    scroll.jumpTo(0);
  }

  Future<void> restart() async {
    final s = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(s.restart),
        content: Text(s.restartNote),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.restart),
          ),
        ],
      ),
    );
    if (mounted && yes == true) {
      resetView();
      generation++;
      save(a.restart);
      companion.react(Pose.idle);
    }
  }

  int generation = 0;
  VoidCallback action(VoidCallback callback) {
    final current = generation;
    return () {
      if (!mounted ||
          current != generation ||
          !identical(widget.preferences.attempt, a)) {
        return;
      }
      callback();
    };
  }

  void submit() {
    generation++;
    if (a.recap) {
      final outcome = a.finish();
      if (outcome != null) Navigator.pop(context, outcome);
      return;
    }
    if (a.checked) {
      resetView();
      if (a.correct) {
        save(a.advance);
        companion.react(Pose.idle);
      } else {
        save(a.retry);
        companion.react(Pose.thinking);
      }
      return;
    }
    FocusScope.of(context).unfocus();
    save(() => widget.preferences.revision.checkGuided(a));
    widget.audio.play(ClipId.tap);
    companion.react(a.correct ? Pose.happy : Pose.encourage);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = feedback.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(
          target,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final copy = lookupAppLocalizations(Locale(lang));
    final t = Theme.of(context);
    final text = t.textTheme;
    final lesson = a.lesson;
    final count = lesson.items.length;
    final step = a.recap ? count : a.index + 1;
    final title = a.recap ? s.recap : lesson.title.inLanguage(lang);
    return Scaffold(
      appBar: AppBar(
        title: NetworkLabel(widget.network?.value ?? LinkState.unknown),
        titleTextStyle: text.bodyMedium,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(14) > 20
            ? 100
            : 56,
        actions: [
          IconButton(
            tooltip: s.restart,
            onPressed: restart,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          padding: Space.inset,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListenableBuilder(
                    listenable: widget.preferences,
                    builder: (_, child) => widget.preferences.storageError
                        ? Semantics(
                            liveRegion: true,
                            child: Text(s.storageError),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      '$title · $step / $count',
                      style: text.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (a.index + (a.correct ? 1 : 0)) / count,
                    borderRadius: BorderRadius.circular(5),
                    minHeight: 6,
                  ),
                  const SizedBox(height: 8),
                  Text(s.unreviewed, style: text.bodySmall),
                  if (a.index == 0 || a.recap)
                    Text(
                      lesson.objective.goal.inLanguage(lang),
                      style: text.bodyLarge,
                    ),
                  Space.gap,
                  if (a.recap)
                    for (final e in lesson.items) ...[
                      Card(
                        child: Padding(
                          padding: Space.inset,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.model(lang), style: text.titleMedium),
                              Text(e.why.inLanguage(lang)),
                            ],
                          ),
                        ),
                      ),
                      Space.gap,
                    ]
                  else
                    ...exercise(a.item, s, copy, t),
                  Companion(
                    controller: companion,
                    outfit: widget.outfit,
                    compact: true,
                  ),
                  FilledButton(
                    onPressed: a.recap || a.checked || a.item.ready(a.input)
                        ? action(submit)
                        : null,
                    child: Text(
                      a.recap
                          ? s.finish
                          : !a.checked
                          ? s.check
                          : !a.correct
                          ? s.retry
                          : step == count
                          ? s.recap
                          : s.nextItem,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> exercise(
    Exercise e,
    AppLocalizations s,
    AppLocalizations copy,
    ThemeData t,
  ) {
    final chosen = a.input;
    return [
      ...exerciseInput(
        e,
        s,
        t,
        lang,
        writing,
        chosen,
        (v) => save(() => a.edit(v)),
        locked: a.checked,
        submit: action(submit),
      ),
      if (AudioCatalog.forItem(a.lesson, e) case final clip?)
        ClipControl(widget.audio, clip),
      if (!a.checked) ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: action(() {
                if (!hint && a.independent) save(a.revealHint);
                setState(() => hint = !hint);
              }),
              child: Text(s.showHint),
            ),
            TextButton(
              onPressed: chosen.isEmpty ? null : clear,
              child: Text(s.clearAnswer),
            ),
          ],
        ),
        if (hint)
          Semantics(liveRegion: true, child: Text(e.hint.inLanguage(lang))),
      ] else
        Padding(
          key: feedback,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.correct ? copy.positive : copy.correction,
                  style: t.textTheme.titleMedium,
                ),
                if (!a.correct) Text(e.hint.inLanguage(lang)),
                Text(
                  '${copy.model} · ${e.model(lang)}',
                  style: t.textTheme.bodyLarge,
                ),
                Text(e.why.inLanguage(lang)),
              ],
            ),
          ),
        ),
    ];
  }
}
