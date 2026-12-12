import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_error_banner.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_loading_view.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';

/// Shared frame of the login and sign-up screens: a plain top bar with back
/// and wordmark, title, error box, fields, the main button and the footer
/// link. While [loadingTitle] is set and a request runs, the whole screen
/// becomes [AuthLoadingView].
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.submitLabel,
    required this.footerPrompt,
    required this.footerActionLabel,
    required this.onBack,
    required this.onFooterAction,
    this.errorMessage,
    this.onSubmit,
    this.isSubmitting = false,
    this.loadingTitle,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String submitLabel;
  final String footerPrompt;
  final String footerActionLabel;
  final VoidCallback onBack;
  final VoidCallback onFooterAction;
  final String? errorMessage;

  /// Null disables the main button.
  final VoidCallback? onSubmit;
  final bool isSubmitting;

  /// "Signing you in" or "Setting up your budget". Null keeps the form on
  /// screen with a busy button, for quick steps like sending a code.
  final String? loadingTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final loading = loadingTitle;
    return Scaffold(
      backgroundColor: colors.canvas,
      body: AnimatedSwitcher(
        duration: AppDurations.normal,
        child: isSubmitting && loading != null
            ? AuthLoadingView(key: const ValueKey(true), title: loading)
            : SafeArea(
                key: const ValueKey(false),
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSize.padding_24,
                          AppSize.padding_8,
                          AppSize.padding_24,
                          AppSize.padding_24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _TopBar(onBack: onBack),
                            const SizedBox(height: AppSize.space_24),
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: AppFontStyles.appFont(
                                  fontSize: AppSize.fontSize_24,
                                  fontWeight: FontWeight.w500,
                                  color: colors.text,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSize.space_8),
                            Text(
                              subtitle,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_14,
                                color: colors.textMuted,
                                height: AppSize.lineHeight_relaxed,
                              ),
                            ),
                            const SizedBox(height: AppSize.space_24),
                            if (errorMessage case final message?) ...[
                              CommonErrorBanner(message: message),
                              const SizedBox(height: AppSize.space_16),
                            ],
                            ...fields,
                            const SizedBox(height: AppSize.space_8),
                            CommonButton(
                              label: submitLabel,
                              loadingLabel: l10n.processing,
                              isLoading: isSubmitting,
                              height: AppSize.height_52,
                              labelFontSize: AppSize.fontSize_14,
                              onPressed: onSubmit,
                            ),
                            const SizedBox(height: AppSize.space_24),
                            const Spacer(),
                            _Footer(
                              prompt: footerPrompt,
                              actionLabel: footerActionLabel,
                              onAction: onFooterAction,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Back on the left, the small logo and wordmark on the right.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return SizedBox(
      height: AppSize.height_48,
      child: Row(
        children: [
          Transform.translate(
            // Pulls the 48 px touch target left so the arrow itself lines
            // up with the 24 px page edge.
            offset: const Offset(-AppSize.space_12, 0),
            child: IconButton(
              tooltip: l10n.goBack,
              onPressed: onBack,
              icon: Icon(
                LucideIcons.arrowLeft,
                size: AppSize.icon_20,
                color: colors.text,
              ),
            ),
          ),
          const Spacer(),
          const CommonAppLogo(size: AppSize.icon_20),
          const SizedBox(width: AppSize.space_8),
          Text(
            l10n.brandName,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.prompt,
    required this.actionLabel,
    required this.onAction,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          prompt,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            color: colors.textMuted,
          ),
        ),
        AuthTextAction(
          label: actionLabel,
          color: colors.text,
          fontSize: AppSize.fontSize_14,
          onTap: onAction,
        ),
      ],
    );
  }
}
