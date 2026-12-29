import 'package:flutter/material.dart';
import 'reward_widgets.dart';
import 'kuker_art.dart';
import 'kuker_state.dart';
import 'l10n/app_localizations.dart';
import 'preferences.dart';
import 'theme.dart';

String poseLabel(AppLocalizations s, Pose pose) => switch (pose) {
  Pose.idle => s.idlePose,
  Pose.wave => s.wavePose,
  Pose.happy => s.happyPose,
  Pose.encourage => s.encouragePose,
  Pose.thinking => s.thinkingPose,
  Pose.sleepy => s.sleepyPose,
  Pose.wake => s.wakePose,
};

class Companion extends StatelessWidget {
  const Companion({
    super.key,
    required this.controller,
    required this.outfit,
    this.compact = false,
  });
  final KukerController controller;
  final Outfit outfit;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final label = poseLabel(s, controller.pose);
        final art = Semantics(
          image: true,
          label: s.kukerDescription,
          child: SizedBox.square(
            dimension: compact ? 78 : 240,
            child: KukerArt(
              pose: controller.pose,
              outfit: outfit,
              cap: controller.offline,
              reduced: MediaQuery.disableAnimationsOf(context),
              sequence: controller.sequence,
            ),
          ),
        );
        final status = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: t.textTheme.titleMedium,
              ),
            ),
          ],
        );
        if (compact) {
          return Row(
            children: [
              art,
              const SizedBox(width: 8),
              Expanded(child: status),
            ],
          );
        }
        return Column(
          children: [
            Text(s.companion, style: t.textTheme.titleMedium),
            art,
            status,
          ],
        );
      },
    );
  }
}

class Kuker extends StatefulWidget {
  const Kuker({super.key, required this.preferences, required this.controller});
  final Preferences preferences;
  final KukerController controller;
  @override
  State<Kuker> createState() => _KukerState();
}

class _KukerState extends State<Kuker> {
  Variant? candidate;
  Collection? collection;
  Slot? slot;
  final previewKey = GlobalKey();
  final cancelFocus = FocusNode();
  @override
  void dispose() {
    cancelFocus.dispose();
    super.dispose();
  }

  void tryOn(Variant v) {
    setState(() => candidate = v);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || candidate != v) return;
      cancelFocus.requestFocus();
      Scrollable.ensureVisible(previewKey.currentContext!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final p = widget.preferences;
    final current = candidate;
    final shown = current == null ? p.outfit : p.outfit.preview(current);
    final labels = {
      Slot.fur: s.furSlot,
      Slot.sash: s.sashSlot,
      Slot.head: s.headSlot,
    };
    String status(Variant v) => p.outfit.at(v.slot) == v
        ? s.equipped
        : v.owned(p.rewards)
        ? s.unlocked
        : s.locked;
    final preview = Card(
      key: previewKey,
      child: Padding(
        padding: Space.inset,
        child: Column(
          children: [
            Companion(controller: widget.controller, outfit: shown),
            ListenableBuilder(
              listenable: widget.controller,
              builder: (_, _) => widget.controller.offline
                  ? Text(s.capHint)
                  : const SizedBox.shrink(),
            ),
            Space.gap,
            if (current != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  '${s.previewItem} · ${current.copy(s).$1} · ${status(current)}',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (current.slot == Slot.head && current != Variant.none) ...[
                Text(s.staticView),
                _Sample(current, shown),
              ],
              if (!current.owned(p.rewards))
                Text(current.requires!.criterion(s)),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed:
                        current.owned(p.rewards) &&
                            p.outfit.at(current.slot) != current
                        ? () {
                            p.equip(current);
                            setState(() => candidate = null);
                          }
                        : null,
                    child: Text(s.applyItem),
                  ),
                  TextButton(
                    focusNode: cancelFocus,
                    onPressed: () => setState(() => candidate = null),
                    child: Text(s.cancelItem),
                  ),
                ],
              ),
            ] else
              Text(s.tryHint, textAlign: TextAlign.center),
          ],
        ),
      ),
    );

    final items = Catalog.browse(collection: collection, slot: slot);
    final catalog = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.wardrobe, style: theme.textTheme.headlineSmall),
        _Filters<Collection>(s.collectionFilter, collection, {
          for (final c in Collection.values) c: c.label(s),
        }, (v) => setState(() => collection = v)),
        _Filters<Slot>(
          s.categoryFilter,
          slot,
          labels,
          (v) => setState(() => slot = v),
        ),
        if (collection != null || slot != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() {
                collection = null;
                slot = null;
              }),
              child: Text(s.resetFilters),
            ),
          ),
        if (items.isEmpty) Text(s.emptySet),
        if (items.any((v) => v.collection == Collection.seasonal))
          Text(s.seasonNote),
        Space.gap,
        for (final v in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              key: ValueKey(v.id),
              style: OutlinedButton.styleFrom(
                backgroundColor: v == current
                    ? theme.colorScheme.secondaryContainer
                    : theme.colorScheme.surface,
                foregroundColor: v == current
                    ? theme.colorScheme.onSecondaryContainer
                    : theme.colorScheme.onSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.all(12),
              ),
              onPressed: () => tryOn(v),
              child: Row(
                children: [
                  _Sample(v, p.outfit.preview(v)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.copy(s).$1, style: theme.textTheme.titleMedium),
                        Text(v.copy(s).$2),
                        Text('${v.collection.label(s)} · ${labels[v.slot]}'),
                        Row(
                          children: [
                            Icon(
                              !v.owned(p.rewards)
                                  ? Icons.lock_outline
                                  : p.outfit.at(v.slot) == v
                                  ? Icons.check_circle
                                  : Icons.checkroom,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(child: Text(status(v))),
                          ],
                        ),
                        if (!v.owned(p.rewards)) Text(v.requires!.criterion(s)),
                        if (v == current) Text(s.previewItem),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ExpansionTile(
          title: Text(s.playground),
          tilePadding: EdgeInsets.zero,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in {
                  Pose.wave: s.waveAction,
                  Pose.happy: s.happyAction,
                  Pose.encourage: s.encourageAction,
                  Pose.thinking: s.thinkAction,
                  Pose.idle: s.resetAction,
                }.entries)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => widget.controller.react(e.key),
                    child: Text(e.value),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth >= 680
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: preview),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: catalog),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [preview, Space.gap, catalog],
            ),
    );
  }
}

class _Filters<T extends Enum> extends StatelessWidget {
  const _Filters(this.title, this.selected, this.options, this.onSelect);
  final String title;
  final T? selected;
  final Map<T, String> options;
  final ValueChanged<T?> onSelect;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Space.gap,
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final value in <T?>[null, ...options.keys])
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                backgroundColor: selected == value
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                foregroundColor: selected == value
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : null,
              ),
              onPressed: () => onSelect(value),
              child: Semantics(
                selected: selected == value,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    if (selected == value) const Icon(Icons.check, size: 18),
                    Text(
                      options[value] ?? AppLocalizations.of(context)!.allItems,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

class _Sample extends StatelessWidget {
  const _Sample(this.item, this.outfit);
  final Variant item;
  final Outfit outfit;
  @override
  Widget build(BuildContext context) {
    if (item.slot == Slot.head && item != Variant.none) {
      return CustomPaint(
        size: const Size(52, 48),
        painter: HeadwearSample(outfit),
      );
    }
    if (item == Variant.none) return const Icon(Icons.block, size: 40);
    final color = switch (item) {
      Variant.cream => 0xfffff8dd,
      Variant.cocoa => 0xffc98453,
      Variant.red => 0xffc43637,
      Variant.teal => 0xff167d79,
      Variant.sofiaGold => 0xffffbf38,
      Variant.spring => 0xffbf2140,
      _ => 0,
    };
    return Container(
      width: 44,
      height: 36,
      decoration: BoxDecoration(
        color: Color(color),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(item.slot == Slot.fur ? 24 : 8),
      ),
      child: item.slot == Slot.sash
          ? Icon(
              item == Variant.spring ? Icons.waves : Icons.diamond_outlined,
              color: item == Variant.sofiaGold ? Colors.brown : Colors.white,
            )
          : null,
    );
  }
}
