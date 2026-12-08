import 'package:flutter/material.dart';

/// Монохромная тема: чёрное на белом (light) или белое на тёмном (dark).
/// Все цвета и формы задаются здесь, экраны берут их из Theme.of(context).
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final fg = isDark ? Colors.white : Colors.black;
  final bg = isDark ? const Color(0xFF121212) : Colors.white;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: Colors.black,
        brightness: brightness,
      ).copyWith(
        primary: fg,
        onPrimary: bg,
        surface: bg,
        onSurface: fg,
        onSurfaceVariant: fg.withValues(alpha: 0.6),
        outline: fg.withValues(alpha: 0.26),
        outlineVariant: fg.withValues(alpha: 0.12),
      );

  const square = RoundedRectangleBorder();
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 16);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'RobotoMono',
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: fg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 30,
        fontWeight: FontWeight.w600,
        color: fg,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: bg,
      selectedItemColor: fg,
      unselectedItemColor: scheme.onSurfaceVariant,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: fg,
        foregroundColor: bg,
        shape: square,
        padding: buttonPadding,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        shape: square,
        padding: buttonPadding,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: fg),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      shape: square,
      side: BorderSide(color: scheme.outline),
      color: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected) ? fg : bg,
      ),
      labelStyle: TextStyle(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? bg : fg,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: bg,
      surfaceTintColor: Colors.transparent,
      shape: square,
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
      errorMaxLines: 3,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: fg,
      linearTrackColor: scheme.outlineVariant,
    ),
    badgeTheme: BadgeThemeData(backgroundColor: fg, textColor: bg),
    dialogTheme: DialogThemeData(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(side: BorderSide(color: fg)),
      titleTextStyle: TextStyle(
        fontFamily: 'CormorantGaramond',
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: fg,
      ),
      contentTextStyle: TextStyle(
        fontFamily: 'RobotoMono',
        fontSize: 13,
        height: 1.7,
        color: fg,
      ),
    ),
    // Уведомления всегда контрастные к фону
    snackBarTheme: SnackBarThemeData(
      backgroundColor: fg,
      contentTextStyle: TextStyle(fontFamily: 'RobotoMono', color: bg),
      actionTextColor: bg,
      shape: square,
    ),
  );
}
