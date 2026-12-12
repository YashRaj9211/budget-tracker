import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/auth/presentation/widgets/onboarding_art.dart';

/// First screen for signed-out users (`/auth` on the web).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => const _WelcomeView();
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView();

  /// Share of the screen height the illustration takes, edge to edge.
  static const double _artShare = 0.52;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final artHeight = math.max(
      AppSize.height_240,
      MediaQuery.sizeOf(context).height * _artShare,
    );
    return Scaffold(
      backgroundColor: colors.canvas,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: artHeight,
              child: const OnboardingArt(
                asset: AppAssets.onboardingWelcome,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                fallbackSize: AppSize.height_140,
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.padding_24,
                  AppSize.padding_24,
                  AppSize.padding_24,
                  AppSize.padding_24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _BrandRow(),
                    const SizedBox(height: AppSize.space_16),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.welcomeTitle,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_28,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                          height: AppSize.lineHeight_tight,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSize.space_12),
                    Text(
                      l10n.welcomeDescription,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_14,
                        color: colors.textMuted,
                        height: AppSize.lineHeight_relaxed,
                      ),
                    ),
                    const SizedBox(height: AppSize.space_32),
                    const Spacer(),
                    CommonButton(
                      label: l10n.createAccount,
                      height: AppSize.height_52,
                      labelFontSize: AppSize.fontSize_14,
                      onPressed: () => context.pushNamed(AppRouter.signupName),
                    ),
                    const SizedBox(height: AppSize.space_8),
                    Center(
                      child: AuthTextAction(
                        label: l10n.haveAccountLink,
                        color: colors.text,
                        fontSize: AppSize.fontSize_14,
                        onTap: () => context.pushNamed(AppRouter.loginName),
                      ),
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

/// Logo, wordmark and the plain lowercase tagline in one quiet row.
class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        CommonAppLogo(size: AppSize.icon_24, semanticLabel: l10n.appTitle),
        const SizedBox(width: AppSize.space_8),
        Text(
          l10n.brandName,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            fontWeight: FontWeight.w500,
            color: colors.text,
          ),
        ),
        const SizedBox(width: AppSize.space_8),
        Flexible(
          child: Text(
            l10n.brandTagline,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
