import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'map_graph.dart';
import 'map_view.dart';
import 'preferences.dart';
import 'course.dart';
import 'learning.dart';
import 'theme.dart';
import 'rewards.dart';
import 'reward_widgets.dart';

class Adventure extends StatefulWidget {
  const Adventure({
    super.key,
    required this.preferences,
    required this.navigate,
    required this.resumeSaved,
    required this.onLesson,
    required this.onCheck,
    required this.offline,
    required this.gain,
    required this.dismissGain,
  });
  final Preferences preferences;
  final ValueChanged<Region> navigate;
  final VoidCallback resumeSaved;
  final ValueChanged<Stop>? onLesson;
  final ValueChanged<bool> onCheck;
  final bool offline;
  final RewardGain? gain;
  final VoidCallback dismissGain;
  @override
  State<Adventure> createState() => _AdventureState();
}

class _AdventureState extends State<Adventure> {
  bool list = false;
  int jump = 0;
  final detailKey = GlobalKey();
  Preferences get p => widget.preferences;

  void select(Stop node, {bool snap = false}) {
    if (widget.gain != null) widget.dismissGain();
    if (snap) jump++;
    p.update(() => p.progress = p.progress.select(node));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final details = detailKey.currentContext;
      if (details != null) {
        Scrollable.ensureVisible(
          details,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Future<void> reset() async {
    final s = AppLocalizations.of(context)!;
    final progress = p.progress;
    final city = progress.isPlovdiv ? s.plovdiv : s.city;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('${s.resetMap} · $city'),
        content: Text(progress.isPlovdiv ? s.resetPlovdiv : s.resetNote),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirmReset),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true && identical(progress, p.progress)) {
      widget.dismissGain();
      list = false;
      jump++;
      p.resetChapter();
      Scrollable.ensureVisible(context, alignment: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final progress = p.progress;
    final region = progress.region;
    final pl = progress.isPlovdiv;
    final saved = graphForLesson(p.attempt?.lesson.id);
    final local = progress.graph.stopFor(p.attempt?.lesson.id);
    final savedElsewhere = saved != null && saved != progress.graph;
    final node = progress.current;
    final names = {
      Region.country: s.country,
      Region.world: s.world,
      Region.chapter: pl ? s.plovdiv : s.city,
    };
    final status = progress.status(node);
    final description = switch (node.copy) {
      CopyKey.a1 => s.gateway,
      CopyKey.sofia => s.sofiaIntro,
      CopyKey.plovdiv => s.plovdivIntro,
      CopyKey.numbers ||
      CopyKey.prices ||
      CopyKey.shop ||
      CopyKey.cafe ||
      CopyKey.hello ||
      CopyKey.park ||
      CopyKey.food ||
      CopyKey.tram ||
      CopyKey.metro =>
        widget.onLesson == null
            ? s.packMissing
            : status == Availability.locked
            ? '${s.beforeStop} · ${progress.graph.nodes[node.from]!.title(s)}'
            : course.lessons[node.content]!.objective.goal.inLanguage(
                p.instruction,
              ),
      CopyKey.culture => s.cultureNote,
      CopyKey.guardian =>
        pl
            ? (status == Availability.locked ? s.marketLocked : s.marketNote)
            : status == Availability.locked
            ? s.guardianLocked
            : s.guardianNote,
      CopyKey.dog => s.dogNote,
      _ => s.upcoming,
    };
    final action = switch (node.kind) {
      StopKind.gateway => s.openWorld,
      StopKind.city =>
        node.copy == CopyKey.plovdiv ? s.openPlovdiv : s.openCity,
      StopKind.lesson =>
        status == Availability.completed ? s.replaySample : s.startSample,
      StopKind.guardian =>
        status == Availability.completed ? s.replayGuardian : s.startGuardian,
      _ => null,
    };
    void activate() {
      if (!p.progress.eligible(node)) return;
      if (node.destination != null) {
        widget.navigate(node.destination!);
      } else if (node.completable) {
        widget.onLesson?.call(node);
      }
    }

    final details = Card(
      key: detailKey,
      child: Padding(
        padding: Space.inset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(status.icon, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(status.label(s), style: t.textTheme.labelLarge),
                ),
              ],
            ),
            Space.gap,
            Semantics(
              liveRegion: true,
              header: true,
              child: Text(node.title(s), style: t.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            if (node.copy == CopyKey.sofia)
              Text(s.chapter, style: t.textTheme.titleMedium),
            Text(description),
            if (progress.eligible(node) && action != null) ...[
              Space.gap,
              FilledButton(
                onPressed: node.completable && widget.onLesson == null
                    ? null
                    : activate,
                child: Text(action),
              ),
              if (node.kind == StopKind.guardian &&
                  progress.graph.chapter.assessment != null &&
                  p.canAssess &&
                  widget.onLesson != null) ...[
                const Divider(height: 32),
                Text(s.noCredit),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => widget.onCheck(false),
                  child: Text(
                    p.assessment != null
                        ? s.resumeCheck
                        : p.latest != null
                        ? s.tryForm
                        : s.startCheck,
                  ),
                ),
                if (p.latest != null)
                  TextButton(
                    onPressed: () => widget.onCheck(true),
                    child: Text(s.lastCheck),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
    final next = local ?? progress.next;
    final controls = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (region != Region.country)
          BackButton(
            onPressed: () => widget.navigate(
              region == Region.chapter ? Region.world : Region.country,
            ),
          ),
        for (final r in Region.values.where(
          (r) => r.index <= region.index,
        )) ...[
          if (r != Region.country) const Icon(Icons.chevron_right, size: 18),
          if (r == region)
            Text(names[r]!, style: t.textTheme.titleMedium)
          else
            TextButton(
              onPressed: () => widget.navigate(r),
              child: Text(names[r]!),
            ),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onLesson == null) Text(s.packMissing),
        if (p.legacyDemo != null && progress.done.isEmpty) Text(s.archived),
        RewardTotals(p.rewards),
        if (widget.gain case final gain?)
          RewardNotice(gain, widget.dismissGain),
        if (progress.finished && region == Region.chapter)
          Card(
            color: t.colorScheme.primaryContainer,
            child: Padding(
              padding: Space.inset,
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 40,
                    color: t.colorScheme.primary,
                  ),
                  Semantics(
                    liveRegion: true,
                    header: true,
                    child: Text(
                      pl ? s.marketVictory : s.victory,
                      style: t.textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    pl ? s.marketCelebrate : s.celebrate,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        Text(
          '${pl ? s.marketRoute : s.draftRoute} · ${progress.count}/${progress.total}   |   ${s.guardian} · ${progress.status(progress.guardian).label(s)}',
          style: t.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            controls,
            if (savedElsewhere || saved != null && region == Region.world)
              OutlinedButton.icon(
                onPressed: widget.onLesson == null ? null : widget.resumeSaved,
                icon: const Icon(Icons.bookmark_outline),
                label: Text(
                  '${s.savedLesson} · ${saved == atlas ? s.city : s.plovdiv}',
                ),
              ),
            if (region != Region.world || saved == null || savedElsewhere)
              FilledButton(
                onPressed: widget.onLesson == null
                    ? null
                    : () => widget.onLesson!(next),
                child: Text(
                  progress.finished && local == null
                      ? (pl ? s.revisitPlovdiv : s.replayChapter)
                      : s.resume,
                ),
              ),
          ],
        ),
        Space.gap,
        LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 780;
            final viewport = MapView(
              key: ValueKey((
                region,
                region == Region.chapter ? progress.graph.chapter.id : null,
                jump,
              )),
              progress: progress,
              outfit: p.outfit,
              offline: widget.offline,
              winter: p.winter,
              list: list,
              toggle: () => setState(() => list = !list),
              select: select,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: viewport),
                  const SizedBox(width: 16),
                  Expanded(child: details),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [viewport, Space.gap, details],
            );
          },
        ),
        Space.gap,
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: reset, child: Text(s.resetMap)),
        ),
      ],
    );
  }
}
