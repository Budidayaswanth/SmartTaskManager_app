import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _brandPrimary = Color(0xFF3A7AFE);
const _brandSecondary = Color(0xFF7B61FF);
const _brandSurface = Color(0xFFF5F8FF);
const _brandDarkSurface = Color(0xFF0F172A);

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final baseScheme = ColorScheme.fromSeed(
    seedColor: _brandPrimary,
    brightness: brightness,
  );

  final colorScheme = baseScheme.copyWith(
    primary: _brandPrimary,
    secondary: _brandSecondary,
    surface: isDark ? _brandDarkSurface : Colors.white,
    surfaceTint: _brandPrimary.withValues(alpha: 0),
    error: const Color(0xFFFF5A5F),
  );

  final scaffoldBackground = isDark ? const Color(0xFF060B1B) : _brandSurface;
  final baseTextTheme =
      GoogleFonts.interTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ).apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      );

  return ThemeData(
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: scaffoldBackground,
    useMaterial3: true,
    textTheme: baseTextTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: colorScheme.onSurface,
      titleTextStyle: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surface,
      elevation: isDark ? 2 : 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark
          ? const Color(0xFF151D35)
          : Colors.white.withValues(alpha: 0.92),
      hintStyle: baseTextTheme.bodyMedium?.copyWith(
        color: baseTextTheme.bodyMedium?.color?.withValues(alpha: 0.6),
      ),
      labelStyle: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: colorScheme.primary.withValues(alpha: 0.15),
      backgroundColor: isDark ? _brandDarkSurface : Colors.white,
      elevation: 12,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => baseTextTheme.labelMedium?.copyWith(
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
  );
}

final lightTheme = _buildTheme(Brightness.light);
final darkTheme = _buildTheme(Brightness.dark);
