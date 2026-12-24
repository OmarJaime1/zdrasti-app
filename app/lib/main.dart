import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

void main() => runApp(const Zdrasti());

ThemeData theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final surface = dark ? const Color(0xff211e1b) : const Color(0xfffff5e3);
  final ink = dark ? const Color(0xfff7ecdd) : const Color(0xff3c2a20);
  const forest = Color(0xff326744);
  final colors = ColorScheme.fromSeed(seedColor: forest, brightness: brightness)
      .copyWith(
        surface: surface,
        onSurface: ink,
        primary: dark ? const Color(0xffa4dbad) : forest,
        onPrimary: dark ? const Color(0xff12351e) : Colors.white,
        secondary: dark ? const Color(0xffffb3ac) : const Color(0xffa93632),
      );
  return ThemeData(colorScheme: colors, scaffoldBackgroundColor: surface);
}

class Zdrasti extends StatefulWidget {
  const Zdrasti({super.key});
  @override
  State<Zdrasti> createState() => _ZdrastiState();
}

class _ZdrastiState extends State<Zdrasti> {
  Locale locale = const Locale('en');
  ThemeMode mode = ThemeMode.system;
  int selected = 0;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    themeMode: mode,
    home: Builder(builder: shell),
  );

  Widget shell(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final pages = [
      (Icons.explore_outlined, s.adventure, s.mapPreview),
      (Icons.menu_book_outlined, s.study, s.studyInfo),
      (Icons.forum_outlined, s.teacher, s.teacherInfo),
      (Icons.pets_outlined, s.kuker, s.kukerInfo),
      (Icons.person_outline, s.profile, s.profileInfo),
    ];
    final page = pages[selected];
    void select(int i) => setState(() => selected = i);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.brand,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(
              () => locale = Locale(locale.languageCode == 'en' ? 'es' : 'en'),
            ),
            child: Tooltip(message: s.language, child: Text(s.languageCode)),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: s.appearance,
            initialValue: mode,
            icon: const Icon(Icons.brightness_6_outlined),
            onSelected: (value) => setState(() => mode = value),
            itemBuilder: (_) => [
              PopupMenuItem(value: ThemeMode.system, child: Text(s.system)),
              PopupMenuItem(value: ThemeMode.light, child: Text(s.light)),
              PopupMenuItem(value: ThemeMode.dark, child: Text(s.dark)),
            ],
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: select,
              labelBehavior:
                  MediaQuery.sizeOf(context).width < 400 ||
                      MediaQuery.textScalerOf(context).scale(12) > 14
                  ? NavigationDestinationLabelBehavior.alwaysHide
                  : NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final p in pages)
                  NavigationDestination(icon: Icon(p.$1), label: p.$2),
              ],
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              SizedBox(
                width: 240,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final (i, p) in pages.indexed)
                      ListTile(
                        selected: i == selected,
                        selectedTileColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: Icon(p.$1),
                        title: Text(p.$2),
                        onTap: () => select(i),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: _PageContent(
                title: page.$2,
                description: page.$3,
                icon: page.$1,
                adventure: selected == 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Demo extends StatelessWidget {
  const Demo({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(s.prototype)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  s.demo,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(s.message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({
    required this.title,
    required this.description,
    required this.icon,
    required this.adventure,
  });
  final String title;
  final String description;
  final IconData icon;
  final bool adventure;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              Text(
                s.prototype,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              Card.filled(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        adventure ? Icons.landscape_outlined : icon,
                        size: 88,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
              if (adventure) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => const Demo())),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(s.resume),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
