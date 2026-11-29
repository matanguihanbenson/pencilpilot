import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The one theme. Charcoal session chrome with paper content areas, Inter
/// throughout, a single amber accent.
abstract final class AppTheme {
  static ThemeData charcoal() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.amber,
      onPrimary: AppColors.charcoal,
      secondary: AppColors.paper,
      onSecondary: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.paper,
      surface: AppColors.charcoal,
      onSurface: AppColors.paper,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: 'Inter',
    );

    const labelStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: AppColors.paper,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.charcoal,
      canvasColor: AppColors.charcoal,
      dividerTheme: const DividerThemeData(color: AppColors.charcoalLine, thickness: 1),
      textTheme: base.textTheme
          .apply(fontFamily: 'Inter', bodyColor: AppColors.paper, displayColor: AppColors.paper)
          .copyWith(
            displaySmall: base.textTheme.displaySmall?.copyWith(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w800,
              letterSpacing: -1.0,
              color: AppColors.paper,
            ),
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppColors.paper,
            ),
            titleMedium: base.textTheme.titleMedium?.copyWith(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              color: AppColors.paper,
            ),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(
              fontFamily: 'Inter',
              height: 1.45,
              color: AppColors.paper,
            ),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.charcoal,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.paper,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.paper,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.charcoalRaised,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.amber.withValues(alpha: 0.16),
        elevation: 0,
        labelTextStyle: const WidgetStatePropertyAll(labelStyle),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected) ? AppColors.amber : AppColors.paper,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.ink,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.control)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.amber,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.paper, minimumSize: const Size(48, 48)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.paper,
        contentTextStyle: TextStyle(fontFamily: 'Inter', color: AppColors.ink),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
