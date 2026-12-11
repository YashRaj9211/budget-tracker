import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/extensions/context_extensions.dart';

/// The two organic wave edges of `Auth.tsx`, drawn in the card color so the
/// mint header flows into the page body.
enum AuthWaveShape { hero, header }

class AuthWave extends StatelessWidget {
  const AuthWave({super.key, required this.shape});

  final AuthWaveShape shape;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WavePainter(shape: shape, color: context.colors.card),
      size: Size.infinite,
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.shape, required this.color});

  final AuthWaveShape shape;
  final Color color;

  // SVG path data from `Auth.tsx`, in its viewBox units, stretched to the
  // painted size like `preserveAspectRatio="none"`.
  //   hero:   viewBox 400×120, M0,0 C80,60 160,110 240,65
  //           C310,25 365,60 400,90 L400,120 L0,120 Z
  //   header: viewBox 400×80, M0,0 C120,45 230,10 400,50 L400,80 L0,80 Z
  static const double _viewWidth = 400;
  static const double _heroViewHeight = 120;
  static const double _headerViewHeight = 80;

  @override
  void paint(Canvas canvas, Size size) {
    final isHero = shape == AuthWaveShape.hero;
    final sx = size.width / _viewWidth;
    final sy = size.height / (isHero ? _heroViewHeight : _headerViewHeight);
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    final path = Path()..moveTo(0, 0);
    if (isHero) {
      _cubic(path, p(80, 60), p(160, 110), p(240, 65));
      _cubic(path, p(310, 25), p(365, 60), p(400, 90));
      _line(path, p(400, 120));
      _line(path, p(0, 120));
    } else {
      _cubic(path, p(120, 45), p(230, 10), p(400, 50));
      _line(path, p(400, 80));
      _line(path, p(0, 80));
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _cubic(Path path, Offset c1, Offset c2, Offset end) =>
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

  void _line(Path path, Offset to) => path.lineTo(to.dx, to.dy);

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.color != color;
}
