import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'theme.dart';
import 'map_graph.dart';
import 'kuker.dart';
import 'network.dart';
import 'kuker_state.dart';

// Unreviewed preview content. Only the answer ID and step live in memory.
abstract final class Directions {
  static const id = directionsContent;
  static const phrase = 'Извинете, къде е метрото?';
  static const answer = 'metro';
}

class LessonSession {
  String? choice;
  bool checked = false;
  void reset() {
    choice = null;
    checked = false;
  }
}

class Lesson extends StatefulWidget {
  const Lesson({
    super.key,
    required this.session,
    required this.instruction,
    required this.outfit,
    required this.network,
  });
  final Outfit outfit;
  final NetworkMonitor? network;
  final LessonSession session;
  final String instruction;
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  final action = GlobalKey();
  late final KukerController companion;
  @override
  void initState() {
    super.initState();
    companion = KukerController();
    widget.network?.addListener(_changed);
    _sync();
  }

  void _sync() =>
      companion.setOffline(widget.network?.value == LinkState.offline);
  void _changed() {
    setState(_sync);
  }

  @override
  void dispose() {
    widget.network?.removeListener(_changed);
    companion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final copy = lookupAppLocalizations(Locale(widget.instruction));
    final state = widget.session;
    final correct = state.choice == Directions.answer;
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    void submit() {
      if (state.checked && correct) {
        state.reset();
        Navigator.pop(context, Directions.id);
        return;
      }
      setState(() {
        if (state.checked) {
          companion.react(Pose.thinking);
          state.reset();
        } else {
          state.checked = true;
          companion.react(correct ? Pose.happy : Pose.encourage);
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Scrollable.ensureVisible(action.currentContext!, alignment: 1);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: NetworkLabel(widget.network?.value ?? LinkState.unknown),
        titleTextStyle: text.bodyMedium,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(14) > 20
            ? 100
            : 56,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Space.inset,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.sample, style: text.titleLarge),
                  Text(s.unreviewed),
                  Space.gap,
                  Card(
                    child: Padding(
                      padding: Space.inset,
                      child: Text(
                        Directions.phrase,
                        locale: const Locale('bg'),
                        style: text.headlineSmall,
                      ),
                    ),
                  ),
                  Space.gap,
                  Text(copy.question, style: text.titleMedium),
                  Space.gap,
                  for (final option in {
                    'bakery': copy.bakery,
                    'metro': copy.metro,
                    'park': copy.park,
                  }.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Semantics(
                        selected: state.choice == option.key,
                        child: OutlinedButton(
                          key: ValueKey(option.key),
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: Space.inset,
                            minimumSize: const Size(48, 52),
                            foregroundColor: colors.onSurface,
                            backgroundColor: state.choice == option.key
                                ? colors.primaryContainer
                                : colors.surfaceContainerLow,
                            disabledForegroundColor: colors.onSurface,
                          ),
                          onPressed: state.checked
                              ? null
                              : () => setState(() => state.choice = option.key),
                          child: Row(
                            children: [
                              Icon(
                                state.choice == option.key
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(option.value)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (state.checked)
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: Space.inset,
                        child: Text(
                          correct ? copy.meaning : copy.hint,
                          style: text.bodyLarge,
                        ),
                      ),
                    ),
                  Companion(
                    controller: companion,
                    outfit: widget.outfit,
                    compact: true,
                  ),
                  FilledButton(
                    key: action,
                    onPressed: state.choice == null ? null : submit,
                    child: Text(
                      !state.checked
                          ? s.check
                          : correct
                          ? s.finish
                          : s.retry,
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
}
