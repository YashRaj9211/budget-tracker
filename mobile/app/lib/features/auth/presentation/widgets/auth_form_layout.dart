import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_error_banner.dart';
import 'package:flutter_app/common_components/common_hatch_pattern.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_wave.dart';

/// Shared frame of the login and sign-up screens: mint wave header with back
/// button and logo badge, title, error box, fields, the main button, and the
/// footer link with the faint logo watermark.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.card,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(child: _FormHeader(onBack: onBack)),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.padding_24,
                  AppSize.padding_4,
                  AppSize.padding_24,
                  AppSize.padding_24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_20,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                          tracking: AppSize.tracking_tight,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSize.space_4),
                    Text(
                      subtitle,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                        height: AppSize.lineHeight_relaxed,
                      ),
                    ),
                    const SizedBox(height: AppSize.space_20),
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
                      trailingIcon: LucideIcons.arrowRight,
                      hasShadow: true,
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
          ),
        ],
      ),
    );
  }
}

class _FormHeader extends StatelessWidget {
  const _FormHeader({required this.onBack});

  final VoidCallback onBack;

  /// Extra space around the 36 px back button for a 48 px touch target.
  static const double _hitSlop = (AppSize.height_48 - AppSize.height_36) / 2;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: AppSize.height_112 + topInset,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.mintGradientHeaderStart,
                    AppColors.mint100,
                    AppColors.mintGradientEnd,
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: CommonHatchPattern()),
          const Positioned(
            left: 0,
            right: 0,
            bottom: -AppSize.space_4,
            height: AppSize.height_56,
            child: AuthWave(shape: AuthWaveShape.header),
          ),
          Positioned(
            top: topInset + AppSize.padding_16 - _hitSlop,
            left: AppSize.padding_20 - _hitSlop,
            right: AppSize.padding_20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _BackButton(onPressed: onBack),
                const _LogoBadge(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: context.l10n.goBack,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onPressed,
        radius: AppSize.height_24,
        child: SizedBox.square(
          dimension: AppSize.height_48,
          child: Center(
            child: Container(
              width: AppSize.height_36,
              height: AppSize.height_36,
              decoration: BoxDecoration(
                color: colors.card.withValues(alpha: AppSize.opacity_80),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white60,
                  width: AppSize.border_1,
                ),
              ),
              child: Icon(
                LucideIcons.arrowLeft,
                size: AppSize.icon_16,
                color: colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card.withValues(alpha: AppSize.opacity_80),
        borderRadius: BorderRadius.circular(AppSize.radius_full),
        border: Border.all(color: AppColors.white60, width: AppSize.border_1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSize.padding_6,
          AppSize.padding_4,
          AppSize.padding_12,
          AppSize.padding_4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CommonAppLogo(size: AppSize.icon_20),
            const SizedBox(width: AppSize.space_6),
            Text(
              context.l10n.brandName,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_11,
                fontWeight: FontWeight.w700,
                color: colors.ink,
                tracking: AppSize.tracking_wide,
              ),
            ),
          ],
        ),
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

  /// Watermark opacity: `opacity-20` on the slot times `opacity-60` on the
  /// image.
  static const double _watermarkOpacity =
      AppSize.opacity_20 * AppSize.opacity_60;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned(
          right: 0,
          bottom: -AppSize.space_12,
          child: IgnorePointer(
            child: Opacity(
              opacity: _watermarkOpacity,
              child: CommonAppLogo(size: AppSize.height_96, isGrayscale: true),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSize.padding_12),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                prompt,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
              AuthTextAction(
                label: actionLabel,
                color: colors.fg,
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w600,
                onTap: onAction,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
