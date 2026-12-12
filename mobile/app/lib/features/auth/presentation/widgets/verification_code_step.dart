import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/onboarding_art.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_input.dart';

/// Code step of login and sign-up: the envelope illustration, the six boxes
/// and the change / resend links. The email itself is in the page subtitle.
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
        const SizedBox(
          height: AppSize.height_160,
          child: OnboardingArt(
            asset: AppAssets.onboardingEmail,
            fallbackSize: AppSize.height_64,
          ),
        ),
        const SizedBox(height: AppSize.space_24),
        VerificationCodeInput(
          code: code,
          onChanged: onCodeChanged,
          enabled: enabled,
        ),
        const SizedBox(height: AppSize.space_8),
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
