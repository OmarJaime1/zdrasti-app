import 'package:flutter/material.dart';
import 'destinations.dart';
import 'l10n/app_localizations.dart';
import 'scene.dart';
import 'theme.dart';

class Adventure extends StatelessWidget {
  const Adventure({
    super.key,
    required this.level,
    required this.onLevel,
    required this.onLesson,
    required this.winter,
  });
  final int level;
  final ValueChanged<int> onLevel;
  final VoidCallback onLesson;
  final bool winter;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final names = [s.country, s.world, s.city];
    final preview = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.sample,
              style: t.textTheme.labelLarge?.copyWith(
                color: t.colorScheme.secondary,
              ),
            ),
            Space.gap,
            Text(s.directions, style: t.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(s.estimate),
            Space.gap,
            FilledButton(
              onPressed: onLesson,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [Text(s.resume), const Icon(Icons.arrow_forward)],
              ),
            ),
          ],
        ),
      ),
    );
    final scene = Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2.6,
            child: CustomPaint(
              painter: SofiaScene(
                winter: winter,
                dark: t.brightness == Brightness.dark,
              ),
            ),
          ),
          Padding(
            padding: Space.inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(names[level], style: t.textTheme.titleLarge),
                Text(s.art),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (level > 0) BackButton(onPressed: () => onLevel(level - 1)),
            for (int i = 0; i <= level; i++) ...[
              if (i > 0) const Icon(Icons.chevron_right, size: 18),
              if (i == level)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(names[i], style: t.textTheme.titleMedium),
                )
              else
                TextButton(onPressed: () => onLevel(i), child: Text(names[i])),
            ],
          ],
        ),
        Space.gap,
        if (level < 2) ...[
          Card(
            child: ListTile(
              contentPadding: Space.inset,
              title: Text(names[level + 1]),
              subtitle: Text(level == 0 ? s.gateway : s.chapter),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onLevel(level + 1),
            ),
          ),
          Space.gap,
        ],
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 740
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: scene),
                    const SizedBox(width: 20),
                    Expanded(flex: 2, child: preview),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [scene, Space.gap, preview],
                ),
        ),
        if (level == 2) ...[
          const SizedBox(height: 24),
          Text(s.lessons, style: t.textTheme.titleLarge),
          Planned(Icons.waving_hand_outlined, s.greetings),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.subway_outlined,
                color: t.colorScheme.primary,
              ),
              title: Text(s.directions),
              subtitle: Text(s.prototype),
              trailing: const Icon(Icons.chevron_right),
              onTap: onLesson,
            ),
          ),
          Planned(Icons.tram_outlined, s.transport),
        ],
      ],
    );
  }
}
