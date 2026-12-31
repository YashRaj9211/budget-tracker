import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_size.dart';

/// A pizza cut into one slice per person. Slices grow out of each other when
/// [people] changes.
class DinnerPizza extends StatelessWidget {
  const DinnerPizza({super.key, required this.people});

  final int people;

  static const int _maxPeople = 4;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < _maxPeople; i++)
          _Slice(
            key: ValueKey(i),
            // In turns, clockwise from the top.
            from: math.min(i / people, 1),
            to: math.min((i + 1) / people, 1),
            gap: people > 1 ? AppSize.space_8 : 0,
          ),
      ],
    );
  }
}

class _Slice extends StatelessWidget {
  const _Slice({
    super.key,
    required this.from,
    required this.to,
    required this.gap,
  });

  final double from;
  final double to;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDurations.slow;
    final image = Image.asset(
      AppAssets.onboardingPizza,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    // The offset holds the slice's start (dx) and end (dy).
    return TweenAnimationBuilder<Offset>(
      tween: Tween(end: Offset(from, to)),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, slice, child) => TweenAnimationBuilder<double>(
        tween: Tween(end: gap),
        duration: duration,
        curve: Curves.easeOutBack,
        builder: (context, distance, child) => Transform.translate(
          offset: Offset.fromDirection(
            _angle((slice.dx + slice.dy) / 2),
            distance,
          ),
          child: ClipPath(
            clipper: _SliceClipper(from: slice.dx, to: slice.dy),
            child: child,
          ),
        ),
        child: child,
      ),
      child: image,
    );
  }

  static double _angle(double turns) => turns * 2 * math.pi - math.pi / 2;
}

class _SliceClipper extends CustomClipper<Path> {
  const _SliceClipper({required this.from, required this.to});

  final double from;
  final double to;

  /// Close enough to a full turn that an arc would collapse to nothing.
  static const double _whole = 0.999;

  @override
  Path getClip(Size size) {
    final bounds = Offset.zero & size;
    if (to - from >= _whole) {
      return Path()..addRect(bounds);
    }
    if (to <= from) {
      return Path();
    }
    return Path()
      ..moveTo(bounds.center.dx, bounds.center.dy)
      ..arcTo(
        Rect.fromCircle(center: bounds.center, radius: size.longestSide),
        _Slice._angle(from),
        (to - from) * 2 * math.pi,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(_SliceClipper oldClipper) =>
      oldClipper.from != from || oldClipper.to != to;
}
