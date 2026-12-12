import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_size.dart';

/// `AnimatedLogo.tsx` states.
enum CommonAnimatedLogoState { idle, loading, success, error }

/// One keyframe of the logo: time 0–1, offset in px and scale.
typedef _Frame = ({double t, double dx, double dy, double scale});

/// The logo with the web's idle float, loading bob, success nod or error
/// shake (`AnimatedLogo.css`, applied to the whole logo).
class CommonAnimatedLogo extends StatefulWidget {
  const CommonAnimatedLogo({
    super.key,
    required this.size,
    this.state = CommonAnimatedLogoState.idle,
    this.semanticLabel,
  });

  final double size;
  final CommonAnimatedLogoState state;
  final String? semanticLabel;

  @override
  State<CommonAnimatedLogo> createState() => _CommonAnimatedLogoState();
}

class _CommonAnimatedLogoState extends State<CommonAnimatedLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  )..repeat();

  static const List<_Frame> _idle = [
    (t: 0, dx: 0, dy: 0, scale: 1),
    (t: 0.5, dx: 0, dy: 0, scale: AppSize.logoIdleScale),
    (t: 1, dx: 0, dy: 0, scale: 1),
  ];
  static const List<_Frame> _loading = [
    (t: 0, dx: 0, dy: AppSize.logoLoadingOffset, scale: 1),
    (t: 0.5, dx: 0, dy: 0, scale: AppSize.logoLoadingScale),
    (t: 1, dx: 0, dy: AppSize.logoLoadingOffset, scale: 1),
  ];

  // `logo-success` pop with the `success-nod` head movement.
  static const List<_Frame> _success = [
    (t: 0, dx: 0, dy: 0, scale: 1),
    (t: 0.2, dx: 0, dy: -2, scale: 1.08),
    (t: 0.35, dx: 0, dy: 1, scale: 1.12),
    (t: 0.42, dx: 0, dy: 5, scale: 1.06),
    (t: 0.65, dx: 0, dy: -2, scale: 0.96),
    (t: 0.8, dx: 0, dy: 3, scale: 0.99),
    (t: 1, dx: 0, dy: 0, scale: 1),
  ];

  // `logo-error` shake with the `failure-slump` drop.
  static const List<_Frame> _error = [
    (t: 0, dx: 0, dy: 0, scale: 1),
    (t: 0.15, dx: -6, dy: 2, scale: 1),
    (t: 0.3, dx: 6, dy: 4, scale: 1),
    (t: 0.45, dx: -5, dy: 7, scale: 1),
    (t: 0.6, dx: 5, dy: 6, scale: 1),
    (t: 0.75, dx: -2, dy: 5, scale: 1),
    (t: 0.82, dx: 0, dy: 4, scale: 1),
    (t: 1, dx: 0, dy: 0, scale: 1),
  ];

  Duration get _duration => switch (widget.state) {
    CommonAnimatedLogoState.idle => AppDurations.logoIdle,
    CommonAnimatedLogoState.loading => AppDurations.logoLoading,
    CommonAnimatedLogoState.success => AppDurations.logoSuccess,
    CommonAnimatedLogoState.error => AppDurations.logoError,
  };

  List<_Frame> get _frames => switch (widget.state) {
    CommonAnimatedLogoState.idle => _idle,
    CommonAnimatedLogoState.loading => _loading,
    CommonAnimatedLogoState.success => _success,
    CommonAnimatedLogoState.error => _error,
  };

  @override
  void didUpdateWidget(CommonAnimatedLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _controller
        ..duration = _duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _Frame _at(double t) {
    final frames = _frames;
    for (var i = 1; i < frames.length; i++) {
      final from = frames[i - 1];
      final to = frames[i];
      if (t <= to.t) {
        final local = Curves.easeInOut.transform(
          (t - from.t) / (to.t - from.t),
        );
        return (
          t: t,
          dx: lerpDouble(from.dx, to.dx, local) ?? 0,
          dy: lerpDouble(from.dy, to.dy, local) ?? 0,
          scale: lerpDouble(from.scale, to.scale, local) ?? 1,
        );
      }
    }
    return frames.last;
  }

  @override
  Widget build(BuildContext context) {
    final logo = CommonAppLogo(
      size: widget.size,
      semanticLabel: widget.semanticLabel,
    );
    return AnimatedBuilder(
      animation: _controller,
      child: logo,
      builder: (context, child) {
        final frame = _at(_controller.value);
        return Transform.translate(
          offset: Offset(frame.dx, frame.dy),
          child: Transform.scale(scale: frame.scale, child: child),
        );
      },
    );
  }
}
