import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  static const EdgeInsets paddingXs = EdgeInsets.all(xs);
  static const EdgeInsets paddingSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingMd = EdgeInsets.all(md);
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingXl = EdgeInsets.all(xl);
}

class AppRadius {
  static const double sm = 0.0;
  static const double md = 0.0;
  static const double lg = 0.0;
  static const double xl = 0.0;
  static const double full = 0.0;
}

class AppColors {
  // Light Mode Colors
  static const lightPrimary = Color(0xFF7C3AED);
  static const lightOnPrimary = Color(0xFFFFFFFF);
  static const lightSecondary = Color(0xFF000000);
  static const lightOnSecondary = Color(0xFFFFFFFF);
  static const lightAccent = Color(0xFF22D3EE);
  static const lightBackground = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFF4F4F5);
  static const lightOnSurface = Color(0xFF000000);
  static const lightPrimaryText = Color(0xFF000000);
  static const lightSecondaryText = Color(0xFF52525B);
  static const lightHint = Color(0xFFA1A1AA);
  static const lightError = Color(0xFFEF4444);
  static const lightOnError = Color(0xFFFFFFFF);
  static const lightSuccess = Color(0xFF22C55E);
  static const lightDivider = Color(0xFFE4E4E7);

  // Dark Mode Colors
  static const darkPrimary = Color(0xFF8B5CF6);
  static const darkOnPrimary = Color(0xFFFFFFFF);
  static const darkSecondary = Color(0xFFFFFFFF);
  static const darkOnSecondary = Color(0xFF000000);
  static const darkAccent = Color(0xFF22D3EE);
  static const darkBackground = Color(0xFF000000);
  static const darkSurface = Color(0xFF18181B);
  static const darkOnSurface = Color(0xFFFFFFFF);
  static const darkPrimaryText = Color(0xFFFFFFFF);
  static const darkSecondaryText = Color(0xFFA1A1AA);
  static const darkHint = Color(0xFF52525B);
  static const darkError = Color(0xFFF87171);
  static const darkOnError = Color(0xFF000000);
  static const darkSuccess = Color(0xFF4ADE80);
  static const darkDivider = Color(0xFF27272A);
}

extension CustomColorScheme on ColorScheme {
  Color get success => brightness == Brightness.light ? AppColors.lightSuccess : AppColors.darkSuccess;
  Color get hint => brightness == Brightness.light ? AppColors.lightHint : AppColors.darkHint;
  Color get accent => brightness == Brightness.light ? AppColors.lightAccent : AppColors.darkAccent;
}

ThemeData get lightTheme => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.light(
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    secondary: AppColors.lightSecondary,
    onSecondary: AppColors.lightOnSecondary,
    error: AppColors.lightError,
    onError: AppColors.lightOnError,
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightOnSurface,
    outline: AppColors.lightDivider,
  ),
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.lightBackground,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.lightBackground,
    foregroundColor: AppColors.lightPrimaryText,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
      side: BorderSide(color: AppColors.lightDivider, width: 1),
    ),
    color: AppColors.lightSurface,
  ),
  dividerTheme: const DividerThemeData(
    color: AppColors.lightDivider,
    thickness: 1,
    space: 1,
  ),
  textTheme: _buildTextTheme(AppColors.lightPrimaryText),
);

ThemeData get darkTheme => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.dark(
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    error: AppColors.darkError,
    onError: AppColors.darkOnError,
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    outline: AppColors.darkDivider,
  ),
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.darkBackground,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.darkBackground,
    foregroundColor: AppColors.darkPrimaryText,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
      side: BorderSide(color: AppColors.darkDivider, width: 1),
    ),
    color: AppColors.darkSurface,
  ),
  dividerTheme: const DividerThemeData(
    color: AppColors.darkDivider,
    thickness: 1,
    space: 1,
  ),
  textTheme: _buildTextTheme(AppColors.darkPrimaryText),
);

TextTheme _buildTextTheme(Color textColor) {
  return TextTheme(
    headlineLarge: GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.w700, height: 1.1, color: textColor),
    headlineMedium: GoogleFonts.spaceGrotesk(fontSize: 26, fontWeight: FontWeight.w700, height: 1.2, color: textColor),
    headlineSmall: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.w700, height: 1.2, color: textColor),
    titleLarge: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3, color: textColor),
    titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4, color: textColor),
    titleSmall: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4, color: textColor),
    bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: textColor),
    bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: textColor),
    bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4, color: textColor),
    labelLarge: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w600, height: 1.2, color: textColor),
    labelMedium: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2, color: textColor),
    labelSmall: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w700, height: 1.1, color: textColor),
  );
}

extension TextStyleContext on BuildContext {
  TextTheme get textStyles => Theme.of(this).textTheme;
  Color get primaryColor => Theme.of(this).colorScheme.primary;
  Color get onPrimaryColor => Theme.of(this).colorScheme.onPrimary;
  Color get secondaryColor => Theme.of(this).colorScheme.secondary;
  Color get onSecondaryColor => Theme.of(this).colorScheme.onSecondary;
  Color get surfaceColor => Theme.of(this).colorScheme.surface;
  Color get onSurfaceColor => Theme.of(this).colorScheme.onSurface;
  Color get backgroundColor => Theme.of(this).scaffoldBackgroundColor;
  Color get dividerColor => Theme.of(this).colorScheme.outline;
  Color get errorColor => Theme.of(this).colorScheme.error;
  Color get onErrorColor => Theme.of(this).colorScheme.onError;
  Color get successColor => Theme.of(this).colorScheme.success;
  Color get hintColor => Theme.of(this).colorScheme.hint;
  Color get accentColor => Theme.of(this).colorScheme.accent;
  
  Color get primaryText => Theme.of(this).brightness == Brightness.light ? AppColors.lightPrimaryText : AppColors.darkPrimaryText;
  Color get secondaryText => Theme.of(this).brightness == Brightness.light ? AppColors.lightSecondaryText : AppColors.darkSecondaryText;
}

extension TextStyleExtensions on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get normal => copyWith(fontWeight: FontWeight.w400);
  TextStyle get light => copyWith(fontWeight: FontWeight.w300);
  TextStyle withColor(Color color) => copyWith(color: color);
  TextStyle withSize(double size) => copyWith(fontSize: size);
}
