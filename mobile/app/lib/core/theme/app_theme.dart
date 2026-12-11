import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/theme/app_theme_colors.dart';

/// Light and dark [ThemeData] built from [AppThemeColors].
abstract final class AppTheme {
  static ThemeData get light => _build(AppThemeColors.light, Brightness.light);

  static ThemeData get dark => _build(AppThemeColors.dark, Brightness.dark);

  static ThemeData _build(AppThemeColors colors, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.ink,
      onPrimary: colors.textOnInk,
      secondary: colors.mint,
      onSecondary: colors.ink,
      tertiary: colors.lavender,
      onTertiary: colors.ink,
      error: colors.danger,
      onError: colors.textOnInk,
      surface: colors.card,
      onSurface: colors.text,
      surfaceContainerHighest: colors.surface,
      onSurfaceVariant: colors.textMuted,
      outline: colors.fg,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: AppFontStyles.fontFamily,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      splashFactory: InkRipple.splashFactory,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.text,
        selectionColor: colors.mint,
        selectionHandleColor: colors.mintDeep,
      ),
      extensions: [colors],
    );
  }
}
