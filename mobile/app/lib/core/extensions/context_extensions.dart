import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/theme/app_theme_colors.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Theme color tokens. Falls back to light if the extension is missing.
  AppThemeColors get colors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
}
