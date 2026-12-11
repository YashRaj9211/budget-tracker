import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_hatch_pattern.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_wave.dart';

/// First screen for signed-out users (`/auth` on the web).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => const _WelcomeView();
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.card,
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _Hero()),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.padding_24,
                  AppSize.padding_8,
                  AppSize.padding_24,
                  AppSize.padding_32,
                ),
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.welcomeTitle,
                        textAlign: TextAlign.center,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_24,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                          tracking: AppSize.tracking_tight,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSize.space_8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSize.width_280,
                      ),
                      child: Text(
                        l10n.welcomeDescription,
                        textAlign: TextAlign.center,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          color: colors.textMuted,
                          height: AppSize.lineHeight_relaxed,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSize.space_32),
                    CommonButton(
                      label: l10n.createAccount,
                      height: AppSize.height_50,
                      isUppercase: true,
                      hasShadow: true,
                      trailingIcon: LucideIcons.arrowRight,
                      onPressed: () => context.pushNamed(AppRouter.signupName),
                    ),
                    const SizedBox(height: AppSize.space_12),
                    CommonButton(
                      label: l10n.signIn,
                      variant: CommonButtonVariant.surface,
                      isUppercase: true,
                      onPressed: () => context.pushNamed(AppRouter.loginName),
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

/// Mint gradient with hatch, wave edge, logo tile and wordmark.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final topInset = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: AppSize.height_320 + topInset,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.mintGradientWelcomeStart,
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
            height: AppSize.height_80,
            child: AuthWave(shape: AuthWaveShape.hero),
          ),
          Positioned.fill(
            top: topInset,
            child: Transform.translate(
              offset: const Offset(0, -AppSize.space_8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _LogoTile(),
                  const SizedBox(height: AppSize.space_14),
                  Text(
                    l10n.brandName,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_24,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                      tracking: AppSize.tracking_tight,
                    ),
                  ),
                  Text(
                    l10n.brandTagline.toUpperCase(),
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_11,
                      fontWeight: FontWeight.w500,
                      color: colors.ink.withValues(alpha: AppSize.opacity_70),
                      tracking: AppSize.tracking_widest,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSize.height_96,
      height: AppSize.height_96,
      padding: const EdgeInsets.all(AppSize.padding_4),
      decoration: BoxDecoration(
        color: AppColors.white40,
        borderRadius: BorderRadius.circular(AppSize.radius_28),
        border: Border.all(color: AppColors.white70, width: AppSize.border_2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.logoShadow,
            blurRadius: AppSize.blur_24,
            offset: Offset(0, AppSize.shadowOffset_12),
          ),
        ],
      ),
      child: CommonAppLogo(
        size: AppSize.height_96,
        semanticLabel: context.l10n.appTitle,
      ),
    );
  }
}
