import 'package:flutter/material.dart';

/// PencilPilot's single palette: charcoal chrome, warm paper content, one
/// pencil-amber accent. Section 13 of the spec allows exactly one accent, so no
/// other hue may appear here without a recorded decision.
abstract final class AppColors {
  static const charcoal = Color(0xFF12100E);
  static const charcoalRaised = Color(0xFF1C1916);
  static const charcoalLine = Color(0xFF2A251F);
  static const paper = Color(0xFFF7F2E7);
  static const paperDim = Color(0xFFEFE8D9);
  static const ink = Color(0xFF191612);
  static const inkMuted = Color(0xFF6C6257);
  static const line = Color(0xFFE2D7C3);
  static const amber = Color(0xFFE3A03B);
  static const amberDeep = Color(0xFFB77A1E);
  static const danger = Color(0xFFC2413A);
  static const success = Color(0xFF2E7D5B);
}

abstract final class AppRadii {
  static const chip = 999.0;
  static const control = 12.0;
  static const card = 16.0;
  static const sheet = 24.0;
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppDurations {
  static const quick = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 320);
  static const toastVisible = Duration(seconds: 4);
  static const toastVisibleError = Duration(seconds: 6);
}
