import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:flutter_app/common_components/common_blob_art.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/onboarding_panel.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/onboarding_stage.dart';

/// First screen for signed-out users (`/auth` on the web): a welcome, three
/// hands-on steps and the budget they made.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) => const _OnboardingView();
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  /// The finger, for the blobs' eyes.
  final ValueNotifier<Offset?> _pointer = ValueNotifier(null);
  final ScrollController _scrollController = ScrollController();
  Timer? _restTimer;
  bool _isPrecached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isPrecached) {
      return;
    }
    _isPrecached = true;
    // Later scenes slide in at once, so their art is decoded up front.
    for (final asset in [
      for (final art in BlobArt.values) art.asset,
      AppAssets.onboardingHands,
      AppAssets.onboardingCoin,
      AppAssets.onboardingPizza,
    ]) {
      unawaited(precacheImage(AssetImage(asset), context));
    }
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _pointer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _follow(PointerEvent event) {
    _restTimer?.cancel();
    _pointer.value = event.position;
  }

  void _rest(PointerEvent event) {
    _restTimer?.cancel();
    _restTimer = Timer(AppDurations.gazeRest, () => _pointer.value = null);
  }

  void _leaveTo(String routeName) {
    FocusScope.of(context).unfocus();
    context.read<OnboardingBloc>().add(const LeaveOnboarding());
    context.pushNamed(routeName);
  }

  void _add(OnboardingEvent event) {
    FocusScope.of(context).unfocus();
    context.read<OnboardingBloc>().add(event);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listenWhen: (previous, current) => previous.step != current.step,
      listener: (context, state) {
        FocusScope.of(context).unfocus();
        // Large text can make a step scroll; the next one starts at its top.
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      },
      builder: (context, state) => PopScope(
        canPop: state.step == OnboardingStep.welcome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _add(const ShowPreviousStep());
          }
        },
        // The stage is light in both themes, so the status bar stays dark.
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: context.colors.card,
            // The amount sits above the keyboard on every phone; resizing
            // would squash the scene.
            resizeToAvoidBottomInset: false,
            body: Listener(
              onPointerDown: _follow,
              onPointerMove: _follow,
              onPointerUp: _rest,
              onPointerCancel: _rest,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Gives the stage its smallest height when a
                              // large text size makes the page scroll.
                              const SizedBox(
                                width: double.infinity,
                                height: OnboardingStage.minHeight,
                              ),
                              Positioned.fill(
                                bottom: -OnboardingStage.overlap,
                                child: OnboardingStage(
                                  state: state,
                                  pointer: _pointer,
                                  onAmountChanged: (amount) => context
                                      .read<OnboardingBloc>()
                                      .add(ChangeStarterAmount(amount)),
                                  onFriendTapped: (friend) =>
                                      _add(ToggleDinnerFriend(friend)),
                                  onBack: () => _add(const ShowPreviousStep()),
                                  onSkip: () => _leaveTo(AppRouter.signupName),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OnboardingPanel(
                          state: state,
                          onSignUp: () => _leaveTo(AppRouter.signupName),
                          onSignIn: () => _leaveTo(AppRouter.loginName),
                        ),
                      ],
                    ),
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
