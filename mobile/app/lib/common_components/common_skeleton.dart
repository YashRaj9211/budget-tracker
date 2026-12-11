import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `animate-pulse` placeholder block shown while data first loads.
class CommonSkeleton extends StatefulWidget {
  const CommonSkeleton({
    super.key,
    this.width,
    required this.height,
    this.radius = AppSize.radius_8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<CommonSkeleton> createState() => _CommonSkeletonState();
}

class _CommonSkeletonState extends State<CommonSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.pulse,
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: AppSize.opacity_50,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacity,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: context.colors.textMuted.withValues(
              alpha: AppSize.opacity_20,
            ),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}
