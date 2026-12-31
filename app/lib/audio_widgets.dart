import 'package:flutter/material.dart';
import 'audio_catalog.dart';
import 'audio_controller.dart';
import 'l10n/app_localizations.dart';
import 'learning.dart';
import 'theme.dart';

class ClipControl extends StatelessWidget {
  const ClipControl(this.audio, this.clip, {super.key});
  final AudioController audio;
  final ClipId clip;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: audio,
      builder: (_, _) {
        final status = audio.status(clip);
        final active = status == Playback.loading || status == Playback.playing;
        final label = switch (clip.channel) {
          Channel.music => s.playBreeze,
          Channel.effects => s.playEffect,
          Channel.speech => s.listenClip,
        };
        final disabled = audio.level(clip.channel) <= 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (clip.channel == Channel.speech)
              Text(s.draftVoice, style: Theme.of(context).textTheme.bodySmall),
            OutlinedButton(
              key: ValueKey('play.${clip.id}'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: disabled
                  ? null
                  : () => active ? audio.stop(clip.channel) : audio.play(clip),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(active ? Icons.stop : Icons.volume_up_outlined),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      active ? s.stopSound : label,
                      semanticsLabel: active
                          ? '${s.stopSound} · $label'
                          : label,
                    ),
                  ),
                ],
              ),
            ),
            if (disabled || status != Playback.stopped)
              Semantics(
                liveRegion: true,
                child: Text(
                  disabled
                      ? s.silentChannel
                      : switch (status) {
                          Playback.error => s.audioFailed,
                          Playback.loading => s.soundLoading,
                          Playback.playing => s.playingSound,
                          Playback.stopped => '',
                        },
                ),
              ),
          ],
        );
      },
    );
  }
}

class ListeningPractice extends StatefulWidget {
  const ListeningPractice(this.audio, {super.key});
  final AudioController audio;
  @override
  State<ListeningPractice> createState() => _ListeningPracticeState();
}

class _ListeningPracticeState extends State<ListeningPractice> {
  int index = 0;
  bool textMode = false;
  String? chosen;
  void advance() {
    widget.audio.stop(Channel.speech);
    setState(() {
      index = (index + 1) % meanings.length;
      textMode = false;
      chosen = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final lang = widget.audio.preferences.instruction;
    final copy = lookupAppLocalizations(Locale(lang));
    final clip = meanings.keys.elementAt(index);
    final e = listeningExercise(clip);
    final done = chosen != null;
    return Card(
      child: Padding(
        padding: Space.inset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                s.listenPractice,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Text(s.listenNote),
            Space.gap,
            Text('${index + 1} / ${meanings.length}'),
            ClipControl(widget.audio, clip),
            if (textMode || done)
              Semantics(
                liveRegion: true,
                child: Text(
                  clip.transcript!,
                  locale: const Locale('bg'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              )
            else
              TextButton(
                onPressed: () => setState(() => textMode = true),
                child: Text(s.readInstead),
              ),
            Text(e.prompt.inLanguage(lang)),
            for (final option in e.options)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  selected: chosen == option.id,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      disabledForegroundColor: Theme.of(
                        context,
                      ).colorScheme.onSurface,
                    ),
                    onPressed: done
                        ? null
                        : () => setState(() => chosen = option.id),
                    child: Text(option.label.inLanguage(lang)),
                  ),
                ),
              ),
            if (done) ...[
              Space.gap,
              Semantics(
                liveRegion: true,
                child: Text(
                  '${e.correct([chosen!]) ? copy.positive : copy.model} · ${e.model(lang)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton(
                onPressed: advance,
                child: Text(
                  index + 1 == meanings.length ? s.repeatSet : s.nextItem,
                ),
              ),
            ] else
              TextButton(onPressed: advance, child: Text(s.skipClip)),
          ],
        ),
      ),
    );
  }
}
