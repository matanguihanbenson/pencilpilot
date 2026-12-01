import 'package:flutter/material.dart';

/// PencilPilot's single palette: charcoal chrome, warm paper content, one
/// pencil-amber accent. Section 13 of the spec allows exactly one accent, so no
/// other hue may appear here without a recorded decision.
abstract final class AppColors {
  static const charcoal = Color(0xFF12100E);
  static const charcoalRaised = Color(0xFF1C1916);
  static const paper = Color(0xFFF7F2E7);
  static const paperDim = Color(0xFFEFE8D9);
  static const ink = Color(0xFF191612);
  /// Edge of a paper card on the charcoal chrome. Library and gallery grids read
  /// their card outline from here rather than picking their own.
  static const line = Color(0xFFE2D7C3);
  static const amber = Color(0xFFE3A03B);
  static const danger = Color(0xFFC2413A);
  static const success = Color(0xFF2E7D5B);
}

abstract final class AppOpacities {
  /// Thirds guides sit over the template, so they are dim enough to trace
  /// through rather than to compete with the art.
  static const guideLine = 0.32;
}

abstract final class AppRadii {
  static const control = 12.0;
  /// Card radius for template and drawing grids, defined here so both grids
  /// inherit one shape instead of each styling its own.
  static const card = 16.0;
}

abstract final class AppSpacing {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;

  /// Space between grid cells. Template and drawing grids take their
  /// crossAxisSpacing and mainAxisSpacing from here, because the card theme
  /// sets margin zero and a theme-level margin fights GridView spacing.
  static const gridGap = md;

  /// Space inside a card, applied by `AppCard`. Card and CardThemeData have no
  /// padding of their own, so this is the only way card padding is inherited
  /// rather than retyped by each grid.
  static const cardPadding = md;
}

abstract final class AppSizes {
  /// Footprint of the paper block the trace screen composites until template
  /// content and the camera preview land. It is a stand-in, not a product
  /// dimension, but it is still a visual value, so it lives here rather than as
  /// a literal in the screen.
  static const standInTemplate = Size(200, 260);

  /// Width reserved for the opacity readout, so the slider does not shift as the
  /// number grows from one digit to three.
  static const opacityReadout = 44.0;
}

abstract final class AppDurations {
  static const toastVisible = Duration(seconds: 4);
  static const toastVisibleError = Duration(seconds: 6);
}
