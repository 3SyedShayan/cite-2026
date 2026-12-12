part of '../configs.dart';

class _ThemeModel {
  final Color primary;
  final Color accent;
  final Color onPrimary;
  final Color onAccent;
  final Color text;
  final Color subText;
  final Color hint;
  final Color inkFaint;
  final Color inkMuted;
  final Color background;
  final Color subBackground;
  final Color specBackground;
  final Color bgGradientTop;
  final Color bgGradientBottom;
  final Color border;
  final Color divider;
  final Color fieldBorder;
  final Color emptyCell;
  final Color success;
  final Color warning;
  final Color error;

  const _ThemeModel({
    required this.primary,
    required this.accent,
    required this.onPrimary,
    required this.onAccent,
    required this.text,
    required this.subText,
    required this.hint,
    required this.inkFaint,
    required this.inkMuted,
    required this.background,
    required this.subBackground,
    required this.specBackground,
    required this.bgGradientTop,
    required this.bgGradientBottom,
    required this.border,
    required this.divider,
    required this.fieldBorder,
    required this.emptyCell,
    required this.success,
    required this.warning,
    required this.error,
  });

  LinearGradient get screenGradient => LinearGradient(
    colors: [bgGradientTop, bgGradientBottom],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  _ThemeModel copyWith({
    Color? primary,
    Color? accent,
    Color? onPrimary,
    Color? onAccent,
    Color? text,
    Color? subText,
    Color? hint,
    Color? inkFaint,
    Color? inkMuted,
    Color? background,
    Color? subBackground,
    Color? specBackground,
    Color? bgGradientTop,
    Color? bgGradientBottom,
    Color? border,
    Color? divider,
    Color? fieldBorder,
    Color? emptyCell,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return _ThemeModel(
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      onPrimary: onPrimary ?? this.onPrimary,
      onAccent: onAccent ?? this.onAccent,
      text: text ?? this.text,
      subText: subText ?? this.subText,
      hint: hint ?? this.hint,
      inkFaint: inkFaint ?? this.inkFaint,
      inkMuted: inkMuted ?? this.inkMuted,
      background: background ?? this.background,
      subBackground: subBackground ?? this.subBackground,
      specBackground: specBackground ?? this.specBackground,
      bgGradientTop: bgGradientTop ?? this.bgGradientTop,
      bgGradientBottom: bgGradientBottom ?? this.bgGradientBottom,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      fieldBorder: fieldBorder ?? this.fieldBorder,
      emptyCell: emptyCell ?? this.emptyCell,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }
}
