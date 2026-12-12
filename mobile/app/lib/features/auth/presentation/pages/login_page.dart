import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_state.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_form_layout.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_step.dart';

/// Sign in with a password or with an emailed code. On success the session
/// is saved and the router moves to Home.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => const _LoginView();
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRouter.welcomeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        final bloc = context.read<LoginBloc>();
        final isCodeStep = state.step == AuthFormStep.code;
        final isPassword = state.method == LoginMethod.password;
        final title = isCodeStep ? l10n.loginCodeTitle : l10n.loginTitle;
        final subtitle = isCodeStep
            ? l10n.loginCodeSubtitle(state.email.trim())
            : isPassword
            ? l10n.loginSubtitlePassword
            : l10n.loginSubtitleCode;
        final submitLabel = isPassword
            ? l10n.signIn
            : isCodeStep
            ? l10n.verifyAndSignIn
            : l10n.sendVerificationCode;
        final canSubmit =
            !isCodeStep || state.code.length == AuthValidator.codeLength;

        return PopScope(
          canPop: !isCodeStep,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              bloc.add(const ReturnToLoginDetails());
            }
          },
          child: AuthFormLayout(
            title: title,
            subtitle: subtitle,
            errorMessage: state.failure?.message(l10n),
            isSubmitting: state.isSubmitting,
            loadingTitle: isPassword || isCodeStep
                ? l10n.authLoadingSignIn
                : null,
            submitLabel: submitLabel,
            onSubmit: canSubmit ? () => bloc.add(const SubmitLogin()) : null,
            onBack: () => isCodeStep
                ? bloc.add(const ReturnToLoginDetails())
                : _goBack(context),
            footerPrompt: l10n.noAccountPrompt,
            footerActionLabel: l10n.createAccount,
            onFooterAction: () =>
                context.pushReplacementNamed(AppRouter.signupName),
            fields: [
              if (isCodeStep)
                VerificationCodeStep(
                  email: state.email.trim(),
                  code: state.code,
                  changeLabel: l10n.changeEmail,
                  resendSecondsLeft: state.resendSecondsLeft,
                  enabled: !state.isSubmitting,
                  onCodeChanged: (code) => bloc.add(ChangeLoginCode(code)),
                  onChange: () => bloc.add(const ReturnToLoginDetails()),
                  onResend: () => bloc.add(const ResendLoginCode()),
                )
              else
                _LoginFields(state: state),
            ],
          ),
        );
      },
    );
  }
}

class _LoginFields extends StatefulWidget {
  const _LoginFields({required this.state});

  final LoginState state;

  @override
  State<_LoginFields> createState() => _LoginFieldsState();
}

class _LoginFieldsState extends State<_LoginFields> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.state.email,
  );
  late final TextEditingController _passwordController = TextEditingController(
    text: widget.state.password,
  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final state = widget.state;
    final bloc = context.read<LoginBloc>();
    final isPassword = state.method == LoginMethod.password;
    void submit(String _) => bloc.add(const SubmitLogin());

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CommonTextField(
            label: l10n.emailLabel,
            hintText: l10n.emailHint,
            controller: _emailController,
            prefixIcon: LucideIcons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: isPassword
                ? TextInputAction.next
                : TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            enabled: !state.isSubmitting,
            onChanged: (value) => bloc.add(ChangeLoginEmail(value)),
            onSubmitted: isPassword ? null : submit,
          ),
          if (!isPassword)
            Align(
              alignment: Alignment.centerRight,
              child: AuthTextAction(
                label: l10n.signInWithPasswordInstead,
                icon: LucideIcons.lock,
                color: colors.textMuted,
                onTap: () =>
                    bloc.add(const ChangeLoginMethod(LoginMethod.password)),
              ),
            ),
          if (isPassword) ...[
            const SizedBox(height: AppSize.space_16),
            CommonTextField(
              label: l10n.passwordLabel,
              hintText: l10n.passwordHint,
              controller: _passwordController,
              prefixIcon: LucideIcons.lock,
              obscureText: !state.isPasswordVisible,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              enabled: !state.isSubmitting,
              onChanged: (value) => bloc.add(ChangeLoginPassword(value)),
              onSubmitted: submit,
              suffix: IconButton(
                tooltip: state.isPasswordVisible
                    ? l10n.hidePassword
                    : l10n.showPassword,
                onPressed: () =>
                    bloc.add(const ToggleLoginPasswordVisibility()),
                icon: Icon(
                  state.isPasswordVisible
                      ? LucideIcons.eyeOff
                      : LucideIcons.eye,
                  size: AppSize.icon_16,
                  color: colors.textMuted,
                ),
              ),
            ),
            if (state.hasPasswordFailed)
              Align(
                alignment: Alignment.centerRight,
                child: AuthTextAction(
                  label: l10n.forgotPasswordUseCode,
                  icon: LucideIcons.keyRound,
                  color: colors.mintDeep,
                  onTap: () =>
                      bloc.add(const ChangeLoginMethod(LoginMethod.code)),
                ),
              ),
          ],
          const SizedBox(height: AppSize.space_16),
        ],
      ),
    );
  }
}
