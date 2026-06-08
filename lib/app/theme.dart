import 'package:flutter/material.dart';

import 'native_colors.dart';
import 'native_fonts.dart';

/// Theme configuration matching the native Android app's Material 2 styling.
///
/// Uses explicit NativeColors and NativeFonts to replicate the native app's
/// visual identity: forest green toolbars, teal primary, Roboto font family,
/// and card-based UI with bordered form fields.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: false,
        primaryColor: NativeColors.primary,
        colorScheme: const ColorScheme.light(
          primary: NativeColors.primary,
          onPrimary: Colors.white,
          secondary: NativeColors.accent,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(
          backgroundColor: NativeColors.headerGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          toolbarHeight: 35,
          centerTitle: true,
          titleTextStyle: NativeFonts.toolbarTitle(),
        ),
        cardTheme: CardThemeData(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: NativeColors.primary),
            borderRadius: BorderRadius.circular(4),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: NativeColors.primary),
            borderRadius: BorderRadius.circular(4),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: NativeColors.primary, width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
          hintStyle: const TextStyle(color: NativeColors.hintGray),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(200, 50),
          ),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return NativeColors.primary;
            }
            return null;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return NativeColors.primary.withValues(alpha: 0.5);
            }
            return null;
          }),
        ),
      );
}
