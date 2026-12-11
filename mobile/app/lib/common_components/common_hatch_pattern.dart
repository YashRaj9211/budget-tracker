import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// The web's `.hatched` texture: thin diagonal lines (135°) every 5 px.
class CommonHatchPattern extends StatelessWidget {
  const CommonHatchPattern({
    super.key,
    this.opacity = AppSize.opacity_10,
    this.color,
  });

  final double opacity;

  /// Line color; the theme's `--hatch` when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          painter: _HatchPainter(color: color ?? context.colors.hatch),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = AppSize.hatchStroke;
    // Lines at 135° are x + y = c; step c along the diagonal so the
    // perpendicular gap between lines is [AppSize.hatchSpacing].
    const step = AppSize.hatchSpacing * math.sqrt2;
    for (var c = 0.0; c <= size.width + size.height; c += step) {
      canvas.drawLine(
        Offset(c, 0),
        Offset(c - size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HatchPainter oldDelegate) => oldDelegate.color != color;
}
