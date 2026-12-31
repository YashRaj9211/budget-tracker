import 'package:flutter/foundation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:flutter_app/common_components/common_blob_art.dart';
import 'package:flutter_app/common_components/common_clay_blob.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/dinner_pizza.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/practice_receipt.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/stage_layout.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/starter_amount_field.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/starter_budget_card.dart';

/// The coloured upper half of the intro. The same four blobs stay on it for
/// every step and move from scene to scene.
class OnboardingStage extends StatefulWidget {
  const OnboardingStage({
    super.key,
    required this.state,
    required this.pointer,
    required this.onAmountChanged,
    required this.onFriendTapped,
    required this.onBack,
    required this.onSkip,
  });

  final OnboardingState state;

  /// The finger in global coordinates, or null when the screen is not
  /// touched.
  final ValueListenable<Offset?> pointer;
  final ValueChanged<int> onAmountChanged;
  final ValueChanged<DinnerFriend> onFriendTapped;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  /// The stage colour continues this far under the panel's rounded corners.
  static const double overlap = AppSize.radius_28;
  static const double minHeight = AppSize.height_240;

  @override
  State<OnboardingStage> createState() => _OnboardingStageState();
}

class _OnboardingStageState extends State<OnboardingStage> {
  bool _isDragging = false;

  /// Sideways offsets that make the coin stack look hand-made.
  static const List<double> _coinJitter = [
    0, -5, 4, -2, 6, -4, 2, 5, -3, 3, -5, 1, //
  ];
  static const double _jitterBase = 150;

  static Color _background(OnboardingStep step) => switch (step) {
    OnboardingStep.welcome || OnboardingStep.ready => AppColors.mint100,
    OnboardingStep.budget => AppColors.lavender100,
    OnboardingStep.spend => AppColors.warningSoftLight,
    OnboardingStep.split => AppColors.canvasLight,
  };

  /// Overshoots a little, like something soft being put down.
  static const Curve _spring = Cubic(0.34, 1.36, 0.64, 1);

  Duration _duration(Duration value) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : value;

  void _pullStack(double localDy, StageLayout layout) {
    final above = layout.height - (layout.topBar + localDy);
    final last = StarterBudget.stopsMinor.length - 1;
    final stop = (layout.stackRatio(above) * last).round();
    widget.onAmountChanged(StarterBudget.stopsMinor[stop]);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return MediaQuery.withClampedTextScaling(
      // The scene is a picture with fixed proportions; the same facts are in
      // the panel below, which follows the text size setting.
      maxScaleFactor: 1,
      child: AnimatedContainer(
        duration: _duration(AppDurations.slow),
        color: _background(state.step),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight - OnboardingStage.overlap;
            final stops = StarterBudget.stopsMinor.length - 1;
            final stop = StarterBudget.nearestStop(state.amountMinor);
            final coins =
                1 + (stop / stops * (StageLayout.maxCoins - 1)).round();
            final layout = StageLayout(
              width: constraints.maxWidth,
              height: height,
              topInset: MediaQuery.paddingOf(context).top,
              step: state.step,
              coins: coins,
              receiptLines: state.purchases.length,
              friends: state.friends,
            );
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                _pizza(layout),
                ..._backBlobs(layout),
                ..._coins(layout, coins),
                if (state.step == OnboardingStep.budget) ...[
                  _blob(layout, BlobArt.you),
                  _stackHandle(layout),
                  _amount(layout),
                ],
                _receipt(layout),
                if (state.step == OnboardingStep.split) ..._tags(layout),
                _card(layout),
                if (state.step != OnboardingStep.welcome)
                  _TopBar(
                    topInset: layout.topInset,
                    step: state.step,
                    onBack: widget.onBack,
                    onSkip: widget.onSkip,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// "You" is drawn above the coins on the budget step, below everything
  /// else on the others.
  List<Widget> _backBlobs(StageLayout layout) => [
    for (final art in const [
      BlobArt.meera,
      BlobArt.kabir,
      BlobArt.zoya,
      BlobArt.you,
    ])
      if (art != BlobArt.you || layout.step != OnboardingStep.budget)
        _blob(layout, art),
  ];

  Widget _blob(StageLayout layout, BlobArt art) {
    final state = widget.state;
    final spot = layout.spot(art);
    final friend = switch (art) {
      BlobArt.you || BlobArt.holder || BlobArt.mail => null,
      BlobArt.meera => DinnerFriend.meera,
      BlobArt.kabir => DinnerFriend.kabir,
      BlobArt.zoya => DinnerFriend.zoya,
    };
    final isTappable = friend != null && layout.step == OnboardingStep.split;
    final choices = state.purchases.length + state.friends.length;
    return AnimatedPositioned(
      // Keyed: "you" moves between layers without losing its place.
      key: ValueKey(art),
      duration: _duration(
        _isDragging ? AppDurations.medium : AppDurations.travel,
      ),
      curve: _isDragging ? Curves.easeOutCubic : _spring,
      left: spot.x - spot.size / 2,
      bottom: spot.y + OnboardingStage.overlap,
      width: spot.size,
      height: StageLayout.tall(art, spot.size),
      child: ExcludeSemantics(
        child: IgnorePointer(
          ignoring: !isTappable,
          child: GestureDetector(
            onTap: friend == null ? null : () => widget.onFriendTapped(friend),
            child: ValueListenableBuilder<Offset?>(
              valueListenable: widget.pointer,
              builder: (context, pointer, _) => CommonClayBlob(
                art: art,
                look: layout.lookAt(art, _onStage(pointer, layout)),
                blinkKey: (state.step, choices),
                hopKey: art == BlobArt.you ? choices : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Global finger position as a stage position, or the scene's own focus.
  Offset _onStage(Offset? pointer, StageLayout layout) {
    final box = context.findRenderObject();
    if (pointer == null || box is! RenderBox || !box.hasSize) {
      return layout.focus;
    }
    final local = box.globalToLocal(pointer);
    return Offset(local.dx, layout.height - local.dy);
  }

  Widget _pizza(StageLayout layout) {
    final isShown = layout.step == OnboardingStep.split;
    final size = layout.pizzaRadius * 2;
    return AnimatedPositioned(
      key: const ValueKey('pizza'),
      duration: _duration(AppDurations.travel),
      curve: isShown ? _spring : Curves.easeInOutCubic,
      left: layout.width / 2 - layout.pizzaRadius,
      bottom: isShown
          ? layout.pizzaY - layout.pizzaRadius + OnboardingStage.overlap
          : layout.height + AppSize.height_80,
      width: size,
      height: size,
      child: DinnerPizza(people: widget.state.people),
    );
  }

  List<Widget> _coins(StageLayout layout, int coins) => [
    for (var i = 0; i < StageLayout.maxCoins; i++)
      AnimatedPositioned(
        key: ValueKey('coin$i'),
        duration: _duration(
          _isDragging ? AppDurations.medium : AppDurations.travel,
        ),
        curve: _isDragging ? Curves.easeOutCubic : _spring,
        left: layout.step == OnboardingStep.budget && i >= coins
            ? layout.width + AppSize.space_24
            : layout.coinX -
                  layout.coinWidth / 2 +
                  _coinJitter[i] * layout.coinWidth / _jitterBase,
        bottom:
            OnboardingStage.overlap +
            (layout.step == OnboardingStep.budget
                ? layout.coinBottom(i)
                : -layout.coinHeight * 3),
        width: layout.coinWidth,
        child: Image.asset(
          AppAssets.onboardingCoin,
          excludeFromSemantics: true,
          gaplessPlayback: true,
        ),
      ),
  ];

  /// Drag the stack up or down to change the amount.
  Widget _stackHandle(StageLayout layout) => Positioned(
    key: const ValueKey('handle'),
    right: 0,
    top: layout.topBar,
    bottom: OnboardingStage.overlap,
    width: layout.coinWidth + AppSize.space_40,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onVerticalDragDown: (details) =>
          _pullStack(details.localPosition.dy, layout),
      onVerticalDragStart: (_) => setState(() => _isDragging = true),
      onVerticalDragUpdate: (details) =>
          _pullStack(details.localPosition.dy, layout),
      onVerticalDragEnd: (_) => setState(() => _isDragging = false),
      onVerticalDragCancel: () => setState(() => _isDragging = false),
    ),
  );

  /// The amount rides up and down next to the blob.
  Widget _amount(StageLayout layout) {
    final room =
        layout.coinX - layout.coinWidth / 2 - AppSize.padding_24 * 1.25;
    final bottom = layout.stackTop - AppSize.space_24;
    return AnimatedPositioned(
      key: const ValueKey('amount'),
      duration: _duration(
        _isDragging ? AppDurations.medium : AppDurations.travel,
      ),
      curve: _isDragging ? Curves.easeOutCubic : _spring,
      left: AppSize.padding_24,
      bottom:
          OnboardingStage.overlap +
          (bottom < AppSize.space_24 ? AppSize.space_24 : bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: room),
        child: FittedBox(
          alignment: Alignment.bottomLeft,
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StarterAmountField(
                amountMinor: widget.state.amountMinor,
                onChanged: widget.onAmountChanged,
              ),
              const SizedBox(height: AppSize.space_8),
              Text(
                context.l10n.introPerDay(
                  MoneyFormat.rounded(widget.state.perDayMinor),
                ),
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_15,
                  color: AppColors.textOnAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receipt(StageLayout layout) {
    final isShown = layout.step == OnboardingStep.spend;
    return AnimatedPositioned(
      key: const ValueKey('receipt'),
      duration: _duration(AppDurations.slow),
      curve: Curves.easeOutCubic,
      left: (layout.width - layout.receiptWidth) / 2,
      width: layout.receiptWidth,
      height: layout.receiptHeight + OnboardingStage.overlap,
      bottom: isShown ? 0 : -layout.receiptHeight - OnboardingStage.overlap,
      child: ExcludeSemantics(
        excluding: !isShown,
        child: PracticeReceipt(
          leftTodayMinor: widget.state.leftTodayMinor,
          purchases: widget.state.purchases,
          lineHeight: layout.receiptLine,
          headHeight: StageLayout.receiptHead,
        ),
      ),
    );
  }

  List<Widget> _tags(StageLayout layout) => [
    for (final art in BlobArt.cast)
      if (layout.isSeated(art))
        Positioned(
          key: ValueKey('tag$art'),
          left: layout.spot(art).x - AppSize.width_40,
          width: AppSize.width_40 * 2,
          bottom: layout.tagBottom + OnboardingStage.overlap,
          child: ExcludeSemantics(
            child: Center(
              child: DecoratedBox(
                decoration: const ShapeDecoration(
                  color: AppColors.inkLight,
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.padding_10,
                    vertical: AppSize.padding_4,
                  ),
                  child: Text(
                    MoneyFormat.rounded(widget.state.shareMinor),
                    maxLines: 1,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_13,
                      color: AppColors.textOnInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
  ];

  Widget _card(StageLayout layout) {
    final isShown = layout.step == OnboardingStep.ready;
    return AnimatedPositioned(
      key: const ValueKey('card'),
      duration: _duration(AppDurations.travel),
      curve: isShown ? _spring : Curves.easeInCubic,
      left: AppSize.padding_24,
      right: AppSize.padding_24,
      height: StageLayout.cardHeight,
      bottom: isShown
          ? StageLayout.cardGap + OnboardingStage.overlap
          : -StageLayout.cardHeight - AppSize.space_24,
      child: ExcludeSemantics(
        excluding: !isShown,
        child: StarterBudgetCard(amountMinor: widget.state.amountMinor),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.topInset,
    required this.step,
    required this.onBack,
    required this.onSkip,
  });

  final double topInset;
  final OnboardingStep step;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_14,
      color: AppColors.textOnAccent,
    );
    return Positioned(
      left: AppSize.space_8,
      right: AppSize.space_8,
      top: topInset,
      height: StageLayout.barHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: l10n.goBack,
              onPressed: onBack,
              constraints: const BoxConstraints.tightFor(
                width: AppSize.height_48,
                height: AppSize.height_48,
              ),
              icon: const Icon(
                LucideIcons.arrowLeft,
                size: AppSize.icon_20,
                color: AppColors.textOnAccent,
              ),
            ),
          ),
          if (step.isNumbered) ...[
            Text(
              l10n.introStepOf(step.index, OnboardingStep.numberedCount),
              style: style,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  minimumSize: const Size.square(AppSize.height_48),
                  foregroundColor: AppColors.textOnAccent,
                ),
                child: Text(l10n.introSkip, style: style),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
