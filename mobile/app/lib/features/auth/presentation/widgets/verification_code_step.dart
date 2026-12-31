import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_inline_prompt.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_scene.dart';

/// "Enter the 6 digits we sent to …" with a way to change the address.
class VerificationCodeNote extends StatelessWidget {
  const VerificationCodeNote({
    super.key,
    required this.email,
    required this.onChange,
  });

  final String email;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.codeNote, style: AuthScene.noteStyle(context)),
        AuthInlinePrompt(
          text: '$email ',
          actionLabel: l10n.change,
          alignment: WrapAlignment.start,
          onTap: onChange,
        ),
      ],
    );
  }
}

/// "Nothing yet? Send again", with a countdown between two codes.
class VerificationCodeResend extends StatelessWidget {
  const VerificationCodeResend({
    super.key,
    required this.secondsLeft,
    required this.onResend,
    this.enabled = true,
  });

  final int secondsLeft;
  final VoidCallback onResend;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthInlinePrompt(
      text: l10n.codeNothingYet,
      actionLabel: secondsLeft > 0
          ? l10n.resendCodeIn(secondsLeft)
          : l10n.resendCode,
      onTap: secondsLeft == 0 && enabled ? onResend : null,
    );
  }
}
