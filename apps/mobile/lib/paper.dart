import 'package:botanical_paper/tokens.dart' as p;
import 'package:flutter/material.dart';

ThemeData paperTheme(Brightness brightness) {
  Color color(p.ColourPair pair) =>
      Color(brightness == Brightness.dark ? pair.dark : pair.light);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: color(p.action),
        brightness: brightness,
      ).copyWith(
        primary: color(p.action),
        onPrimary: color(p.onAction),
        surface: color(p.surface),
        onSurface: color(p.ink),
        onSurfaceVariant: color(p.muted),
        primaryContainer: color(p.selection),
        outlineVariant: color(p.divider),
        error: color(p.error),
        tertiary: color(p.warning),
      );
  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: 'inter',
    useMaterial3: true,
  );
  return base.copyWith(
    scaffoldBackgroundColor: color(p.canvas),
    textTheme: base.textTheme.copyWith(
      headlineLarge: TextStyle(
        fontFamily: 'manrope',
        fontSize: 38,
        height: 1.13,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.6,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'manrope',
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'inter',
        fontSize: 16,
        height: 1.5,
        color: scheme.onSurface,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
  );
}

class Caption extends StatelessWidget {
  const Caption(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: 'jetbrainsmono',
      fontSize: 12,
      height: 1.5,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
