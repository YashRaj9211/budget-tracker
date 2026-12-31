import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/common_components/common_blob_art.dart';

/// `peek` shuts one eye only.
enum BlobEyes { open, closed, peek }

/// A clay character whose eyes follow [look] and blink once whenever
/// [blinkKey] changes. A new [hopKey] makes it hop.
class CommonClayBlob extends StatefulWidget {
  const CommonClayBlob({
    super.key,
    required this.art,
    required this.look,
    required this.blinkKey,
    this.hopKey,
    this.eyes = BlobEyes.open,
  });

  final BlobArt art;

  /// Where the pupils point: -1 to 1 on both axes.
  final Offset look;
  final Object blinkKey;
  final Object? hopKey;
  final BlobEyes eyes;

  @override
  State<CommonClayBlob> createState() => _CommonClayBlobState();
}

class _CommonClayBlobState extends State<CommonClayBlob>
    with TickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: AppDurations.blink,
  );
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  static final Animatable<double> _lid = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 40),
    TweenSequenceItem(tween: ConstantTween(1), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 40),
  ]);
  static final Animatable<double> _rise = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -0.09), weight: 30),
    TweenSequenceItem(tween: Tween(begin: -0.09, end: 0), weight: 35),
    TweenSequenceItem(tween: ConstantTween(0), weight: 35),
  ]);
  static final Animatable<double> _squash = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.04), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.04, end: 0.96), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 0.96, end: 1), weight: 35),
  ]);

  @override
  void didUpdateWidget(CommonClayBlob oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    if (oldWidget.blinkKey != widget.blinkKey) {
      _blink.forward(from: 0);
    }
    if (oldWidget.hopKey != widget.hopKey) {
      _hop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      widget.art.asset,
      fit: BoxFit.fill,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    return AnimatedBuilder(
      animation: _hop,
      builder: (context, child) => FractionalTranslation(
        translation: Offset(0, _rise.evaluate(_hop)),
        child: Transform.scale(
          alignment: Alignment.bottomCenter,
          scaleX: 2 - _squash.evaluate(_hop),
          scaleY: _squash.evaluate(_hop),
          child: child,
        ),
      ),
      child: AspectRatio(
        aspectRatio: 1 / widget.art.aspect,
        child: TweenAnimationBuilder<Offset>(
          tween: Tween(end: widget.look),
          duration: AppDurations.fast,
          curve: Curves.easeOut,
          builder: (context, look, child) => TweenAnimationBuilder<Offset>(
            // How far each eye is shut: the first (dx) and the second (dy).
            tween: Tween(
              end: switch (widget.eyes) {
                BlobEyes.open => Offset.zero,
                BlobEyes.closed => const Offset(1, 1),
                BlobEyes.peek => const Offset(1, 0),
              },
            ),
            duration: AppDurations.fast,
            builder: (context, shut, child) => AnimatedBuilder(
              animation: _blink,
              builder: (context, child) => CustomPaint(
                foregroundPainter: _EyesPainter(
                  art: widget.art,
                  look: look,
                  lid: _lid.evaluate(_blink),
                  shut: shut,
                ),
                child: child,
              ),
              child: child,
            ),
            child: child,
          ),
          child: image,
        ),
      ),
    );
  }
}

class _EyesPainter extends CustomPainter {
  const _EyesPainter({
    required this.art,
    required this.look,
    required this.lid,
    required this.shut,
  });

  final BlobArt art;
  final Offset look;

  /// 0 open, 1 closed.
  final double lid;

  /// How far each eye is shut for longer, 0 to 1.
  final Offset shut;

  static const double _pupilShare = 0.5;
  static const double _reach = 0.17;
  static const double _creaseHalf = 0.36;
  static const RadialGradient _pupil = RadialGradient(
    center: Alignment(-0.24, -0.4),
    colors: [AppColors.pupilShine, AppColors.pupil, AppColors.pupilEdge],
    stops: [0, 0.45, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    for (final (index, eye) in art.eyes.indexed) {
      final white = Rect.fromLTWH(
        eye.white.left * size.width,
        eye.white.top * size.height,
        eye.white.width * size.width,
        eye.white.height * size.height,
      );
      canvas
        ..save()
        ..clipPath(Path()..addOval(white));
      final pupil = Rect.fromCenter(
        center:
            white.center +
            Offset(look.dx * white.width, look.dy * white.height) * _reach,
        width: white.width * _pupilShare,
        height: white.height * _pupilShare,
      );
      canvas.drawOval(pupil, Paint()..shader = _pupil.createShader(pupil));
      if (lid > 0) {
        canvas.drawRect(
          Rect.fromLTWH(white.left, white.top, white.width, white.height * lid),
          Paint()..color = art.lidColor,
        );
      }
      canvas.restore();
      final amount = index == 0 ? shut.dx : shut.dy;
      if (amount > 0) {
        _paintShut(canvas, white, eye, amount);
      }
    }
  }

  /// Smooth clay over the eye with a crease, like a sleeping blob.
  void _paintShut(Canvas canvas, Rect white, BlobEye eye, double amount) {
    final patch = Rect.fromCenter(
      center: white.center,
      width: white.width * 1.18,
      height: white.height * 1.12,
    );
    final crease = Path()
      ..moveTo(white.center.dx - white.width * _creaseHalf, white.center.dy)
      ..quadraticBezierTo(
        white.center.dx,
        white.center.dy + white.height * _creaseHalf,
        white.center.dx + white.width * _creaseHalf,
        white.center.dy,
      );
    canvas
      ..drawOval(
        patch,
        Paint()
          ..shader = LinearGradient(
            colors: [
              eye.left.withValues(alpha: amount),
              eye.right.withValues(alpha: amount),
            ],
          ).createShader(patch)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, white.width * 0.04),
      )
      ..drawPath(
        crease,
        Paint()
          ..color = art.creaseColor.withValues(alpha: amount)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = white.width * 0.09,
      );
  }

  @override
  bool shouldRepaint(_EyesPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.lid != lid ||
      oldDelegate.shut != shut ||
      oldDelegate.art != art;
}
