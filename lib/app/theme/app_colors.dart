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
  /// The brand yellow, sampled from the logo's own background, so the launcher
  /// icon and the app chrome are the same colour (D-069).
  static const sunny = Color(0xFFFCD515);
  /// A deeper take on the same hue, for amber text that sits on paper where the
  /// brand yellow would not carry enough contrast.
  static const amber = Color(0xFFE3A03B);
  static const danger = Color(0xFFC2413A);
  /// Charcoal at most of its opacity, laid over a live preview so light text
  /// stays readable against whatever the camera is pointing at.
  static const charcoalScrim = Color(0xE61C1916);
  static const success = Color(0xFF2E7D5B);
}

abstract final class AppOpacities {
  /// Thirds guides sit over the template, so they are dim enough to trace
  /// through rather than to compete with the art.
  static const guideLine = 0.32;
}

abstract final class AppRadii {
  /// Rounded enough to feel drawn by hand rather than set in a spreadsheet.
  static const control = 16.0;
  /// Card radius for template and drawing grids, defined here so both grids
  /// inherit one shape instead of each styling its own.
  static const card = 22.0;

  /// The mascot and its empty state stickers are square art with soft corners.
  static const sticker = 24.0;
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

/// Dimensionless proportions, held here so they are tokens rather than
/// literals in a widget. A ratio is not a size, so it cannot fight the
/// responsive rule (section 12): the widget still takes its scale from the
/// space it is given.
abstract final class AppRatios {
  /// Shape of the paper block the trace screen composites until template
  /// content and the camera preview land. Ten by thirteen is a sheet of
  /// letter-ish paper stood on its short edge, which is how the stage will
  /// frame a sheet for tracing.
  static const standInTemplate = 10 / 13;

  /// How much of the stage's shorter side the stand-in paper may take, leaving
  /// the stage edge visible around it so the sheet reads as an object in the
  /// scene rather than a background.
  static const standInTemplateInset = 0.9;
}

/// Layout thresholds, in logical pixels. These are the only fixed numbers the
/// layout code compares against: a breakpoint decides which arrangement to
/// build, and the arrangement itself is still measured from the space the
/// screen gives.
abstract final class AppBreakpoints {
  /// Width at which the three trace controls fit side by side. Below it they
  /// stack, which keeps the bar short on a tall phone and the stage large on a
  /// short landscape screen.
  static const controlsRow = 560.0;

  /// Width at which one more grid column fits. A threshold rather than a tile
  /// size: the grid divides the width it is given and never builds a tile at
  /// this number.
  static const gridTile = 180.0;
}

abstract final class AppDurations {
  static const toastVisible = Duration(seconds: 4);
  static const toastVisibleError = Duration(seconds: 6);
}
