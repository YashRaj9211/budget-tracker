import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_input.dart';

/// Code step of login and sign-up: badge, "Code sent to …", the six boxes,
/// and the change / resend links.
class VerificationCodeStep extends StatelessWidget {
  const VerificationCodeStep({
    super.key,
    required this.email,
    required this.code,
    required this.changeLabel,
    required this.resendSecondsLeft,
    required this.onCodeChanged,
    required this.onChange,
    required this.onResend,
    this.enabled = true,
  });

  final String email;
  final String code;

  /// "Change email" or "Change details".
  final String changeLabel;
  final int resendSecondsLeft;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onChange;
  final VoidCallback onResend;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final canResend = resendSecondsLeft == 0 && enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSize.space_8),
        const Center(child: _CodeBadge()),
        const SizedBox(height: AppSize.space_8),
        Text.rich(
          TextSpan(
            text: '${l10n.codeSentTo} ',
            children: [
              TextSpan(
                text: email,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_11,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_11,
            fontWeight: FontWeight.w500,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSize.space_12),
        VerificationCodeInput(
          code: code,
          onChanged: onCodeChanged,
          enabled: enabled,
        ),
        const SizedBox(height: AppSize.space_4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: AuthTextAction(
                label: changeLabel,
                icon: LucideIcons.arrowLeft,
                color: colors.textMuted,
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w400,
                onTap: enabled ? onChange : null,
              ),
            ),
            Flexible(
              child: AuthTextAction(
                label: resendSecondsLeft > 0
                    ? l10n.resendCodeIn(resendSecondsLeft)
                    : l10n.resendCode,
                icon: LucideIcons.refreshCw,
                color: canResend
                    ? colors.mintDeep
                    : colors.textMuted.withValues(alpha: AppSize.opacity_50),
                fontSize: AppSize.fontSize_12,
                onTap: canResend ? onResend : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CodeBadge extends StatelessWidget {
  const _CodeBadge();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: AppSize.height_64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: AppSize.height_64,
            height: AppSize.height_64,
            padding: const EdgeInsets.all(AppSize.padding_6),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppSize.radius_22),
              border: Border.all(color: colors.mint, width: AppSize.border_1),
            ),
            child: const CommonAppLogo(size: AppSize.height_52),
          ),
          Positioned(
            right: -AppSize.space_4,
            bottom: -AppSize.space_4,
            child: Container(
              width: AppSize.height_24,
              height: AppSize.height_24,
              decoration: BoxDecoration(
                color: colors.ink,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.shieldCheck,
                size: AppSize.icon_14,
                color: colors.mint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
