import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_category_icon.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';
import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/onboarding_toggle_pill.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/practice_labels.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/starter_amount_slider.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Words and controls of the current step, below the stage.
class OnboardingPanel extends StatelessWidget {
  const OnboardingPanel({
    super.key,
    required this.state,
    required this.onSignUp,
    required this.onSignIn,
  });

  final OnboardingState state;
  final VoidCallback onSignUp;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSize.radius_28),
        ),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          // One height for all steps, so the stage above keeps its size.
          constraints: const BoxConstraints(minHeight: AppSize.height_300),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSize.padding_24,
              AppSize.padding_24,
              AppSize.padding_24,
              AppSize.padding_16,
            ),
            child: _Entrance(
              key: ValueKey(state.step),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Words(state: state),
                  _Actions(
                    state: state,
                    onSignUp: onSignUp,
                    onSignIn: onSignIn,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A step's words rise and fade in once.
class _Entrance extends StatelessWidget {
  const _Entrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.normal,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * AppSize.space_10),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.state});

  final OnboardingState state;

  static String _title(OnboardingStep step, AppLocalizations l10n) =>
      switch (step) {
        OnboardingStep.welcome => l10n.welcomeTitle,
        OnboardingStep.budget => l10n.introBudgetTitle,
        OnboardingStep.spend => l10n.introSpendTitle,
        OnboardingStep.split => l10n.introSplitTitle(
          MoneyFormat.rounded(practiceDinnerMinor),
        ),
        OnboardingStep.ready => l10n.introReadyTitle,
      };

  static String _body(OnboardingState state, AppLocalizations l10n) =>
      switch (state.step) {
        OnboardingStep.welcome => l10n.welcomeDescription,
        OnboardingStep.budget => l10n.introBudgetBody,
        OnboardingStep.spend => _spendLine(state, l10n),
        OnboardingStep.split => _splitLine(state, l10n),
        OnboardingStep.ready => l10n.introReadyBody,
      };

  static String _spendLine(OnboardingState state, AppLocalizations l10n) {
    if (state.purchases.isEmpty) {
      return l10n.introSpendIdle;
    }
    if (state.tomorrowMinor == 0) {
      return l10n.introSpendAll;
    }
    final tomorrow = MoneyFormat.rounded(state.tomorrowMinor);
    return state.leftTodayMinor < 0
        ? l10n.introSpendOver(tomorrow)
        : l10n.introSpendUnder(tomorrow);
  }

  static String _splitLine(OnboardingState state, AppLocalizations l10n) {
    final share = MoneyFormat.rounded(state.shareMinor);
    final names = [
      for (final friend in DinnerFriend.values)
        if (state.friends.contains(friend)) friend.label(l10n),
    ];
    return switch (names) {
      [final first] => l10n.introOwesOne(first, share),
      [final first, final second] => l10n.introOwesTwo(first, second, share),
      [final first, final second, final third] => l10n.introOwesThree(
        first,
        second,
        third,
        share,
      ),
      _ => l10n.introSplitIdle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final step = state.step;
    final isLive = step == OnboardingStep.spend || step == OnboardingStep.split;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step == OnboardingStep.welcome) ...[
          Row(
            children: [
              CommonAppLogo(
                size: AppSize.icon_24,
                semanticLabel: l10n.appTitle,
              ),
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
          const SizedBox(height: AppSize.space_12),
        ],
        Semantics(
          header: true,
          child: Text(
            _title(step, l10n),
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_26,
              fontWeight: FontWeight.w500,
              color: colors.text,
              height: AppSize.lineHeight_tight,
              tracking: AppSize.tracking_tight,
            ),
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        Semantics(
          liveRegion: isLive,
          child: Text(
            _body(state, l10n),
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              color: colors.textMuted,
              height: AppSize.lineHeight_relaxed,
            ),
          ),
        ),
        _Controls(state: state),
        const SizedBox(height: AppSize.space_16),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBloc>();
    final l10n = context.l10n;
    return switch (state.step) {
      OnboardingStep.welcome || OnboardingStep.ready => const SizedBox.shrink(),
      OnboardingStep.budget => Padding(
        padding: const EdgeInsets.only(top: AppSize.space_12),
        child: Semantics(
          label: l10n.introStackHint,
          child: StarterAmountSlider(
            amountMinor: state.amountMinor,
            onChanged: (amount) => bloc.add(ChangeStarterAmount(amount)),
          ),
        ),
      ),
      OnboardingStep.spend => _Pills(
        children: [
          for (final purchase in PracticePurchase.values)
            OnboardingTogglePill(
              key: ValueKey(purchase),
              label: purchase.label(l10n),
              detail: MoneyFormat.rounded(purchase.priceMinor),
              isOn: state.purchases.contains(purchase),
              icon: CommonCategoryIcon(
                visual: CategorySuggestion.visualFor(
                  category: purchase.category,
                  description: purchase.label(l10n),
                ),
                size: AppSize.width_28,
              ),
              onTap: () => bloc.add(TogglePurchase(purchase)),
            ),
        ],
      ),
      OnboardingStep.split => _Pills(
        children: [
          for (final friend in DinnerFriend.values)
            OnboardingTogglePill(
              key: ValueKey(friend),
              label: friend.label(l10n),
              isOn: state.friends.contains(friend),
              icon: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.card,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.plus,
                  size: AppSize.icon_15,
                  color: context.colors.textMuted,
                ),
              ),
              onTap: () => bloc.add(ToggleDinnerFriend(friend)),
            ),
        ],
      ),
    };
  }
}

class _Pills extends StatelessWidget {
  const _Pills({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSize.space_12),
    child: Wrap(
      spacing: AppSize.space_8,
      runSpacing: AppSize.space_8,
      children: children,
    ),
  );
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.state,
    required this.onSignUp,
    required this.onSignIn,
  });

  final OnboardingState state;
  final VoidCallback onSignUp;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnboardingBloc>();
    final l10n = context.l10n;
    void next() => bloc.add(const ShowNextStep());

    final (String label, VoidCallback? onPressed) = switch (state.step) {
      OnboardingStep.welcome when state.isIntroSeen => (
        l10n.createAccount,
        onSignUp,
      ),
      OnboardingStep.welcome => (l10n.introGetStarted, next),
      OnboardingStep.budget when state.amountMinor <= 0 => (
        l10n.introEnterAmount,
        null,
      ),
      OnboardingStep.budget => (
        l10n.introSetAmount(MoneyFormat.rounded(state.amountMinor)),
        () => bloc.add(const ConfirmStarterAmount()),
      ),
      OnboardingStep.spend ||
      OnboardingStep.split => (l10n.introContinue, next),
      OnboardingStep.ready => (l10n.createAccount, onSignUp),
    };
    final (String, VoidCallback)? secondary = switch (state.step) {
      OnboardingStep.welcome => (l10n.haveAccountLink, onSignIn),
      OnboardingStep.ready => (
        l10n.introChangeAmount,
        () => bloc.add(const ReturnToBudgetStep()),
      ),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonButton(
          label: label,
          height: AppSize.height_52,
          labelFontSize: AppSize.fontSize_14,
          onPressed: onPressed,
        ),
        if (secondary != null) ...[
          const SizedBox(height: AppSize.space_4),
          Center(
            child: AuthTextAction(
              label: secondary.$1,
              color: context.colors.text,
              fontSize: AppSize.fontSize_14,
              onTap: secondary.$2,
            ),
          ),
        ],
      ],
    );
  }
}
