import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';

/// Semantic color tokens of the web app (`index.css`), resolved per theme.
/// Read them with `context.colors`.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.canvas,
    required this.surface,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.fg,
    required this.mint,
    required this.mintDeep,
    required this.lavender,
    required this.lavenderDeep,
    required this.text,
    required this.textMuted,
    required this.textOnInk,
    required this.textOnInkMuted,
    required this.danger,
    required this.dangerSoft,
    required this.warningSoft,
    required this.hatch,
  });

  static const AppThemeColors light = AppThemeColors(
    canvas: AppColors.canvasLight,
    surface: AppColors.surfaceLight,
    card: AppColors.cardLight,
    ink: AppColors.inkLight,
    inkSoft: AppColors.inkSoftLight,
    fg: AppColors.fgLight,
    mint: AppColors.mint100,
    mintDeep: AppColors.mintDeepLight,
    lavender: AppColors.lavender100,
    lavenderDeep: AppColors.lavenderDeepLight,
    text: AppColors.textLight,
    textMuted: AppColors.textMutedLight,
    textOnInk: AppColors.textOnInk,
    textOnInkMuted: AppColors.textOnInkMuted,
    danger: AppColors.dangerLight,
    dangerSoft: AppColors.dangerSoftLight,
    warningSoft: AppColors.warningSoftLight,
    hatch: AppColors.hatchLight,
  );

  static const AppThemeColors dark = AppThemeColors(
    canvas: AppColors.canvasDark,
    surface: AppColors.surfaceDark,
    card: AppColors.cardDark,
    ink: AppColors.inkDark,
    inkSoft: AppColors.inkSoftDark,
    fg: AppColors.fgDark,
    mint: AppColors.mint100,
    mintDeep: AppColors.mintDeepDark,
    lavender: AppColors.lavender100,
    lavenderDeep: AppColors.lavenderDeepDark,
    text: AppColors.textDark,
    textMuted: AppColors.textMutedDark,
    textOnInk: AppColors.textOnInk,
    textOnInkMuted: AppColors.textOnInkMuted,
    danger: AppColors.dangerDark,
    dangerSoft: AppColors.dangerSoftDark,
    warningSoft: AppColors.warningSoftDark,
    hatch: AppColors.hatchDark,
  );

  final Color canvas;
  final Color surface;
  final Color card;
  final Color ink;
  final Color inkSoft;
  final Color fg;
  final Color mint;
  final Color mintDeep;
  final Color lavender;
  final Color lavenderDeep;
  final Color text;
  final Color textMuted;
  final Color textOnInk;
  final Color textOnInkMuted;
  final Color danger;
  final Color dangerSoft;
  final Color warningSoft;
  final Color hatch;

  @override
  AppThemeColors copyWith({
    Color? canvas,
    Color? surface,
    Color? card,
    Color? ink,
    Color? inkSoft,
    Color? fg,
    Color? mint,
    Color? mintDeep,
    Color? lavender,
    Color? lavenderDeep,
    Color? text,
    Color? textMuted,
    Color? textOnInk,
    Color? textOnInkMuted,
    Color? danger,
    Color? dangerSoft,
    Color? warningSoft,
    Color? hatch,
  }) {
    return AppThemeColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      fg: fg ?? this.fg,
      mint: mint ?? this.mint,
      mintDeep: mintDeep ?? this.mintDeep,
      lavender: lavender ?? this.lavender,
      lavenderDeep: lavenderDeep ?? this.lavenderDeep,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textOnInk: textOnInk ?? this.textOnInk,
      textOnInkMuted: textOnInkMuted ?? this.textOnInkMuted,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warningSoft: warningSoft ?? this.warningSoft,
      hatch: hatch ?? this.hatch,
    );
  }

  @override
  AppThemeColors lerp(AppThemeColors? other, double t) {
    if (other == null) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return AppThemeColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      card: mix(card, other.card),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      fg: mix(fg, other.fg),
      mint: mix(mint, other.mint),
      mintDeep: mix(mintDeep, other.mintDeep),
      lavender: mix(lavender, other.lavender),
      lavenderDeep: mix(lavenderDeep, other.lavenderDeep),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      textOnInk: mix(textOnInk, other.textOnInk),
      textOnInkMuted: mix(textOnInkMuted, other.textOnInkMuted),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      warningSoft: mix(warningSoft, other.warningSoft),
      hatch: mix(hatch, other.hatch),
    );
  }
}
