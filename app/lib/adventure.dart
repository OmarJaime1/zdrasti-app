import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'map_graph.dart';
import 'map_view.dart';
import 'preferences.dart';
import 'theme.dart';

class Adventure extends StatefulWidget {
  const Adventure({
    super.key,
    required this.preferences,
    required this.navigate,
    required this.onLesson,
    required this.offline,
  });
  final Preferences preferences;
  final ValueChanged<Region> navigate;
  final VoidCallback? onLesson;
  final bool offline;
  @override
  State<Adventure> createState() => _AdventureState();
}

class _AdventureState extends State<Adventure> {
  bool list = false;
  int jump = 0;
  final detailKey = GlobalKey();
  Preferences get p => widget.preferences;

  void select(Stop node, {bool snap = false}) {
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(s.resetMap),
        content: Text(s.resetNote),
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
    if (mounted && confirmed == true) {
      list = false;
      jump++;
      p.update(() {
        p.progress = const MapProgress();
        p.attempt = null;
      });
      Scrollable.ensureVisible(context, alignment: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final progress = p.progress;
    final region = progress.region;
    final node = progress.current;
    final names = {
      Region.country: s.country,
      Region.world: s.world,
      Region.chapter: s.city,
    };
    final status = progress.status(node);
    final description = switch (node.copy) {
      CopyKey.a1 => s.gateway,
      CopyKey.sofia => s.chapter,
      CopyKey.metro => widget.onLesson == null ? s.packMissing : s.estimate,
      CopyKey.tram => status == Availability.locked ? s.tramLocked : s.tramNote,
      CopyKey.guardian =>
        status == Availability.locked ? s.guardianLocked : s.guardianNote,
      CopyKey.dog => s.dogNote,
      _ => s.upcoming,
    };
    final action = switch (node.kind) {
      StopKind.gateway => s.openWorld,
      StopKind.city => s.openCity,
      StopKind.lesson =>
        status == Availability.completed ? s.replaySample : s.startSample,
      StopKind.checkpoint =>
        status == Availability.available ? s.testComplete : null,
      _ => null,
    };
    void activate() {
      if (!p.progress.eligible(node)) return;
      if (node.destination != null) {
        widget.navigate(node.destination!);
      } else if (node.kind == StopKind.lesson) {
        widget.onLesson?.call();
      } else if (node.kind == StopKind.checkpoint) {
        p.update(() => p.progress = p.progress.complete(node.id));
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
            Text(description),
            if (progress.eligible(node) && action != null) ...[
              Space.gap,
              FilledButton(
                onPressed:
                    node.kind == StopKind.lesson && widget.onLesson == null
                    ? null
                    : activate,
                child: Text(action),
              ),
            ],
          ],
        ),
      ),
    );
    final next = p.attempt != null && widget.onLesson != null
        ? atlas.nodes[metroId]!
        : progress.next;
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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            controls,
            FilledButton(
              onPressed: next.kind == StopKind.lesson && widget.onLesson == null
                  ? null
                  : () {
                      if (next.kind == StopKind.lesson) {
                        widget.onLesson?.call();
                      } else {
                        select(next, snap: true);
                      }
                    },
              child: Text(
                next.kind == StopKind.guardian ? s.seeGuardian : s.resume,
              ),
            ),
          ],
        ),
        Space.gap,
        LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 780;
            final viewport = MapView(
              key: ValueKey((region, jump)),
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
