import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_event.dart';

/// "Session security" card with an inline log-out confirmation.
class ProfileLogoutCard extends StatefulWidget {
  const ProfileLogoutCard({super.key});

  @override
  State<ProfileLogoutCard> createState() => _ProfileLogoutCardState();
}

class _ProfileLogoutCardState extends State<ProfileLogoutCard> {
  bool _isConfirming = false;

  void _setConfirming(bool value) => setState(() => _isConfirming = value);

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
              Icon(
                LucideIcons.shieldAlert,
                size: AppSize.icon_16,
                color: colors.danger,
              ),
              const SizedBox(width: AppSize.space_8),
              Expanded(
                child: Text(
                  l10n.sessionSecurityTitle,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    fontWeight: FontWeight.w500,
                    color: colors.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_12),
          Text(
            l10n.sessionSecurityBody,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
              height: AppSize.lineHeight_relaxed,
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          if (_isConfirming) ...[
            Text(
              l10n.logOutQuestion,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_12),
            Row(
              children: [
                Expanded(
                  child: CommonButton(
                    label: l10n.logOutConfirm,
                    variant: CommonButtonVariant.danger,
                    leadingIcon: LucideIcons.logOut,
                    labelFontSize: AppSize.fontSize_14,
                    onPressed: () =>
                        context.read<AuthBloc>().add(const LogOut()),
                  ),
                ),
                const SizedBox(width: AppSize.space_8),
                Expanded(
                  child: CommonButton(
                    label: l10n.cancel,
                    variant: CommonButtonVariant.outline,
                    labelFontSize: AppSize.fontSize_14,
                    onPressed: () => _setConfirming(false),
                  ),
                ),
              ],
            ),
          ] else
            CommonButton(
              label: l10n.logOut,
              variant: CommonButtonVariant.dangerOutline,
              leadingIcon: LucideIcons.logOut,
              labelFontSize: AppSize.fontSize_14,
              onPressed: () => _setConfirming(true),
            ),
        ],
      ),
    );
  }
}
