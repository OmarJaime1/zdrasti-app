import 'package:flutter/material.dart';
import 'assessment.dart';
import 'exercise_input.dart';
import 'kuker.dart';
import 'kuker_state.dart';
import 'l10n/app_localizations.dart';
import 'learning.dart';
import 'network.dart';
import 'preferences.dart';
import 'theme.dart';

class AssessmentPage extends StatefulWidget {
  const AssessmentPage({
    super.key,
    required this.preferences,
    required this.network,
    required this.review,
  });
  final Preferences preferences;
  final NetworkMonitor? network;
  final bool review;
  @override
  State<AssessmentPage> createState() => _AssessmentPageState();
}

class _AssessmentPageState extends State<AssessmentPage> {
  final companion = KukerController();
  final writing = TextEditingController();
  final scroll = ScrollController();
  Preferences get p => widget.preferences;
  late bool reviewing = widget.review;
  LinkState get link => widget.network?.value ?? LinkState.unknown;
  @override
  void initState() {
    super.initState();
    widget.network?.addListener(sync);
    companion.setOffline(link == LinkState.offline);
    final a = p.assessment;
    if (!reviewing &&
        a != null &&
        !a.recap &&
        a.item.kind == TaskKind.write &&
        a.input.isNotEmpty) {
      writing.text = a.input.single;
    }
  }

  void sync() =>
      setState(() => companion.setOffline(link == LinkState.offline));
  @override
  void dispose() {
    widget.network?.removeListener(sync);
    companion.dispose();
    writing.dispose();
    scroll.dispose();
    super.dispose();
  }

  void top() {
    FocusScope.of(context).unfocus();
    writing.clear();
    scroll.jumpTo(0);
  }

  Future<bool> confirm(String action, String note) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(action),
        content: Text(note),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx)!.cancelItem),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return mounted && yes == true;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final lang = p.instruction;
    final text = Theme.of(context).textTheme;
    final d = reviewing ? p.latest!.definition : p.assessment!.definition;
    return Scaffold(
      appBar: AppBar(
        title: NetworkLabel(link),
        titleTextStyle: text.bodyMedium,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(14) > 20
            ? 100
            : 56,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          padding: Space.inset,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ListenableBuilder(
                listenable: p,
                builder: (_, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (p.storageError)
                      Semantics(liveRegion: true, child: Text(s.storageError)),
                    Semantics(
                      header: true,
                      child: Text(
                        d.title.inLanguage(lang),
                        style: text.titleLarge,
                      ),
                    ),
                    Text(s.unreviewed, style: text.bodySmall),
                    Companion(
                      controller: companion,
                      outfit: p.outfit,
                      compact: true,
                    ),
                    if (reviewing)
                      ...results(p.latest!, s, text)
                    else
                      ...attempt(p.assessment!, s, text),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(s.toMap),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> attempt(
    AssessmentAttempt a,
    AppLocalizations s,
    TextTheme text,
  ) {
    final d = a.definition;
    final index = a.index;
    void lock({bool skip = false}) {
      if (index != a.index || a.recap) return;
      top();
      p.update(() => a.submit(skip: skip));
    }

    if (a.recap) {
      return [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(s.recap, style: text.titleLarge),
        ),
        Text('${s.answeredCount} · ${index - a.skipped}'),
        Text('${s.skipCount} · ${a.skipped}'),
        Text(s.practiceGoal(d.minimum, d.target, d.items.length)),
        Text(s.noCredit),
        Space.gap,
        FilledButton(
          onPressed: () async {
            if (await confirm(s.finalCheck, s.finishWarn)) {
              top();
              if (p.finishAssessment(a)) setState(() => reviewing = true);
            }
          },
          child: Text(s.finalCheck),
        ),
      ];
    }
    final e = a.item;
    return [
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          '${index + 1} / ${d.items.length}',
          style: text.titleMedium,
        ),
      ),
      LinearProgressIndicator(value: index / d.items.length),
      Space.gap,
      if (index == 0) ...[
        Text(d.instructions.inLanguage(p.instruction)),
        Text(s.practiceGoal(d.minimum, d.target, d.items.length)),
        Space.gap,
      ],
      ...exerciseInput(
        e,
        s,
        Theme.of(context),
        p.instruction,
        writing,
        a.input,
        (v) => p.update(() => a.edit(v)),
      ),
      TextButton(
        onPressed: a.input.isEmpty
            ? null
            : () {
                writing.clear();
                p.update(() => a.edit([]));
              },
        child: Text(s.clearAnswer),
      ),
      FilledButton(
        onPressed: e.ready(a.input) ? () => lock() : null,
        child: Text(s.lockAnswer),
      ),
      TextButton(
        onPressed: () async {
          if (await confirm(s.skipItem, s.skipWarn)) lock(skip: true);
        },
        child: Text(s.skipItem),
      ),
    ];
  }

  List<Widget> results(
    AssessmentResult result,
    AppLocalizations s,
    TextTheme text,
  ) {
    final lang = p.instruction;
    final copy = lookupAppLocalizations(Locale(lang));
    final d = result.definition;
    return [
      Semantics(
        liveRegion: true,
        header: true,
        child: Text(
          '${s.lastCheck} · ${result.count()} / ${d.items.length}',
          style: text.headlineSmall,
        ),
      ),
      Text(result.reached ? s.goalMet : s.goalNext, style: text.titleMedium),
      Text(s.practiceGoal(d.minimum, d.target, d.items.length)),
      Text(s.noCredit),
      if (p.assessment == null)
        FilledButton(
          onPressed: () {
            top();
            p.beginAssessment();
            setState(() => reviewing = false);
          },
          child: Text(s.tryForm),
        ),
      for (final l in d.lessons) ...[
        Space.gap,
        Text(
          '${d.skills[l.objective.id]!.inLanguage(lang)} · ${result.count(l.objective.id)} / ${d.perObjective}',
          style: text.titleMedium,
        ),
        if (result.recommendations.contains(l))
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(context, l.id),
            child: Text('${s.reviseLesson} · ${l.title.inLanguage(lang)}'),
          ),
      ],
      Space.gap,
      Semantics(
        header: true,
        child: Text(s.itemReview, style: text.titleLarge),
      ),
      for (final (i, q) in d.items.indexed)
        Card(
          child: Padding(
            padding: Space.inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1} · ${result.responses[i] == null
                      ? s.omitted
                      : result.correct(i)
                      ? copy.positive
                      : s.missed}',
                  style: text.titleMedium,
                ),
                if (q.exercise.context.isNotEmpty) Text(q.exercise.context),
                Text(q.exercise.prompt.inLanguage(lang)),
                Text(
                  '${s.yourAnswer} · ${response(q.exercise, result.responses[i], lang, s.omitted)}',
                ),
                Text(
                  '${copy.model} · ${q.exercise.model(lang)}',
                  style: text.titleMedium,
                ),
                Text(q.exercise.why.inLanguage(lang)),
              ],
            ),
          ),
        ),
    ];
  }

  String response(Exercise e, List<String>? values, String lang, String skip) {
    if (values == null) return skip;
    if (e.kind == TaskKind.write) return values.single;
    if (e.kind == TaskKind.match) {
      return [
        for (final (i, v) in values.indexed)
          '${e.stems[i]} – ${e.label(v, lang)}',
      ].join('\n');
    }
    return values.map((v) => e.label(v, lang)).join(' ');
  }
}
