import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_clay_blob.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_state.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_field.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_inline_prompt.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_scene.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_stage.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/member_card.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_input.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_step.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Create an account, one question at a time: name, email, password, code.
class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) => const _SignupView();
}

class _SignupView extends StatelessWidget {
  const _SignupView();

  void _goBack(BuildContext context, SignupState state) {
    if (state.step != SignupStep.name) {
      context.read<SignupBloc>().add(const ShowPreviousSignupStep());
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRouter.welcomeName);
    }
  }

  static Color _color(SignupStep step) => switch (step) {
    SignupStep.name => AppColors.warningSoftLight,
    SignupStep.email => AppColors.lavender100,
    SignupStep.password => AppColors.canvasLight,
    SignupStep.code => AppColors.mint100,
  };

  static String _title(SignupStep step, AppLocalizations l10n) =>
      switch (step) {
        SignupStep.name => l10n.signupNameTitle,
        SignupStep.email => l10n.signupEmailTitle,
        SignupStep.password => l10n.signupPasswordTitle,
        SignupStep.code => l10n.codeTitle,
      };

  static int _typedLength(SignupState state) => switch (state.step) {
    SignupStep.name => state.name.length,
    SignupStep.email => state.email.length,
    SignupStep.password => 0,
    SignupStep.code => state.code.length,
  };

  static String _passwordNote(String password, AppLocalizations l10n) {
    final left = AuthValidator.minPasswordLength - password.length;
    return switch (left) {
      AuthValidator.minPasswordLength => l10n.passwordAtLeast(left),
      > 0 => l10n.passwordMoreToGo(left),
      _ => l10n.passwordLongEnough,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SignupBloc, SignupState>(
      builder: (context, state) {
        final bloc = context.read<SignupBloc>();
        final step = state.step;
        final isCode = step == SignupStep.code;
        final isPassword = step == SignupStep.password;
        final failure = state.failure;
        // The server said the email is taken: offer the other way in.
        final canSignInInstead =
            step == SignupStep.name ||
            (step == SignupStep.email &&
                failure is ValidationFailure &&
                failure.serverMessage != null);

        return PopScope(
          canPop: step == SignupStep.name,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              bloc.add(const ShowPreviousSignupStep());
            }
          },
          child: AuthScene(
            stage: AuthStage(
              kind: isCode ? AuthSceneKind.mail : AuthSceneKind.card,
              color: _color(step),
              typedLength: _typedLength(state),
              eyes: !isPassword
                  ? BlobEyes.open
                  : state.isPasswordVisible
                  ? BlobEyes.peek
                  : BlobEyes.closed,
              stepKey: step,
              card: MemberCardData(
                name: state.name.trim(),
                username: state.username,
                email: state.email.trim(),
                budgetMinor: state.starterAmountMinor,
              ),
            ),
            progress: l10n.introStepOf(
              step.index + 1,
              SignupStep.values.length,
            ),
            title: _title(step, l10n),
            note: switch (step) {
              SignupStep.code => VerificationCodeNote(
                email: state.email.trim(),
                onChange: () => bloc.add(const ReturnToSignupEmail()),
              ),
              _ => Text(switch (step) {
                SignupStep.name => l10n.signupNameNote,
                SignupStep.email => l10n.signupEmailNote,
                _ => _passwordNote(state.password, l10n),
              }, style: AuthScene.noteStyle(context)),
            },
            errorMessage: failure?.message(l10n),
            isSubmitting: state.isSubmitting,
            loadingTitle: isCode ? l10n.authLoadingSetup : null,
            submitLabel: switch (step) {
              SignupStep.name || SignupStep.email => l10n.introContinue,
              SignupStep.password => l10n.sendMyCode,
              SignupStep.code => l10n.createAccount,
            },
            onSubmit: isCode && state.code.length < AuthValidator.codeLength
                ? null
                : () => bloc.add(const SubmitSignup()),
            onBack: () => _goBack(context, state),
            footer: [
              if (isCode)
                VerificationCodeResend(
                  secondsLeft: state.resendSecondsLeft,
                  enabled: !state.isSubmitting,
                  onResend: () => bloc.add(const ResendSignupCode()),
                )
              else if (canSignInInstead)
                Center(
                  child: AuthTextAction(
                    label: step == SignupStep.name
                        ? l10n.haveAccountLink
                        : l10n.signInInstead,
                    color: context.colors.text,
                    fontSize: AppSize.fontSize_14,
                    onTap: () =>
                        context.pushReplacementNamed(AppRouter.loginName),
                  ),
                ),
            ],
            fields: [
              switch (step) {
                SignupStep.name => _NameFields(
                  key: const ValueKey(SignupStep.name),
                  state: state,
                ),
                SignupStep.email => _EmailFields(
                  key: const ValueKey(SignupStep.email),
                  state: state,
                ),
                SignupStep.password => _PasswordFields(
                  key: const ValueKey(SignupStep.password),
                  state: state,
                ),
                SignupStep.code => VerificationCodeInput(
                  code: state.code,
                  enabled: !state.isSubmitting,
                  onChanged: (code) => bloc.add(ChangeSignupCode(code)),
                ),
              },
            ],
          ),
        );
      },
    );
  }
}

/// Name, with the username made from it. The username gets its own field when
/// the user wants another one or the suggested one is taken.
class _NameFields extends StatefulWidget {
  const _NameFields({super.key, required this.state});

  final SignupState state;

  @override
  State<_NameFields> createState() => _NameFieldsState();
}

class _NameFieldsState extends State<_NameFields> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.state.name,
  );
  late final TextEditingController _usernameController = TextEditingController(
    text: widget.state.username,
  );
  late final FocusNode _usernameFocusNode = FocusNode();

  @override
  void didUpdateWidget(_NameFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    final username = widget.state.username;
    // The username is suggested from the name, or normalized while typing.
    if (username != _usernameController.text) {
      _usernameController.value = TextEditingValue(
        text: username,
        selection: TextSelection.collapsed(offset: username.length),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _usernameFocusNode.dispose();
    super.dispose();
  }

  void _editUsername() {
    context.read<SignupBloc>().add(const EditSignupUsername());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _usernameFocusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final bloc = context.read<SignupBloc>();
    void submit() => bloc.add(const SubmitSignup());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          label: l10n.fullNameLabel,
          isLabelVisible: false,
          controller: _nameController,
          autofocus: state.name.isEmpty,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          onChanged: (value) => bloc.add(ChangeSignupName(value)),
          onSubmitted: submit,
        ),
        if (state.isUsernameEdited) ...[
          const SizedBox(height: AppSize.space_12),
          AuthField(
            label: l10n.usernameLabel,
            prefixText: '@',
            controller: _usernameController,
            focusNode: _usernameFocusNode,
            autofillHints: const [AutofillHints.newUsername],
            onChanged: (value) => bloc.add(ChangeSignupUsername(value)),
            onSubmitted: submit,
          ),
        ],
        if (state.failure == null &&
            AuthValidator.isValidUsername(state.username))
          _UsernameLine(state: state, onChange: _editUsername),
      ],
    );
  }
}

class _UsernameLine extends StatelessWidget {
  const _UsernameLine({required this.state, required this.onChange});

  final SignupState state;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isTaken = state.usernameCheck == UsernameCheckStatus.unavailable;
    final text = switch (state.usernameCheck) {
      UsernameCheckStatus.unavailable =>
        state.usernameUnavailableReason ?? l10n.usernameUnavailable,
      _ when !state.isUsernameEdited => l10n.usernameWillBe(state.username),
      UsernameCheckStatus.available => l10n.usernameAvailable(state.username),
      UsernameCheckStatus.checking => l10n.usernameChecking,
      UsernameCheckStatus.idle => null,
    };
    if (text == null) {
      return const SizedBox.shrink();
    }
    if (!state.isUsernameEdited && !isTaken) {
      return AuthInlinePrompt(
        text: '$text ',
        actionLabel: l10n.change,
        alignment: WrapAlignment.start,
        onTap: onChange,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSize.padding_8),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            color: isTaken ? colors.danger : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Email, and a phone number for those who want to add one.
class _EmailFields extends StatefulWidget {
  const _EmailFields({super.key, required this.state});

  final SignupState state;

  @override
  State<_EmailFields> createState() => _EmailFieldsState();
}

class _EmailFieldsState extends State<_EmailFields> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.state.email,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.state.phone,
  );
  late bool _isPhoneShown = widget.state.phone.isNotEmpty;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SignupBloc>();
    void submit() => bloc.add(const SubmitSignup());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          label: l10n.emailLabel,
          isLabelVisible: false,
          hintText: l10n.emailHint,
          controller: _emailController,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onChanged: (value) => bloc.add(ChangeSignupEmail(value)),
          onSubmitted: submit,
        ),
        if (_isPhoneShown) ...[
          const SizedBox(height: AppSize.space_12),
          AuthField(
            label: l10n.phoneOptionalLabel,
            controller: _phoneController,
            autofocus: widget.state.phone.isEmpty,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            onChanged: (value) => bloc.add(ChangeSignupPhone(value)),
            onSubmitted: submit,
          ),
        ] else
          Align(
            alignment: Alignment.centerLeft,
            child: AuthTextAction(
              label: l10n.addPhone,
              color: context.colors.text,
              fontSize: AppSize.fontSize_14,
              onTap: () => setState(() => _isPhoneShown = true),
            ),
          ),
      ],
    );
  }
}

class _PasswordFields extends StatefulWidget {
  const _PasswordFields({super.key, required this.state});

  final SignupState state;

  @override
  State<_PasswordFields> createState() => _PasswordFieldsState();
}

class _PasswordFieldsState extends State<_PasswordFields> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.state.password,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final bloc = context.read<SignupBloc>();
    return AuthField(
      label: l10n.passwordLabel,
      isLabelVisible: false,
      controller: _controller,
      autofocus: true,
      enabled: !state.isSubmitting,
      obscureText: !state.isPasswordVisible,
      autofillHints: const [AutofillHints.newPassword],
      actionLabel: state.isPasswordVisible ? l10n.hide : l10n.show,
      onAction: () => bloc.add(const ToggleSignupPasswordVisibility()),
      onChanged: (value) => bloc.add(ChangeSignupPassword(value)),
      onSubmitted: () => bloc.add(const SubmitSignup()),
    );
  }
}
