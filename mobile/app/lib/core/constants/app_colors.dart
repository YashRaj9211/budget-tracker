import 'package:material_ui/material_ui.dart';

/// Raw color values from `web/src/index.css` (light `@theme`, dark `.dark`).
///
/// Widgets read the theme-dependent tokens through `context.colors`; only the
/// theme and widgets that need a fixed color (for example text on mint) use
/// these constants directly.
abstract final class AppColors {
  // Surfaces, light theme.
  /// Dim layer behind the bottom bar menu.
  static const Color scrim = Color(0xFF000000);
  static const Color canvasLight = Color(0xFFD6DDD3);
  static const Color surfaceLight = Color(0xFFEEF0EC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color inkLight = Color(0xFF1E1E1E);
  static const Color inkSoftLight = Color(0xFF2A2A2A);
  static const Color fgLight = Color(0xFF1E1E1E);

  // Surfaces, dark theme.
  static const Color canvasDark = Color(0xFF0F120F);
  static const Color surfaceDark = Color(0xFF181C18);
  static const Color cardDark = Color(0xFF212621);
  static const Color inkDark = Color(0xFF0A0C0A);
  static const Color inkSoftDark = Color(0xFF151915);
  static const Color fgDark = Color(0xFFECEFEA);

  // Accents. Mint and lavender stay light in both themes.
  static const Color mint100 = Color(0xFFA8F5A2);
  static const Color mintDeepLight = Color(0xFF2E7D32);
  static const Color mintDeepDark = Color(0xFF6FD875);
  static const Color lavender100 = Color(0xFFAFA0F8);
  static const Color lavenderDeepLight = Color(0xFF5B47D6);
  static const Color lavenderDeepDark = Color(0xFFA596F5);

  // Text.
  static const Color textLight = Color(0xFF1C1C1C);
  static const Color textMutedLight = Color(0xFF6B706A);
  static const Color textDark = Color(0xFFECEFEA);
  static const Color textMutedDark = Color(0xFF9AA096);
  static const Color textOnInk = Color(0xFFFFFFFF);
  static const Color textOnInkMuted = Color(0xFF9A9F98);

  /// Text on mint / lavender fills, in both themes.
  static const Color textOnAccent = Color(0xFF1C1C1C);
  static const Color textOnAccentMuted = Color(0xFF4E544C);

  /// Ink 25% (`border-ink/25`): underline of the intro amount.
  static const Color underlineOnAccent = Color(0x401E1E1E);

  // Clay of the intro characters (`onboarding/blobs.ts`).
  static const Color clayYouLeftFrom = Color(0xFF5C5C5A);
  static const Color clayYouLeftTo = Color(0xFF4A4B47);
  static const Color clayYouRightFrom = Color(0xFF2A2B27);
  static const Color clayYouRightTo = Color(0xFF262823);
  static const Color clayYouLid = Color(0xFF3C3D39);
  static const Color clayYouCrease = Color(0xFF8D8E88);
  static const Color clayMeeraLeftFrom = Color(0xFF6AA56C);
  static const Color clayMeeraLeftTo = Color(0xFF437A46);
  static const Color clayMeeraRightFrom = Color(0xFF42713D);
  static const Color clayMeeraRightTo = Color(0xFF3A6339);
  static const Color clayMeeraLid = Color(0xFF4B8A4E);
  static const Color clayMeeraCrease = Color(0xFF1F4A24);
  static const Color clayKabirLeftFrom = Color(0xFFACA1D2);
  static const Color clayKabirLeftTo = Color(0xFF8F80BD);
  static const Color clayKabirRightFrom = Color(0xFF8373A6);
  static const Color clayKabirRightTo = Color(0xFF6F5F95);
  static const Color clayKabirLid = Color(0xFF9486C4);
  static const Color clayKabirCrease = Color(0xFF4B3F78);
  static const Color clayZoyaLid = Color(0xFFD8CBB3);
  static const Color clayZoyaCrease = Color(0xFFB5A78C);
  static const Color clayHolderLeftFrom = Color(0xFF575855);
  static const Color clayHolderLeftTo = Color(0xFF45463F);
  static const Color clayHolderRightFrom = Color(0xFF282925);
  static const Color clayHolderRightTo = Color(0xFF2D2E2A);
  static const Color clayHolderLid = Color(0xFF3C3D39);
  static const Color clayHolderCrease = Color(0xFF8D8E88);
  static const Color clayMailLeftFrom = Color(0xFF545552);
  static const Color clayMailLeftTo = Color(0xFF40413D);
  static const Color clayMailRightFrom = Color(0xFF282925);
  static const Color clayMailRightTo = Color(0xFF252622);
  static const Color clayMailLid = Color(0xFF3C3D39);
  static const Color clayMailCrease = Color(0xFF8D8E88);
  static const Color pupilShine = Color(0xFF55564F);
  static const Color pupil = Color(0xFF2B2B28);
  static const Color pupilEdge = Color(0xFF1C1C1A);

  // Status.
  static const Color dangerLight = Color(0xFFC62828);
  static const Color dangerSoftLight = Color(0xFFFBE3E3);
  static const Color warningSoftLight = Color(0xFFFFF3C4);
  static const Color dangerDark = Color(0xFFFF6B6B);
  static const Color dangerSoftDark = Color(0xFF3A1E1E);
  static const Color warningSoftDark = Color(0xFF3A3314);

  // Auth header gradients (`pages/Auth.tsx`).
  static const Color mintGradientWelcomeStart = Color(0xFFC4F7BE);
  static const Color mintGradientHeaderStart = Color(0xFFC2F7BC);
  static const Color mintGradientEnd = Color(0xFF8EEB87);

  // Hatch lines (`--hatch`): black 40% on light, white 28% on dark.
  static const Color hatchLight = Color(0x66000000);
  static const Color hatchDark = Color(0x47FFFFFF);

  // Category icon tiles: Tailwind `bg-<tone>-100 text-<tone>-800` pairs
  // used by `web/src/utils/indianCategoryIcons.tsx` (Tailwind palette hex).
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber800 = Color(0xFF92400E);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue800 = Color(0xFF1E40AF);
  static const Color cyan100 = Color(0xFFCFFAFE);
  static const Color cyan800 = Color(0xFF155E75);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald800 = Color(0xFF065F46);
  static const Color fuchsia100 = Color(0xFFFAE8FF);
  static const Color fuchsia800 = Color(0xFF86198F);
  static const Color indigo100 = Color(0xFFE0E7FF);
  static const Color indigo800 = Color(0xFF3730A3);
  static const Color orange100 = Color(0xFFFFEDD5);
  static const Color orange800 = Color(0xFF9A3412);
  static const Color pink100 = Color(0xFFFCE7F3);
  static const Color pink800 = Color(0xFF9D174D);
  static const Color purple100 = Color(0xFFF3E8FF);
  static const Color purple800 = Color(0xFF6B21A8);
  static const Color rose100 = Color(0xFFFFE4E6);
  static const Color rose800 = Color(0xFF9F1239);
  static const Color sky100 = Color(0xFFE0F2FE);
  static const Color sky800 = Color(0xFF075985);
  // Tailwind 200 / 900 swatches of the group colour themes (`AddGroupModal.tsx`).
  static const Color rose200 = Color(0xFFFECDD3);
  static const Color rose900 = Color(0xFF881337);
  static const Color sky200 = Color(0xFFBAE6FD);
  static const Color sky900 = Color(0xFF0C4A6E);
  static const Color amber200 = Color(0xFFFDE68A);
  static const Color amber900 = Color(0xFF78350F);
  static const Color stone100 = Color(0xFFF5F5F4);
  static const Color stone800 = Color(0xFF292524);
  static const Color teal100 = Color(0xFFCCFBF1);
  static const Color teal800 = Color(0xFF115E59);
  static const Color violet100 = Color(0xFFEDE9FE);
  static const Color violet800 = Color(0xFF5B21B6);
  static const Color yellow100 = Color(0xFFFEF9C3);
  static const Color yellow800 = Color(0xFF854D0E);

  // Charts (`web/src/components/charts/palette.ts`).
  static const Color chartSky = Color(0xFF8ECAE6);
  static const Color chartLavender = Color(0xFFB8B5FF);
  static const Color chartBlush = Color(0xFFFFC8DD);
  static const Color chartMint = Color(0xFFB7E4C7);
  static const Color chartButter = Color(0xFFFFE5A5);
  static const Color chartPeach = Color(0xFFFFB4A2);
  static const Color chartTeal = Color(0xFFA8DADC);
  static const Color chartLilac = Color(0xFFCDB4DB);
  static const Color chartLime = Color(0xFFD4E09B);
  static const Color chartHoney = Color(0xFFF6BD60);
  static const Color chartUncategorised = Color(0xFFD6DAE1);
  static const Color chartIncome = Color(0xFF8FD1A8);
  static const Color chartExpense = Color(0xFFF3A6A6);
  static const Color chartSavings = Color(0xFF7C9CD6);
  static const Color chartIdeal = Color(0xFF9AA5B1);
  static const Color chartOver = Color(0xFFF08A8A);

  /// Tailwind greys / emerald / rose used by `ChangeBadge.tsx` and the donut legend.
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color emerald700 = Color(0xFF047857);
  static const Color rose700 = Color(0xFFBE123C);

  /// `--hatch-on-ink`: white 35% lines on ink.
  static const Color hatchOnInk = Color(0x59FFFFFF);

  /// White 10% (`border-white/10`) on ink cards.
  static const Color white10 = Color(0x1AFFFFFF);

  static const Color white100 = Color(0xFFFFFFFF);

  /// Empty line of the member card (`bg-black/[0.07]`).
  static const Color blankLine = Color(0x12000000);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white40 = Color(0x66FFFFFF);
  static const Color transparent = Color(0x00000000);

  /// `shadow-xl shadow-mint-deep/20` on the welcome logo tile.
  static const Color logoShadow = Color(0x332E7D32);

  /// Soft shadow used by `shadow-md` buttons.
  static const Color shadowSoft = Color(0x1A000000);
}
