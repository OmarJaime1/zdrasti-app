import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'preferences.dart';
import 'shell.dart';
import 'audio_backend.dart';
import 'network.dart' show NetworkSource;
import 'network.dart'
    if (dart.library.js_interop) 'browser_network.dart'
    show platformNetwork;
import 'preparation.dart' if (dart.library.js_interop) 'preparation_web.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    Zdrasti(
      preferences: await Preferences.load(DeviceStore()),
      network: platformNetwork(),
      readiness: preparation(),
    ),
  );
}

class Zdrasti extends StatelessWidget {
  const Zdrasti({
    super.key,
    required this.preferences,
    this.network,
    this.readiness,
    this.createPlayer = BundledPlayer.new,
  });
  final ClipPlayer Function() createPlayer;
  final NetworkSource? network;
  final Future<bool?>? readiness;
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
        home: Shell(
          createPlayer: createPlayer,
          preferences: p,
          network: network,
          readiness: readiness,
        ),
      );
    },
  );
}
