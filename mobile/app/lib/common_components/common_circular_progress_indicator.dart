import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

class CommonCircularProgressIndicator extends StatelessWidget {
  const CommonCircularProgressIndicator({
    super.key,
    this.size = AppSize.icon_24,
    this.color,
  });

  final double size;

  /// Defaults to the theme's text color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: AppSize.border_2,
        color: color ?? context.colors.text,
      ),
    );
  }
}
