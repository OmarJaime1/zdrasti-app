import 'package:flutter/material.dart';
import 'destinations.dart';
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

class Kuker extends StatelessWidget {
  const Kuker({super.key, required this.preferences, required this.controller});
  final Preferences preferences;
  final KukerController controller;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final outfit = preferences.outfit;
    final labels = {
      Variant.cream: s.creamFur,
      Variant.cocoa: s.cocoaFur,
      Variant.red: s.redSash,
      Variant.teal: s.tealSash,
      Variant.none: s.bareHead,
      Variant.hat: s.greenHat,
    };
    final gold = outfit.sash == Variant.sofiaGold;
    final unlocked = preferences.rewards.ownsGold;
    final goldState = gold
        ? s.equipped
        : unlocked
        ? s.unlocked
        : s.goldLocked;
    final controls = {
      Pose.wave: s.waveAction,
      Pose.happy: s.happyAction,
      Pose.encourage: s.encourageAction,
      Pose.thinking: s.thinkAction,
      Pose.idle: s.resetAction,
    };
    final preview = Card(
      child: Padding(
        padding: Space.inset,
        child: Companion(controller: controller, outfit: outfit),
      ),
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: Space.inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.playground, style: t.textTheme.titleLarge),
                Space.gap,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in controls.entries)
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => controller.react(entry.key),
                        child: Text(entry.value),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Space.gap,
        Card(
          child: Padding(
            padding: Space.inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.outfitPreview, style: t.textTheme.titleLarge),
                for (final entry in {
                  Slot.fur: s.furSlot,
                  Slot.sash: s.sashSlot,
                  Slot.head: s.headSlot,
                }.entries) ...[
                  Space.gap,
                  Text(entry.value, style: t.textTheme.titleMedium),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final item in labels.entries.where(
                        (e) => e.key.slot == entry.key,
                      ))
                        ChoiceChip(
                          key: ValueKey(item.key.id),
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          showCheckmark: true,
                          label: Text(item.value),
                          selected: outfit.at(entry.key) == item.key,
                          onSelected: (_) => preferences.equip(item.key),
                        ),
                    ],
                  ),
                  if (entry.key == Slot.sash) ...[
                    Space.gap,
                    const Divider(),
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium,
                          color: Color(0xffbf8210),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${s.goldSash} · $goldState',
                            style: t.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    if (!unlocked) Text(s.goldHint),
                    OutlinedButton.icon(
                      key: ValueKey(Variant.sofiaGold.id),
                      onPressed: unlocked && !gold
                          ? () => preferences.equip(Variant.sofiaGold)
                          : null,
                      icon: Icon(
                        gold
                            ? Icons.check_circle
                            : unlocked
                            ? Icons.checkroom
                            : Icons.lock_outline,
                      ),
                      label: Text(
                        gold
                            ? s.equipped
                            : unlocked
                            ? s.goldEquip
                            : s.goldLocked,
                      ),
                    ),
                  ],
                ],
                ListenableBuilder(
                  listenable: controller,
                  builder: (_, child) => controller.offline
                      ? Text(s.capHint)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
        Planned(Icons.checkroom, s.wardrobe),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth >= 680
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: preview),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: actions),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [preview, Space.gap, actions],
            ),
    );
  }
}
