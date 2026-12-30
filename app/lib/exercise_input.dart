import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'learning.dart';
import 'theme.dart';
import 'l10n/app_localizations.dart';

/// Input only. The caller decides when to evaluate and what feedback to show.
List<Widget> exerciseInput(
  Exercise e,
  AppLocalizations s,
  ThemeData t,
  String lang,
  TextEditingController writing,
  List<String> chosen,
  ValueChanged<List<String>> edit, {
  bool locked = false,
  VoidCallback? submit,
}) {
  final single = e.kind == TaskKind.choice;
  final match = e.kind == TaskKind.match;
  final order = e.kind == TaskKind.order;
  final colors = t.colorScheme;
  return [
    if (e.context.isNotEmpty) ...[
      Card(
        child: Padding(
          padding: Space.inset,
          child: Text(
            e.context,
            locale: const Locale('bg'),
            style: t.textTheme.headlineSmall,
          ),
        ),
      ),
      Space.gap,
    ],
    Text(e.prompt.inLanguage(lang), style: t.textTheme.titleMedium),
    Space.gap,
    if (match)
      for (final (i, word) in e.stems.indexed)
        Semantics(
          liveRegion: true,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            selected: i == chosen.length,
            leading: Icon(
              i == chosen.length
                  ? Icons.arrow_forward
                  : i < chosen.length
                  ? Icons.link
                  : Icons.more_horiz,
            ),
            title: Text(word),
            subtitle: i < chosen.length ? Text(e.label(chosen[i], lang)) : null,
          ),
        ),
    if (order)
      Card(
        child: Padding(
          padding: Space.inset,
          child: Semantics(
            liveRegion: true,
            child: Text(
              chosen.isEmpty
                  ? '…'
                  : chosen.map((x) => e.label(x, lang)).join(' '),
              style: t.textTheme.titleMedium,
            ),
          ),
        ),
      ),
    if (e.kind == TaskKind.write)
      TextField(
        controller: writing,
        readOnly: locked,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[^\r\n]')),
          TextInputFormatter.withFunction(
            (oldValue, newValue) =>
                newValue.text.length <= inputLimit ? newValue : oldValue,
          ),
        ],
        decoration: InputDecoration(
          labelText: s.written,
          border: const OutlineInputBorder(),
        ),
        onChanged: (v) => edit([v]),
        onSubmitted: (value) {
          if (!locked && e.ready([value])) submit?.call();
        },
      )
    else
      for (final o in e.options)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Semantics(
            selected: chosen.contains(o.id),
            child: OutlinedButton(
              key: ValueKey(o.id),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 52),
                padding: Space.inset,
                disabledForegroundColor: colors.onSurface,
                backgroundColor: chosen.contains(o.id)
                    ? colors.primaryContainer
                    : colors.surfaceContainerLow,
              ),
              onPressed: locked || (!single && chosen.contains(o.id))
                  ? null
                  : () => edit([if (!single) ...chosen, o.id]),
              child: Row(
                children: [
                  Icon(
                    chosen.contains(o.id)
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(o.label.inLanguage(lang))),
                ],
              ),
            ),
          ),
        ),
  ];
}
