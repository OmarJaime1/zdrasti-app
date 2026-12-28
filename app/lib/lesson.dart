import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'l10n/app_localizations.dart';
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
    required this.preferences,
    required this.instruction,
    required this.outfit,
    required this.network,
  });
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
      save(a.restart);
      companion.react(Pose.idle);
    }
  }

  void submit() {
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
    save(a.check);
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
                        ? submit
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
    final single = e.kind == TaskKind.choice;
    final match = e.kind == TaskKind.match;
    final order = e.kind == TaskKind.order;
    final colors = t.colorScheme;
    return [
      if (e.context.isNotEmpty) ...[
        Card(
          child: Padding(
            padding: Space.inset,
            child: Text(
              e.context,
              locale: const Locale('bg'),
              style: t.textTheme.headlineSmall,
            ),
          ),
        ),
        Space.gap,
      ],
      Text(e.prompt.inLanguage(lang), style: t.textTheme.titleMedium),
      Space.gap,
      if (match)
        for (final (i, word) in e.stems.indexed)
          Semantics(
            liveRegion: true,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              selected: i == chosen.length,
              leading: Icon(
                i == chosen.length
                    ? Icons.arrow_forward
                    : i < chosen.length
                    ? Icons.link
                    : Icons.more_horiz,
              ),
              title: Text(word),
              subtitle: i < chosen.length
                  ? Text(e.label(chosen[i], lang))
                  : null,
            ),
          ),
      if (order)
        Card(
          child: Padding(
            padding: Space.inset,
            child: Semantics(
              liveRegion: true,
              child: Text(
                chosen.isEmpty
                    ? '…'
                    : chosen.map((x) => e.label(x, lang)).join(' '),
                style: t.textTheme.titleMedium,
              ),
            ),
          ),
        ),
      if (e.kind == TaskKind.write)
        TextField(
          controller: writing,
          readOnly: a.checked,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[^\r\n]')),
            TextInputFormatter.withFunction(
              (oldValue, newValue) =>
                  newValue.text.length <= inputLimit ? newValue : oldValue,
            ),
          ],
          decoration: InputDecoration(
            labelText: s.written,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => save(() => a.edit([v])),
          onSubmitted: (_) {
            if (!a.checked && e.ready(a.input)) submit();
          },
        )
      else
        for (final o in e.options)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              selected: chosen.contains(o.id),
              child: OutlinedButton(
                key: ValueKey(o.id),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 52),
                  padding: Space.inset,
                  disabledForegroundColor: colors.onSurface,
                  backgroundColor: chosen.contains(o.id)
                      ? colors.primaryContainer
                      : colors.surfaceContainerLow,
                ),
                onPressed: a.checked || (!single && chosen.contains(o.id))
                    ? null
                    : () => save(() => a.edit([if (!single) ...chosen, o.id])),
                child: Row(
                  children: [
                    Icon(
                      chosen.contains(o.id)
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(o.label.inLanguage(lang))),
                  ],
                ),
              ),
            ),
          ),
      if (!a.checked) ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => setState(() => hint = !hint),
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
