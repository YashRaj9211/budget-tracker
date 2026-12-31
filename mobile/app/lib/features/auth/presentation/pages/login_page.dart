import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_clay_blob.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_state.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_field.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_inline_prompt.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_scene.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_stage.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_input.dart';
import 'package:flutter_app/features/auth/presentation/widgets/verification_code_step.dart';

/// Sign in with a password or with an emailed code. On success the session
/// is saved and the router moves to Home.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => const _LoginView();
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final state = context.read<LoginBloc>().state;
    _emailController = TextEditingController(text: state.email);
    _passwordController = TextEditingController(text: state.password);
    // The blobs shut their eyes while the password has the cursor.
    _passwordFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _passwordFocusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  void _goBack(LoginState state) {
    final bloc = context.read<LoginBloc>();
    if (state.step == AuthFormStep.code) {
      bloc.add(const ReturnToLoginDetails());
    } else if (state.method == LoginMethod.code) {
      bloc.add(const ChangeLoginMethod(LoginMethod.password));
    } else if (context.canPop()) {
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
        final isCode = state.step == AuthFormStep.code;
        final isPassword = state.method == LoginMethod.password;
        void submit() => bloc.add(const SubmitLogin());

        return PopScope(
          canPop: !isCode && isPassword,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _goBack(state);
            }
          },
          child: AuthScene(
            stage: AuthStage(
              kind: isCode ? AuthSceneKind.mail : AuthSceneKind.group,
              color: AppColors.warningSoftLight,
              typedLength: isCode ? state.code.length : state.email.length,
              eyes: isCode || !isPassword || !_passwordFocusNode.hasFocus
                  ? BlobEyes.open
                  : state.isPasswordVisible
                  ? BlobEyes.peek
                  : BlobEyes.closed,
              stepKey: (state.step, state.method),
            ),
            title: isCode
                ? l10n.codeTitle
                : isPassword
                ? l10n.loginTitle
                : l10n.loginByCodeTitle,
            note: isCode
                ? VerificationCodeNote(
                    email: state.email.trim(),
                    onChange: () => bloc.add(const ReturnToLoginDetails()),
                  )
                : isPassword
                ? null
                : Text(
                    l10n.loginByCodeNote,
                    style: AuthScene.noteStyle(context),
                  ),
            errorMessage: state.failure?.message(l10n),
            isSubmitting: state.isSubmitting,
            loadingTitle: isPassword || isCode ? l10n.authLoadingSignIn : null,
            submitLabel: isPassword || isCode ? l10n.signIn : l10n.sendMyCode,
            onSubmit: isCode && state.code.length < AuthValidator.codeLength
                ? null
                : submit,
            onBack: () => _goBack(state),
            footer: isCode
                ? [
                    VerificationCodeResend(
                      secondsLeft: state.resendSecondsLeft,
                      enabled: !state.isSubmitting,
                      onResend: () => bloc.add(const ResendLoginCode()),
                    ),
                  ]
                : [
                    Center(
                      child: AuthTextAction(
                        label: isPassword
                            ? l10n.loginUseCode
                            : l10n.loginUsePassword,
                        color: context.colors.text,
                        fontSize: AppSize.fontSize_14,
                        onTap: () => bloc.add(
                          ChangeLoginMethod(
                            isPassword
                                ? LoginMethod.code
                                : LoginMethod.password,
                          ),
                        ),
                      ),
                    ),
                    AuthInlinePrompt(
                      text: l10n.noAccountPrompt,
                      actionLabel: l10n.createAnAccount,
                      onTap: () =>
                          context.pushReplacementNamed(AppRouter.signupName),
                    ),
                  ],
            fields: [
              if (isCode)
                VerificationCodeInput(
                  code: state.code,
                  enabled: !state.isSubmitting,
                  onChanged: (code) => bloc.add(ChangeLoginCode(code)),
                )
              else
                AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthField(
                        label: l10n.emailLabel,
                        isLabelVisible: isPassword,
                        hintText: isPassword ? null : l10n.emailHint,
                        controller: _emailController,
                        autofocus: true,
                        enabled: !state.isSubmitting,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: isPassword
                            ? TextInputAction.next
                            : TextInputAction.done,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (value) => bloc.add(ChangeLoginEmail(value)),
                        onSubmitted: isPassword ? null : submit,
                      ),
                      if (isPassword) ...[
                        const SizedBox(height: AppSize.space_12),
                        AuthField(
                          label: l10n.passwordLabel,
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          enabled: !state.isSubmitting,
                          obscureText: !state.isPasswordVisible,
                          autofillHints: const [AutofillHints.password],
                          actionLabel: state.isPasswordVisible
                              ? l10n.hide
                              : l10n.show,
                          onAction: () =>
                              bloc.add(const ToggleLoginPasswordVisibility()),
                          onChanged: (value) =>
                              bloc.add(ChangeLoginPassword(value)),
                          onSubmitted: submit,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
