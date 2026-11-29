import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The one theme: charcoal session chrome with paper content areas, Inter
/// throughout, a single amber accent. Only what the scaffold uses is configured
/// here; a block is added by the phase that first needs it.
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

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.charcoal,
      textTheme: base.textTheme
          .apply(fontFamily: 'Inter', bodyColor: AppColors.paper, displayColor: AppColors.paper)
          .copyWith(
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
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
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.charcoalRaised,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.amber.withValues(alpha: 0.16),
        elevation: 0,
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: AppColors.paper,
          ),
        ),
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
    );
  }
}
