import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_logo.dart';

/// An onboarding illustration from `assets/images/`. While the file is not
/// in the project yet, the logo stands in at [fallbackSize].
class OnboardingArt extends StatelessWidget {
  const OnboardingArt({
    super.key,
    required this.asset,
    required this.fallbackSize,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  final String asset;
  final double fallbackSize;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: fit,
      alignment: alignment,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) =>
          Center(child: CommonAppLogo(size: fallbackSize)),
    );
  }
}
