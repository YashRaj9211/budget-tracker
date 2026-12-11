import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_size.dart';

/// The single text style helper. Font: Poppins (bundled, 400–700).
abstract final class AppFontStyles {
  static const String fontFamily = 'Poppins';

  /// Platform monospace, used where the web uses `font-mono`.
  static const String monospaceFamily = 'monospace';
  static const List<String> monospaceFallback = ['Menlo', 'Courier'];

  /// [tracking] is a fraction of [fontSize], like Tailwind's `tracking-*`.
  static TextStyle appFont({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double tracking = 0,
    bool monospace = false,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontFamily: monospace ? monospaceFamily : fontFamily,
      fontFamilyFallback: monospace ? monospaceFallback : null,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: fontSize * tracking,
      decoration: decoration,
    );
  }

  /// Uppercase button label (`text-xs tracking-wider uppercase`).
  static TextStyle buttonCaps(Color color) => appFont(
    fontSize: AppSize.fontSize_12,
    fontWeight: FontWeight.w500,
    color: color,
    tracking: AppSize.tracking_wider,
  );
}
