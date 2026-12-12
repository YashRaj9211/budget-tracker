import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/onboarding_art.dart';

/// Full screen shown while a sign-in or sign-up request runs: the blob
/// illustration, which blinks once, and a short line of what is happening.
class AuthLoadingView extends StatefulWidget {
  const AuthLoadingView({super.key, required this.title});

  final String title;

  @override
  State<AuthLoadingView> createState() => _AuthLoadingViewState();
}

class _AuthLoadingViewState extends State<AuthLoadingView>
    with SingleTickerProviderStateMixin {
  /// Eyes open, closed for a beat, open again. Runs once, never loops.
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );
  late final Animation<double> _closed = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 1),
  ]).animate(_blink);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(AppDurations.slow, () {
      if (mounted) {
        _blink.forward();
      }
    });
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Semantics(
      liveRegion: true,
      label: widget.title,
      child: ColoredBox(
        color: colors.canvas,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSize.padding_24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: AppSize.height_200,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const OnboardingArt(
                        asset: AppAssets.onboardingLoading,
                        fallbackSize: AppSize.height_96,
                      ),
                      FadeTransition(
                        opacity: _closed,
                        child: const OnboardingArt(
                          asset: AppAssets.onboardingLoadingBlink,
                          fallbackSize: AppSize.height_96,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSize.space_24),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_20,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: AppSize.space_8),
                Text(
                  l10n.authLoadingHint,
                  textAlign: TextAlign.center,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
