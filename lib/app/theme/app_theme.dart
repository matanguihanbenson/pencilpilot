import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The one theme: charcoal session chrome with paper content areas, Inter
/// throughout, the logo's sunny yellow as the single accent. Only what the scaffold uses is configured
/// here; a block is added by the phase that first needs it.
abstract final class AppTheme {
  static ThemeData charcoal() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.sunny,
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
        indicatorColor: AppColors.sunny.withValues(alpha: 0.18),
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
            color: states.contains(WidgetState.selected) ? AppColors.sunny : AppColors.paper,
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
          // The brand yellow is the app's one loud colour, and a pill keeps the
          // primary action playful rather than corporate (D-069).
          backgroundColor: AppColors.sunny,
          foregroundColor: AppColors.ink,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.sunny,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
