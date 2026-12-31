// Names follow the project convention `<kind>_<value>` (CLAUDE.md), for example
// `AppSize.padding_16`.
// ignore_for_file: constant_identifier_names

/// Every dimension used by the UI. Values come from the web app's Tailwind
/// classes (1 unit = 4 px) and `docs/reference/06-design-system.md`.
abstract final class AppSize {
  // Spacing between widgets.
  static const double space_2 = 2;
  static const double space_4 = 4;
  static const double space_6 = 6;
  static const double space_8 = 8;
  static const double space_10 = 10;
  static const double space_12 = 12;
  static const double space_14 = 14;
  static const double space_16 = 16;
  static const double space_20 = 20;
  static const double space_24 = 24;
  static const double space_32 = 32;
  static const double space_40 = 40;

  // Padding.
  static const double padding_2 = 2;
  static const double padding_4 = 4;
  static const double padding_6 = 6;
  static const double padding_8 = 8;
  static const double padding_12 = 12;
  static const double padding_14 = 14;
  static const double padding_16 = 16;
  static const double padding_20 = 20;
  static const double padding_24 = 24;
  static const double padding_32 = 32;

  /// Bottom padding of scrollable tab screens, so content clears the floating
  /// bottom bar (`pb-28`).
  static const double padding_112 = 112;
  static const double padding_10 = 10;
  static const double padding_128 = 128;

  // Radii.
  static const double radius_12 = 12;
  static const double radius_14 = 14;
  static const double radius_16 = 16;
  static const double radius_18 = 18;
  static const double radius_20 = 20;
  static const double radius_22 = 22;
  static const double radius_28 = 28;
  static const double radius_30 = 30;
  static const double radius_32 = 32;
  static const double radius_full = 999;
  static const double radius_8 = 8;
  static const double radius_24 = 24;

  // Font sizes.
  static const double fontSize_10 = 10;
  static const double fontSize_11 = 11;
  static const double fontSize_12 = 12;
  static const double fontSize_13 = 13;
  static const double fontSize_14 = 14;
  static const double fontSize_15 = 15;
  static const double fontSize_16 = 16;
  static const double fontSize_20 = 20;
  static const double fontSize_24 = 24;
  static const double fontSize_10_5 = 10.5;
  static const double fontSize_17 = 17;
  static const double fontSize_18 = 18;
  static const double fontSize_22 = 22;
  static const double fontSize_26 = 26;
  static const double fontSize_28 = 28;
  static const double fontSize_32 = 32;
  static const double fontSize_36 = 36;
  static const double fontSize_40 = 40;
  static const double radius_6 = 6;
  static const double letterSpacing_1 = 1;
  static const double blur_12 = 12;
  static const double width_32 = 32;
  static const double width_36 = 36;
  static const double padding_52 = 52;
  static const double width_24 = 24;
  static const double width_20 = 20;
  static const double fontSize_30 = 30;

  // Icon sizes.
  static const double icon_10 = 10;
  static const double icon_12 = 12;
  static const double icon_14 = 14;
  static const double icon_16 = 16;
  static const double icon_18 = 18;
  static const double icon_20 = 20;
  static const double icon_24 = 24;
  static const double icon_28 = 28;
  static const double icon_32 = 32;

  // Heights.
  static const double height_1 = 1;
  static const double height_20 = 20;
  static const double height_24 = 24;
  static const double height_32 = 32;
  static const double height_36 = 36;
  static const double height_40 = 40;
  static const double height_44 = 44;

  /// Minimum touch target (48 × 48 dp). Also the input and button height:
  /// the web uses 44 px, raised to 48 for touch.
  static const double height_48 = 48;

  /// Welcome "Create Account" button (`h-[50px]`).
  static const double height_50 = 50;
  static const double height_52 = 52;
  static const double height_72 = 72;
  static const double height_56 = 56;
  static const double height_60 = 60;
  static const double height_64 = 64;
  static const double height_80 = 80;
  static const double height_96 = 96;
  static const double height_112 = 112;
  static const double height_320 = 320;
  static const double height_2 = 2;
  static const double height_4 = 4;
  static const double height_8 = 8;
  static const double height_12 = 12;
  static const double height_16 = 16;
  static const double height_28 = 28;
  static const double height_120 = 120;
  static const double height_140 = 140;
  static const double height_160 = 160;
  static const double height_180 = 180;
  static const double height_200 = 200;
  static const double height_220 = 220;
  static const double height_240 = 240;

  // Widths.
  static const double width_44 = 44;
  static const double width_280 = 280;
  static const double width_420 = 420;
  static const double width_4 = 4;
  static const double width_10 = 10;
  static const double width_40 = 40;
  static const double width_64 = 64;
  static const double width_70 = 70;
  static const double width_96 = 96;
  static const double width_128 = 128;

  // Borders.
  static const double border_1 = 1;
  static const double border_2 = 2;

  // Line heights (multipliers of the font size, Tailwind defaults).
  static const double lineHeight_none = 1;
  static const double lineHeight_tight = 1.25;
  static const double lineHeight_xs = 1.333;
  static const double lineHeight_sm = 1.4286;
  static const double lineHeight_xl = 1.4;
  static const double lineHeight_relaxed = 1.625;

  // Letter spacing as a fraction of the font size (Tailwind `tracking-*`).
  static const double tracking_tight = -0.025;
  static const double tracking_wide = 0.025;
  static const double tracking_wider = 0.05;
  static const double tracking_widest = 0.1;

  // Opacity.
  static const double opacity_10 = 0.1;
  static const double opacity_20 = 0.2;
  static const double opacity_50 = 0.5;
  static const double opacity_60 = 0.6;
  static const double opacity_70 = 0.7;
  static const double opacity_80 = 0.8;
  static const double opacity_3 = 0.03;
  static const double opacity_15 = 0.15;
  static const double opacity_30 = 0.3;
  static const double opacity_40 = 0.4;
  static const double opacity_85 = 0.85;

  // Shadows.
  static const double blur_6 = 6;
  static const double blur_24 = 24;
  static const double shadowOffset_4 = 4;
  static const double shadowOffset_12 = 12;

  /// Hatch pattern: one line every 5 px, 1 px wide, at 135°.
  static const double hatchSpacing = 5;
  static const double hatchStroke = 1;

  /// Scale applied to buttons while pressed (`active:scale-[0.98]`).
  static const double pressedScale = 0.98;

  /// Below this width the bottom bar hides the active tab's label.
  static const double bottomNavLabelMinWidth = 340;

  /// `AnimatedLogo.css` peak scales and the loading face offset.
  static const double logoIdleScale = 1.008;
  static const double logoLoadingScale = 1.025;
  static const double logoLoadingOffset = 2;

  /// `bg-lavender/35` on group avatars.
  static const double opacity_35 = 0.35;

  /// Selected colour swatch grows to 105 % (`scale-105`).
  static const double selectedSwatchScale = 1.05;

  // Charts (`StatsCharts.tsx`, `HubCharts.tsx`, `ChartCard.tsx`).
  static const double height_150 = 150;
  static const double height_190 = 190;
  static const double height_230 = 230;
  static const double width_8 = 8;
  static const double width_12 = 12;
  static const double width_14 = 14;
  static const double width_22 = 22;
  static const double width_28 = 28;
  static const double width_30 = 30;
  static const double width_92 = 92;
  static const double padding_40 = 40;
  static const double chartDonutHole = 58;
  static const double chartDonutRing = 28;
  static const double chartAxisWidth = 44;
  static const double chartBarRadius = 4;
  static const double chartDayBarRadius = 3;
  static const double chartLineThick = 2.5;
  static const double chartDotRadius = 3;
  static const double chartBarGap = 2;
  static const double chartAxisTicks = 4;
  static const double opacity_6 = 0.06;
  static const double opacity_22 = 0.22;
  static const List<int> chartDash = [5, 4];
  static const List<int> chartReferenceDash = [4, 4];

  // Intro (`onboarding.css`).
  static const double height_300 = 300;
  static const double sliderTrack = 14;
  static const double sliderThumb = 19;
  static const double sliderThumbBorder = 6;

  // Status sheet (`StatusActionSheet.tsx`).
  static const double width_88 = 88;
  static const double width_200 = 200;
  static const double width_220 = 220;
  static const double width_320 = 320;
  static const double blur_4 = 4;
  static const double statusGlowSuccessScale = 1.25;

  // Budget settings (`Budget.tsx`, `BudgetForm.tsx`, `BudgetListItem.tsx`).
  static const double icon_11 = 11;
  static const double icon_13 = 13;
  static const double icon_15 = 15;
  static const double icon_22 = 22;
  static const double width_48 = 48;
}
