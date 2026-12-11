import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

/// Email and phone rows.
class ProfileContactCard extends StatelessWidget {
  const ProfileContactCard({super.key, required this.user});

  final UserEntity user;

  /// `border-fg/5` between rows.
  static const double _dividerAlpha = 0.05;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CommonCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _ContactRow(
            icon: LucideIcons.mail,
            label: l10n.emailRowLabel,
            value: user.email.isEmpty ? l10n.notProvided : user.email,
          ),
          Divider(
            height: AppSize.height_1,
            thickness: AppSize.border_1,
            color: context.colors.fg.withValues(alpha: _dividerAlpha),
          ),
          _ContactRow(
            icon: LucideIcons.phone,
            label: l10n.phoneRowLabel,
            value: user.phone ?? l10n.notProvided,
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_20,
        vertical: AppSize.padding_14,
      ),
      child: Row(
        children: [
          Icon(icon, size: AppSize.icon_16, color: colors.textMuted),
          const SizedBox(width: AppSize.space_12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
