import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_state.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_form_layout.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_step.dart';

/// Create an account: details first, then the emailed code.
class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) => const _SignupView();
}

class _SignupView extends StatelessWidget {
  const _SignupView();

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
    return BlocBuilder<SignupBloc, SignupState>(
      builder: (context, state) {
        final bloc = context.read<SignupBloc>();
        final isCodeStep = state.step == AuthFormStep.code;
        final canSubmit =
            !isCodeStep || state.code.length == AuthValidator.codeLength;

        return PopScope(
          canPop: !isCodeStep,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              bloc.add(const ReturnToSignupDetails());
            }
          },
          child: AuthFormLayout(
            title: isCodeStep ? l10n.signupCodeTitle : l10n.signupTitle,
            subtitle: isCodeStep
                ? l10n.signupCodeSubtitle(state.email.trim())
                : l10n.signupSubtitle,
            errorMessage: state.failure?.message(l10n),
            isSubmitting: state.isSubmitting,
            loadingTitle: isCodeStep ? l10n.authLoadingSetup : null,
            submitLabel: isCodeStep
                ? l10n.verifyAndCreateAccount
                : l10n.continueToVerification,
            onSubmit: canSubmit ? () => bloc.add(const SubmitSignup()) : null,
            onBack: () => isCodeStep
                ? bloc.add(const ReturnToSignupDetails())
                : _goBack(context),
            footerPrompt: l10n.haveAccountPrompt,
            footerActionLabel: l10n.signIn,
            onFooterAction: () =>
                context.pushReplacementNamed(AppRouter.loginName),
            fields: [
              if (isCodeStep)
                VerificationCodeStep(
                  email: state.email.trim(),
                  code: state.code,
                  changeLabel: l10n.changeDetails,
                  resendSecondsLeft: state.resendSecondsLeft,
                  enabled: !state.isSubmitting,
                  onCodeChanged: (code) => bloc.add(ChangeSignupCode(code)),
                  onChange: () => bloc.add(const ReturnToSignupDetails()),
                  onResend: () => bloc.add(const ResendSignupCode()),
                )
              else
                _SignupFields(state: state),
            ],
          ),
        );
      },
    );
  }
}

class _SignupFields extends StatefulWidget {
  const _SignupFields({required this.state});

  final SignupState state;

  @override
  State<_SignupFields> createState() => _SignupFieldsState();
}

class _SignupFieldsState extends State<_SignupFields> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.state.name,
  );
  late final TextEditingController _usernameController = TextEditingController(
    text: widget.state.username,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.state.email,
  );
  late final TextEditingController _passwordController = TextEditingController(
    text: widget.state.password,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.state.phone,
  );
  final FocusNode _usernameFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Back from the code step because the username was taken (409).
    final state = widget.state;
    if (state.usernameFocusRequest > 0 &&
        state.status == AuthFormStatus.failure) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _usernameFocusNode.requestFocus();
        }
      });
    }
  }

  @override
  void didUpdateWidget(_SignupFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    final state = widget.state;
    // The username is suggested from the name, or normalized while typing.
    if (state.username != _usernameController.text) {
      _usernameController.value = TextEditingValue(
        text: state.username,
        selection: TextSelection.collapsed(offset: state.username.length),
      );
    }
    if (state.usernameFocusRequest != oldWidget.state.usernameFocusRequest) {
      _usernameFocusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _usernameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final state = widget.state;
    final bloc = context.read<SignupBloc>();
    final enabled = !state.isSubmitting;

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CommonTextField(
            label: l10n.fullNameLabel,
            hintText: l10n.fullNameHint,
            controller: _nameController,
            prefixIcon: LucideIcons.user,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            enabled: enabled,
            onChanged: (value) => bloc.add(ChangeSignupName(value)),
          ),
          const SizedBox(height: AppSize.space_14),
          CommonTextField(
            label: l10n.usernameLabel,
            hintText: l10n.usernameHint,
            controller: _usernameController,
            focusNode: _usernameFocusNode,
            prefixIcon: LucideIcons.sparkles,
            isMonospace: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newUsername],
            enabled: enabled,
            onChanged: (value) => bloc.add(ChangeSignupUsername(value)),
            below: _UsernameStatus(state: state),
          ),
          const SizedBox(height: AppSize.space_14),
          CommonTextField(
            label: l10n.emailLabel,
            hintText: l10n.emailHint,
            controller: _emailController,
            prefixIcon: LucideIcons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            enabled: enabled,
            onChanged: (value) => bloc.add(ChangeSignupEmail(value)),
          ),
          const SizedBox(height: AppSize.space_14),
          CommonTextField(
            label: l10n.passwordLabel,
            hintText: l10n.passwordHint,
            controller: _passwordController,
            prefixIcon: LucideIcons.lock,
            obscureText: !state.isPasswordVisible,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            enabled: enabled,
            onChanged: (value) => bloc.add(ChangeSignupPassword(value)),
            suffix: IconButton(
              tooltip: state.isPasswordVisible
                  ? l10n.hidePassword
                  : l10n.showPassword,
              onPressed: () => bloc.add(const ToggleSignupPasswordVisibility()),
              icon: Icon(
                state.isPasswordVisible ? LucideIcons.eyeOff : LucideIcons.eye,
                size: AppSize.icon_16,
                color: colors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: AppSize.space_14),
          CommonTextField(
            label: l10n.phoneLabel,
            trailingLabel: l10n.optionalLabel,
            hintText: l10n.phoneHint,
            controller: _phoneController,
            prefixIcon: LucideIcons.phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumber],
            enabled: enabled,
            onChanged: (value) => bloc.add(ChangeSignupPhone(value)),
            onSubmitted: (_) => bloc.add(const SubmitSignup()),
          ),
          const SizedBox(height: AppSize.space_14),
        ],
      ),
    );
  }
}

/// "Checking availability...", "@name is available" or the reason it is not.
class _UsernameStatus extends StatelessWidget {
  const _UsernameStatus({required this.state});

  final SignupState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final (text, color) = switch (state.usernameCheck) {
      UsernameCheckStatus.idle => (null, colors.textMuted),
      UsernameCheckStatus.checking => (l10n.usernameChecking, colors.textMuted),
      UsernameCheckStatus.available => (
        l10n.usernameAvailable(state.username),
        colors.text,
      ),
      UsernameCheckStatus.unavailable => (
        state.usernameUnavailableReason ??
            (AuthValidator.isValidUsername(state.username)
                ? l10n.usernameUnavailable
                : l10n.errorUsernameInvalid),
        colors.danger,
      ),
    };
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_11,
          color: color,
        ),
      ),
    );
  }
}
