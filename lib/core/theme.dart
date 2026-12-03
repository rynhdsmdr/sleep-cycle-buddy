import 'package:flutter/material.dart';
import 'constants/colors.dart';

const _radius = BorderRadius.all(Radius.circular(14));
const _buttonText = TextStyle(fontFamily: 'Figtree', fontSize: 16, fontWeight: FontWeight.w600);

/// Every colour, text size and control shape of the app is set here.
final ThemeData appTheme = ThemeData(
  fontFamily: 'Figtree',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.accentGold,
    onPrimary: AppColors.background,
    secondary: AppColors.accentGold,
    onSecondary: AppColors.background,
    secondaryContainer: AppColors.dividerColor,
    onSecondaryContainer: AppColors.textPrimary,
    surface: AppColors.cardBg,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerHighest: AppColors.dividerColor,
    outline: AppColors.outline,
    outlineVariant: AppColors.dividerColor,
    error: AppColors.danger,
    onError: AppColors.background,
  ),
  textTheme: const TextTheme(
    displayMedium: TextStyle(fontSize: 48, height: 1.1, letterSpacing: -1, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(fontSize: 26, height: 1.2, letterSpacing: -0.3, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 18, height: 1.3, letterSpacing: 0, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, height: 1.4, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 14, height: 1.4, letterSpacing: 0, color: AppColors.textSecondary),
  ),
  dividerTheme: const DividerThemeData(color: AppColors.dividerColor, thickness: 1, space: 1),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: const RoundedRectangleBorder(borderRadius: _radius),
      textStyle: _buttonText,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: _buttonText),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    fillColor: AppColors.cardBg,
    hintStyle: TextStyle(color: AppColors.textSecondary),
    border: OutlineInputBorder(borderRadius: _radius),
    enabledBorder: OutlineInputBorder(
      borderRadius: _radius,
      borderSide: BorderSide(color: AppColors.outline),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.dividerColor,
    contentTextStyle: TextStyle(fontFamily: 'Figtree', fontSize: 14, color: AppColors.textPrimary),
    shape: RoundedRectangleBorder(borderRadius: _radius),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: AppColors.background,
    indicatorColor: Colors.transparent,
    height: 68,
    iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: _navColor(s))),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (s) => TextStyle(fontFamily: 'Figtree', fontSize: 13, fontWeight: FontWeight.w600, color: _navColor(s)),
    ),
  ),
);

Color _navColor(Set<WidgetState> states) =>
    states.contains(WidgetState.selected) ? AppColors.accentGold : AppColors.textSecondary;
