import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'preferences.dart';
import 'shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Zdrasti(preferences: await Preferences.load(DeviceStore())));
}

class Zdrasti extends StatelessWidget {
  const Zdrasti({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) {
      final p = preferences;
      final reduce = p.reduced(MediaQuery.disableAnimationsOf(context));
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(p.ui),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        themeMode: p.mode,
        themeAnimationDuration: reduce
            ? Duration.zero
            : kThemeAnimationDuration,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: Shell(preferences: p),
      );
    },
  );
}
