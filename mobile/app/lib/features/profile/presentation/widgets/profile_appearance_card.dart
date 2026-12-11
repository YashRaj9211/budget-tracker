import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_event.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_state.dart';

/// System / light / dark choice, saved on the device.
class ProfileAppearanceCard extends StatelessWidget {
  const ProfileAppearanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSize.height_40,
                height: AppSize.height_40,
                decoration: BoxDecoration(
                  color: colors.lavender,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.palette,
                  size: AppSize.icon_18,
                  color: colors.ink,
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appearanceTitle,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_14,
                        fontWeight: FontWeight.w500,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      l10n.appearanceSubtitle,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_12),
          BlocSelector<ThemeBloc, ThemeState, ThemePreference>(
            selector: (state) => state.preference,
            builder: (context, selected) => Row(
              children: [
                for (final (index, preference)
                    in ThemePreference.values.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSize.space_8),
                  Expanded(
                    child: _ThemeOption(
                      key: ValueKey(preference),
                      preference: preference,
                      isSelected: preference == selected,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    super.key,
    required this.preference,
    required this.isSelected,
  });

  final ThemePreference preference;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final label = switch (preference) {
      ThemePreference.system => l10n.themeSystem,
      ThemePreference.light => l10n.themeLight,
      ThemePreference.dark => l10n.themeDark,
    };
    final radius = BorderRadius.circular(AppSize.radius_12);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? colors.ink : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isSelected
              ? BorderSide.none
              : BorderSide(
                  color: colors.fg.withValues(alpha: AppSize.opacity_10),
                  width: AppSize.border_1,
                ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () =>
              context.read<ThemeBloc>().add(ChangeThemePreference(preference)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.height_48),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? colors.textOnInk : colors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
