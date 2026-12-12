part of '../configs.dart';

/// Color tokens for the light theme matching Detox brand.
sealed class AppColors {
  /// Primary brand accent (`#E2603A`).
  static const primary = Color(0xFFE2603A);
  static const primaryLight = Color(0xFFF08A68);
  static const primaryDark = Color(0xFFB94322);

  /// Default brand orange accent (`#F26B21`).
  static const accent = Color(0xFFF26B21);
  static const accentWarm = Color(0xFFF5A623);
  static const flameAmber = Color(0xFFE0A32E);

  /// Text / icon color rendered ON a primary-colored surface.
  static const onPrimary = Color(0xFFFFFFFF);

  /// Text / icon color rendered ON an accent-colored surface.
  static const onAccent = Color(0xFFFFFFFF);

  /// Primary high-contrast typography (`#2A211B`).
  static const text = Color(0xFF2A211B);

  /// Secondary captions, subheadings, and metadata (`#8A7B6E`).
  static const subText = Color(0xFF8A7B6E);
  static const hint = Color(0xFFB0A091);
  static const inkFaint = Color(0xFFB0A091);
  static const inkMuted = Color(0xFF9A8A7B);
  static const inkFainter = Color(0xFFA8977F);

  /// Warm cream card/popover fill (`#FFFBF4`).
  static const background = Color(0xFFFFFBF4);

  /// Screen gradient endpoints (warm cream top → parchment bottom).
  static const bgGradientTop = Color(0xFFFCF6EC);
  static const bgGradientBottom = Color(0xFFF5E7D3);

  /// Elevated card / inner row surface (`#FFFFFF`).
  static const specBackground = Color(0xFFFFFFFF);

  /// Main ground gradient / subBackground (`#F5E7D3`).
  static const subBackground = Color(0xFFF5E7D3);

  /// Hairline card outlines and row dividers (`#F3EADF`).
  static const border = Color(0xFFF3EADF);
  static const divider = Color(0xFFF1E7D9);
  static const fieldBorder = Color(0xFFECDFCC);
  static const dashedBorder = Color(0xFFE4D5C0);
  static const emptyCell = Color(0xFFF1E7D9);
  static const backButton = Color(0xFFF3E7D6);

  static const success = Color(0xFF4FA96A);
  static const error = Color(0xFFE04838);
  static const warning = Color(0xFFE0A32E);
  static const info = Color(0xFF3E7BC4);
}

/// Color tokens for the dark theme matching Detox brand.
sealed class AppColorsDark {
  static const primary = Color(0xFFEB6B44);
  static const accent = Color(0xFFF57C33);
  static const accentWarm = Color(0xFFF7B13B);
  static const flameAmber = Color(0xFFE8B03C);

  static const onPrimary = Color(0xFFFFFFFF);
  static const onAccent = Color(0xFFFFFFFF);

  static const text = Color(0xFFF7F1E8);
  static const subText = Color(0xFFB5A698);
  static const hint = Color(0xFF7D6F63);
  static const inkFaint = Color(0xFF8C7D70);
  static const inkMuted = Color(0xFF9E8F82);
  static const inkFainter = Color(0xFF6B5E53);

  static const bgGradientTop = Color(0xFF171311);
  static const bgGradientBottom = Color(0xFF100D0B);

  static const background = Color(0xFF171311);
  static const subBackground = Color(0xFF1E1916);
  static const specBackground = Color(0xFF251F1C);

  static const border = Color(0xFF352C27);
  static const divider = Color(0xFF2E2622);
  static const fieldBorder = Color(0xFF423731);
  static const dashedBorder = Color(0xFF4D4039);
  static const emptyCell = Color(0xFF332B26);
  static const backButton = Color(0xFF2C2420);

  static const error = Color(0xFFEF5B4C);
  static const success = Color(0xFF58BA75);
  static const warning = Color(0xFFE8B03C);
  static const info = Color(0xFF5492DB);
}
