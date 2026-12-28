import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/welearn_animations.dart';

/// Exact tokens from the "01 Cover & Design System" screenshot.
class WeLearnColors {
  WeLearnColors._();

  // Brand palette
  static const Color night = Color(0xFF12163B);
  static const Color cobalt = Color(0xFF2F45E8);
  static const Color sun = Color(0xFFFFC93C);
  static const Color coral = Color(0xFFFF8064);
  static const Color mint = Color(0xFF9FE3C8);
  static const Color lilac = Color(0xFFC9C0FF);

  // Light semantic roles
  static const Color lightBackground = Color(0xFFF4F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF12163B);
  static const Color lightTextSecondary = Color(0xFF5B6182);
  static const Color lightAction = Color(0xFF2F45E8);
  static const Color lightSuccess = Color(0xFF0B7A54);
  static const Color lightSuccessSoft = Color(0xFFE6F6EF);
  static const Color lightError = Color(0xFFC4263D);
  static const Color lightErrorSoft = Color(0xFFFCEBEE);
  static const Color lightBorder = Color(0xFFDDE1F0);
  static const Color lightSoftFill = Color(0xFFEAEEFA);

  // Dark semantic roles
  static const Color darkBackground = Color(0xFF0C0F26);
  static const Color darkSurface = Color(0xFF171B3B);
  static const Color darkText = Color(0xFFF1F3FF);
  static const Color darkTextSecondary = Color(0xFFA8AFD3);
  static const Color darkAction = Color(0xFF95A3FF);
  static const Color darkSuccess = Color(0xFF5FD3A6);
  static const Color darkSuccessSoft = Color(0xFF14352E);
  static const Color darkError = Color(0xFFFF8D9B);
  static const Color darkErrorSoft = Color(0xFF3E1C2A);
  static const Color darkBorder = Color(0xFF2A2F58);
  static const Color darkSoftFill = Color(0xFF232852);
}

class WeLearnRadii {
  WeLearnRadii._();
  static const double control = 12; // Input, button
  static const double card = 16; // Card
  static const double chip = 999; // Chip, pill
}

class WeLearnSpacing {
  WeLearnSpacing._();
  static const double s8 = 8;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
}

class WeLearnThemeData {
  WeLearnThemeData._();

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    final heading = GoogleFonts.plusJakartaSansTextTheme();
    final body = GoogleFonts.interTextTheme();
    return TextTheme(
      displaySmall: heading.displaySmall?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: primary,
      ),
      headlineMedium: heading.headlineMedium?.copyWith(
        fontSize: 22,
        height: 30 / 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: primary,
      ),
      titleLarge: heading.titleLarge?.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleMedium: body.titleMedium?.copyWith(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
    );
  }

  static ThemeData light() {
    final textTheme = _buildTextTheme(
      WeLearnColors.lightText,
      WeLearnColors.lightTextSecondary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: WeLearnColors.lightBackground,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: WeLearnPageTransitionsBuilder(),
          TargetPlatform.iOS: WeLearnPageTransitionsBuilder(),
          TargetPlatform.macOS: WeLearnPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.light(
        primary: WeLearnColors.lightAction,
        onPrimary: Colors.white,
        secondary: WeLearnColors.sun,
        onSecondary: WeLearnColors.night,
        surface: WeLearnColors.lightSurface,
        onSurface: WeLearnColors.lightText,
        error: WeLearnColors.lightError,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: WeLearnColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.card),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: WeLearnColors.lightBackground,
        foregroundColor: WeLearnColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      dividerTheme: const DividerThemeData(
        color: WeLearnColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return WeLearnColors.cobalt;
          }
          return const Color(0xFF8C92AC);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WeLearnColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: WeLearnColors.lightTextSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.cobalt, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.lightError, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.lightError, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final textTheme = _buildTextTheme(
      WeLearnColors.darkText,
      WeLearnColors.darkTextSecondary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: WeLearnColors.darkBackground,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: WeLearnPageTransitionsBuilder(),
          TargetPlatform.iOS: WeLearnPageTransitionsBuilder(),
          TargetPlatform.macOS: WeLearnPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.dark(
        primary: WeLearnColors.darkAction,
        onPrimary: WeLearnColors.night,
        secondary: WeLearnColors.sun,
        onSecondary: WeLearnColors.night,
        surface: WeLearnColors.darkSurface,
        onSurface: WeLearnColors.darkText,
        error: WeLearnColors.darkError,
        onError: WeLearnColors.night,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: WeLearnColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.card),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: WeLearnColors.darkBackground,
        foregroundColor: WeLearnColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      dividerTheme: const DividerThemeData(
        color: WeLearnColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return WeLearnColors.night;
          return WeLearnColors.darkTextSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return WeLearnColors.darkAction;
          }
          return WeLearnColors.darkSoftFill;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WeLearnColors.darkSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: WeLearnColors.darkTextSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.darkAction, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.darkError, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          borderSide: const BorderSide(color: WeLearnColors.darkError, width: 1.5),
        ),
      ),
    );
  }
}

/// Convenience getter for semantic colors aware of current Theme brightness.
extension WeLearnThemeExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get wlBg => isDark ? WeLearnColors.darkBackground : WeLearnColors.lightBackground;
  Color get wlSurface => isDark ? WeLearnColors.darkSurface : WeLearnColors.lightSurface;
  Color get wlText => isDark ? WeLearnColors.darkText : WeLearnColors.lightText;
  Color get wlSecondary =>
      isDark ? WeLearnColors.darkTextSecondary : WeLearnColors.lightTextSecondary;
  Color get wlAction => isDark ? WeLearnColors.darkAction : WeLearnColors.lightAction;
  Color get wlOnAction => isDark ? WeLearnColors.night : Colors.white;
  Color get wlSuccess => isDark ? WeLearnColors.darkSuccess : WeLearnColors.lightSuccess;
  Color get wlSuccessSoft =>
      isDark ? WeLearnColors.darkSuccessSoft : WeLearnColors.lightSuccessSoft;
  Color get wlError => isDark ? WeLearnColors.darkError : WeLearnColors.lightError;
  Color get wlErrorSoft => isDark ? WeLearnColors.darkErrorSoft : WeLearnColors.lightErrorSoft;
  Color get wlBorder => isDark ? WeLearnColors.darkBorder : WeLearnColors.lightBorder;
  Color get wlSoftFill => isDark ? WeLearnColors.darkSoftFill : WeLearnColors.lightSoftFill;
}
