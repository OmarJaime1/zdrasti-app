import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'rewards.dart';

extension AchievementText on Achievement {
  String title(AppLocalizations s) => switch (this) {
    Achievement.firstSteps => s.firstSteps,
    Achievement.findingFeet => s.findingFeet,
    Achievement.explorer => s.explorer,
  };
  String criterion(AppLocalizations s) => switch (this) {
    Achievement.firstSteps => s.firstStepsGoal,
    Achievement.findingFeet => s.findingFeetGoal,
    Achievement.explorer => s.explorerGoal,
  };
  IconData get icon => switch (this) {
    Achievement.firstSteps => Icons.directions_walk,
    Achievement.findingFeet => Icons.route_outlined,
    Achievement.explorer => Icons.emoji_events_outlined,
  };
}

class RewardTotals extends StatelessWidget {
  const RewardTotals(this.ledger, {super.key});
  final RewardLedger ledger;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Text(
              '${ledger.xp} ${s.xp}',
              style: t.textTheme.titleSmall?.copyWith(
                color: t.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        Text(
          '${s.achievements} · ${ledger.achievements.length}/${Achievement.values.length}',
          style: t.textTheme.labelLarge,
        ),
      ],
    );
  }
}

class RewardNotice extends StatelessWidget {
  const RewardNotice(this.gain, this.dismiss, {super.key});
  final RewardGain gain;
  final VoidCallback dismiss;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final summary = [
      '+${gain.xp} ${s.xp}',
      for (final badge in gain.achievements) badge.title(s),
      if (gain.gold) '${s.goldSash} · ${s.unlocked}',
    ].join(' · ');
    return Card(
      color: t.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
        child: Row(
          children: [
            Icon(Icons.stars_rounded, color: t.colorScheme.secondary),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Text(summary, style: t.textTheme.titleMedium),
              ),
            ),
            IconButton(
              onPressed: dismiss,
              tooltip: s.rewardClose,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
