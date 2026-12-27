import 'package:flutter/material.dart';

abstract final class Space {
  static const small = 8.0, medium = 16.0, large = 24.0, page = 32.0;
  static const gap = SizedBox(height: medium);
  static const inset = EdgeInsets.all(medium);
}

abstract final class Palette {
  static const gold = Color(0xffe5b54e),
      forest = Color(0xff326744),
      ink = Color(0xff3c2a20),
      red = Color(0xffa93632);
}

ThemeData theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final surface = dark ? const Color(0xff211e1b) : const Color(0xfffff5e3);
  final ink = dark ? const Color(0xfff7ecdd) : Palette.ink;
  final colors =
      ColorScheme.fromSeed(
        seedColor: Palette.forest,
        brightness: brightness,
      ).copyWith(
        surface: surface,
        onSurface: ink,
        surfaceContainerLow: dark
            ? const Color(0xff302b26)
            : const Color(0xfffffcf5),
        primary: dark ? const Color(0xffa4dbad) : Palette.forest,
        onPrimary: dark ? const Color(0xff12351e) : Colors.white,
        secondary: dark ? const Color(0xffffb3ac) : Palette.red,
        outlineVariant: dark
            ? const Color(0xff574c40)
            : const Color(0xffe6d9c3),
      );
  final base = ThemeData(colorScheme: colors, fontFamily: 'Roboto');
  return base.copyWith(
    scaffoldBackgroundColor: surface,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      scrolledUnderElevation: 0,
    ),
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium!.copyWith(
        color: ink,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -.8,
      ),
      titleLarge: base.textTheme.titleLarge!.copyWith(
        color: ink,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: Space.inset,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
  );
}
