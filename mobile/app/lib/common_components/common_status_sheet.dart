import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_animated_logo.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `StatusActionSheet.tsx` + `statusSheet.execute`: a sheet that shows the
/// processing logo while [result] runs (at least 900 ms), then success or
/// the error message with a single dark button.
abstract final class CommonStatusSheet {
  /// [result] completes with null on success or a message on failure.
  static Future<void> show(
    BuildContext context, {
    required Future<String?> result,
    required String processingMessage,
    required String successMessage,
    String? processingTitle,
    String? successTitle,
    String? buttonText,
    VoidCallback? onSuccess,
    ValueChanged<String>? onError,
  }) => _open(
    context,
    _StatusSheet(
      result: result,
      processingTitle: processingTitle,
      processingMessage: processingMessage,
      successTitle: successTitle,
      successMessage: successMessage,
      buttonText: buttonText,
      onSuccess: onSuccess,
      onError: onError,
    ),
  );

  /// `statusSheet.showError`: opens straight on the error state.
  static Future<void> showError(
    BuildContext context, {
    required String title,
    required String message,
  }) => _open(
    context,
    _StatusSheet(
      result: Future<String?>.value(message),
      processingMessage: message,
      successMessage: message,
      errorTitle: title,
      startsWithError: true,
    ),
  );

  static Future<void> _open(BuildContext context, _StatusSheet sheet) =>
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: AppColors.transparent,
        barrierColor: context.colors.ink.withValues(alpha: AppSize.opacity_40),
        builder: (_) => sheet,
      );

  /// Waits for the first state of [stream] that is a success or carries an
  /// error message (for BLoC-driven actions).
  static Future<String?> outcomeOf<S>(
    Stream<S> stream, {
    required bool Function(S state) isSuccess,
    required String? Function(S state) errorOf,
  }) async {
    await for (final state in stream) {
      final error = errorOf(state);
      if (error != null) {
        return error;
      }
      if (isSuccess(state)) {
        return null;
      }
    }
    return null;
  }
}

enum _Phase { processing, success, error }

class _StatusSheet extends StatefulWidget {
  const _StatusSheet({
    required this.result,
    required this.processingMessage,
    required this.successMessage,
    this.processingTitle,
    this.successTitle,
    this.buttonText,
    this.onSuccess,
    this.onError,
    this.errorTitle,
    this.startsWithError = false,
  });

  final Future<String?> result;
  final String? processingTitle;
  final String processingMessage;
  final String? successTitle;
  final String successMessage;
  final String? buttonText;
  final VoidCallback? onSuccess;
  final ValueChanged<String>? onError;
  final String? errorTitle;
  final bool startsWithError;

  @override
  State<_StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<_StatusSheet> {
  late _Phase _phase;
  String _error = '';

  @override
  void initState() {
    super.initState();
    if (widget.startsWithError) {
      _phase = _Phase.error;
      _error = widget.processingMessage;
    } else {
      _phase = _Phase.processing;
      unawaited(_run());
    }
  }

  Future<void> _run() async {
    final outcome = await Future.wait<String?>([
      widget.result,
      Future<String?>.delayed(AppDurations.statusMinProcessing),
    ]);
    if (!mounted) {
      return;
    }
    final error = outcome.first;
    setState(() {
      _phase = error == null ? _Phase.success : _Phase.error;
      _error = error ?? '';
    });
  }

  void _confirm() {
    Navigator.of(context).pop();
    if (_phase == _Phase.success) {
      widget.onSuccess?.call();
    } else {
      widget.onError?.call(_error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final (
      logoState,
      glow,
      title,
      message,
      button,
      buttonWidth,
    ) = switch (_phase) {
      _Phase.processing => (
        CommonAnimatedLogoState.loading,
        colors.mint.withValues(alpha: AppSize.opacity_30),
        widget.processingTitle ?? l10n.statusProcessing,
        widget.processingMessage,
        null,
        0.0,
      ),
      _Phase.success => (
        CommonAnimatedLogoState.success,
        colors.mint.withValues(alpha: AppSize.opacity_40),
        widget.successTitle ?? l10n.statusSuccess,
        widget.successMessage,
        widget.buttonText ?? l10n.statusNiceOne,
        AppSize.width_220,
      ),
      _Phase.error => (
        CommonAnimatedLogoState.error,
        colors.danger.withValues(alpha: AppSize.opacity_20),
        widget.errorTitle ?? l10n.statusFailed,
        _error,
        l10n.statusGotIt,
        AppSize.width_200,
      ),
    };
    return PopScope(
      // Like the web, the sheet cannot be dismissed while processing.
      canPop: _phase != _Phase.processing,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppSize.blur_4,
          sigmaY: AppSize.blur_4,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(
            AppSize.padding_16,
            AppSize.padding_12,
            AppSize.padding_16,
            AppSize.padding_32,
          ),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSize.radius_32),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSize.width_40,
                height: AppSize.height_4,
                decoration: BoxDecoration(
                  color: colors.fg.withValues(alpha: AppSize.opacity_15),
                  borderRadius: BorderRadius.circular(AppSize.radius_full),
                ),
              ),
              const SizedBox(height: AppSize.space_24),
              AnimatedSwitcher(
                duration: AppDurations.medium,
                child: Column(
                  key: ValueKey(_phase),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: AppSize.space_16),
                    SizedBox.square(
                      dimension: AppSize.width_128,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _Glow(
                            color: glow,
                            isPulsing: _phase == _Phase.processing,
                            scale: _phase == _Phase.success
                                ? AppSize.statusGlowSuccessScale
                                : 1,
                          ),
                          CommonAnimatedLogo(
                            size: AppSize.width_88,
                            state: logoState,
                            semanticLabel: title,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSize.space_16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_20,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                        tracking: AppSize.tracking_tight,
                      ),
                    ),
                    const SizedBox(height: AppSize.space_4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSize.width_320,
                      ),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          color: colors.textMuted,
                          height: AppSize.lineHeight_relaxed,
                        ),
                      ),
                    ),
                    if (button != null) ...[
                      const SizedBox(height: AppSize.space_24),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: buttonWidth),
                        child: SizedBox(
                          width: double.infinity,
                          child: Material(
                            color: colors.ink,
                            shape: const StadiumBorder(),
                            child: InkWell(
                              customBorder: const StadiumBorder(),
                              onTap: _confirm,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSize.padding_14,
                                  horizontal: AppSize.padding_24,
                                ),
                                child: Text(
                                  button,
                                  textAlign: TextAlign.center,
                                  style: AppFontStyles.appFont(
                                    fontSize: AppSize.fontSize_14,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textOnInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else
                      const SizedBox(height: AppSize.space_16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Blurred circle behind the logo; it pulses while processing.
class _Glow extends StatefulWidget {
  const _Glow({
    required this.color,
    required this.isPulsing,
    required this.scale,
  });

  final Color color;
  final bool isPulsing;
  final double scale;

  @override
  State<_Glow> createState() => _GlowState();
}

class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppDurations.pulse,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Glow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.isPulsing) {
      if (!_pulse.isAnimating) {
        unawaited(_pulse.repeat());
      }
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) {
      // animate-pulse: opacity 1 → 0.5 → 1.
      final t = Curves.easeInOut.transform(1 - (2 * _pulse.value - 1).abs());
      return Opacity(
        opacity: 1 - AppSize.opacity_50 * t,
        child: Transform.scale(scale: widget.scale, child: child),
      );
    },
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: AppSize.blur_12,
        sigmaY: AppSize.blur_12,
      ),
      child: Container(
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    ),
  );
}
