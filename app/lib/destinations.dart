import 'package:flutter/material.dart';
import 'reward_widgets.dart';
import 'rewards.dart';
import 'map_view.dart';
import 'map_graph.dart';
import 'l10n/app_localizations.dart';
import 'preferences.dart';
import 'theme.dart';

class Planned extends StatelessWidget {
  const Planned(this.icon, this.label, {super.key});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.secondary),
        title: Text(label),
        subtitle: Text(AppLocalizations.of(context)!.planned),
      ),
    ),
  );
}

class Study extends StatelessWidget {
  const Study({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.free),
        Planned(Icons.chat_bubble_outline, s.phrases),
        Planned(Icons.translate, s.alphabet),
        Planned(Icons.auto_stories_outlined, s.grammar),
        Planned(Icons.history, s.review),
      ],
    );
  }
}

class Teacher extends StatelessWidget {
  const Teacher({super.key, required this.onStudy});
  final VoidCallback onStudy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: Space.inset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            Space.gap,
            Text(s.premium, style: Theme.of(context).textTheme.titleLarge),
            Space.gap,
            Text(s.teacherInfo),
            Space.gap,
            FilledButton(onPressed: onStudy, child: Text(s.goStudy)),
          ],
        ),
      ),
    );
  }
}

class Profile extends StatelessWidget {
  const Profile({super.key, required this.p});
  final Preferences p;

  Widget options<T>(
    String title,
    T value,
    Map<T, String> choices,
    ValueChanged<T> select,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title),
      Wrap(
        spacing: 8,
        children: [
          for (final entry in choices.entries)
            ChoiceChip(
              label: Text(entry.value),
              selected: value == entry.key,
              onSelected: (_) => p.update(() => select(entry.key)),
            ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final languages = {'en': s.english, 'es': s.spanish};
    Widget group(String name, List<Widget> items) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: Space.inset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleLarge),
              for (final item in items) ...[Space.gap, item],
            ],
          ),
        ),
      ),
    );
    Widget toggle(String title, bool value, ValueChanged<bool> select) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          value: value,
          onChanged: (v) => p.update(() => select(v)),
        );
    Widget volume(String title, double value, ValueChanged<double> select) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Semantics(
              label: title,
              child: Slider(
                value: value,
                divisions: 10,
                onChanged: (v) => p.update(() => select(v)),
              ),
            ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        group(s.progress, [
          RewardTotals(p.rewards),
          Text(s.rewardNote),
          for (final badge in Achievement.values)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(badge.icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${badge.title(s)} · ${p.rewards.achievements.contains(badge) ? s.earned : s.locked}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(badge.criterion(s)),
                    ],
                  ),
                ),
              ],
            ),
          const Divider(),
          Text(
            s.currentChapter,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            '${s.draftRoute} · ${p.progress.count}/5\n${s.guardian} · ${p.progress.status(atlas.nodes[guardianId]!).label(s)}',
          ),
        ]),
        group(s.languages, [
          options(s.interface, p.ui, languages, (v) => p.ui = v),
          options(
            s.instruction,
            p.instruction,
            languages,
            (v) => p.instruction = v,
          ),
        ]),
        group(s.appearance, [
          options(s.appearance, p.mode, {
            ThemeMode.system: s.system,
            ThemeMode.light: s.light,
            ThemeMode.dark: s.dark,
          }, (v) => p.mode = v),
          toggle(s.winter, p.winter, (v) => p.winter = v),
          options(s.motion, p.motion, {
            Motion.system: s.system,
            Motion.on: s.onLabel,
            Motion.off: s.offLabel,
          }, (v) => p.motion = v),
        ]),
        group(s.audio, [
          Text(s.audioNote),
          volume(s.music, p.music, (v) => p.music = v),
          toggle(s.muteMusic, p.muteMusic, (v) => p.muteMusic = v),
          volume(s.effects, p.effects, (v) => p.effects = v),
          toggle(s.muteEffects, p.muteEffects, (v) => p.muteEffects = v),
        ]),
      ],
    );
  }
}
