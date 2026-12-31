import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/common_components/common_blob_art.dart';

/// Where one blob stands: the centre from the left, the bottom edge above
/// the panel (negative stands behind it) and the width.
typedef BlobSpot = ({double x, double y, double size});

/// Positions of everything on the intro stage, in pixels measured from the
/// top edge of the panel upwards. Same rules as `stageLayout.ts` on the web.
class StageLayout {
  StageLayout({
    required this.width,
    required this.height,
    required this.topInset,
    required this.step,
    required this.coins,
    required this.receiptLines,
    required this.friends,
  });

  final double width;
  final double height;

  /// Status bar.
  final double topInset;
  final OnboardingStep step;
  final int coins;
  final int receiptLines;
  final List<DinnerFriend> friends;

  static const int maxCoins = 12;
  static const double barHeight = 56;
  static const double coinAspect = 235 / 480;
  static const double receiptHead = 92;
  static const double cardHeight = 160;
  static const double cardGap = 24;
  static const double _shortStage = 340;
  static const double _stackFloor = 12;
  static const double _tagRoom = 40;

  /// Height the scenes stay clear of.
  double get topBar => topInset + barHeight;

  bool get _isShort => height - topInset < _shortStage;

  /// Scenes scale with the smaller side, so short phones keep the whole
  /// scene in view.
  late final double unit = math.min(width, (height - topInset) * 0.92);

  static double tall(BlobArt art, double size) => size * art.aspect;

  // Coins.
  late final double coinWidth = unit * 0.41;
  late final double coinHeight = coinWidth * coinAspect;
  late final double _youOnCoins = unit * 0.36;
  late final double coinX = width - 20 - coinWidth / 2;
  late final double coinStep = math.min(
    coinWidth * 0.125,
    math.max(
      4,
      (height - topBar - tall(BlobArt.you, _youOnCoins) - coinHeight - 4) /
          (maxCoins - 1),
    ),
  );
  late final double stackTop = coinBottom(coins - 1) + coinHeight;

  double coinBottom(int index) => _stackFloor + index * coinStep;

  /// How full the stack is (0–1) when its top is dragged to [above].
  double stackRatio(double above) =>
      ((above - coinHeight) / (coinStep * (maxCoins - 1))).clamp(0, 1);

  // Receipt.
  late final double _youAtReceipt = unit * (_isShort ? 0.38 : 0.48);
  late final double receiptLine = _isShort ? 24 : 30;
  late final double receiptWidth = math.min(width * 0.68, 270);

  /// The paper stops rising before the blob's head reaches the top bar.
  late final double receiptHeight = math.min(
    height - topBar - tall(BlobArt.you, _youAtReceipt) * 0.6,
    receiptHead + receiptLines * receiptLine + (receiptLines > 0 ? 14 : 0),
  );

  // Dinner.
  late final double seat = unit * 0.235;
  late final double _pizzaRoom = height - topBar - seat - _tagRoom;
  late final double pizzaRadius = math.max(
    1,
    math.min(width * 0.33, _pizzaRoom / 2 - 6),
  );
  late final double pizzaY = seat + _tagRoom + _pizzaRoom / 2;
  late final double tagBottom = seat * 0.98 + 6;

  static const double _cardTop = cardGap + cardHeight;

  bool isSeated(BlobArt art) => switch (art) {
    BlobArt.you => true,
    BlobArt.meera => friends.contains(DinnerFriend.meera),
    BlobArt.kabir => friends.contains(DinnerFriend.kabir),
    BlobArt.zoya => friends.contains(DinnerFriend.zoya),
    BlobArt.holder || BlobArt.mail => false,
  };

  BlobSpot _hidden(BlobArt art, double x) {
    final size = unit * 0.3;
    return (x: width * x, y: -tall(art, size) - 30, size: size);
  }

  /// On tall screens the opening group stands a little higher.
  double get _lift =>
      math.min(unit * 0.08, math.max(0, height - topInset - unit * 0.95));

  /// The round one is drawn larger, so his base stays behind the panel.
  double _seatSize(BlobArt art) => art == BlobArt.kabir ? seat * 1.18 : seat;

  BlobSpot spot(BlobArt art) => switch ((step, art)) {
    (OnboardingStep.welcome, BlobArt.you) => (
      x: width * 0.51,
      y: _lift - unit * 0.32,
      size: unit * 0.68,
    ),
    (OnboardingStep.welcome, BlobArt.kabir) => (
      x: width * 0.14,
      y: _lift - unit * 0.16,
      size: unit * 0.64,
    ),
    (OnboardingStep.welcome, BlobArt.meera) => (
      x: width * 0.76,
      y: _lift - unit * 0.1,
      size: unit * 0.5,
    ),
    (OnboardingStep.welcome, BlobArt.zoya) => (
      x: width * 0.95,
      y: _lift - unit * 0.33,
      size: unit * 0.46,
    ),
    (OnboardingStep.budget, BlobArt.you) => (
      x: coinX,
      y: stackTop - coinHeight * 0.52,
      size: _youOnCoins,
    ),
    (OnboardingStep.spend, BlobArt.you) => (
      x: width / 2,
      y: receiptHeight - tall(BlobArt.you, _youAtReceipt) * 0.4,
      size: _youAtReceipt,
    ),
    (OnboardingStep.split, _) => (
      x: width * (0.14 + art.index * 0.24),
      y:
          (isSeated(art) ? seat * 0.98 : seat * 0.42) -
          tall(art, _seatSize(art)),
      size: _seatSize(art),
    ),
    (OnboardingStep.ready, BlobArt.you) => (
      x: width * 0.49,
      y: _cardTop - tall(art, unit * 0.36) * 0.2,
      size: unit * 0.36,
    ),
    (OnboardingStep.ready, BlobArt.meera) => (
      x: width * 0.79,
      y: _cardTop - tall(art, unit * 0.24) * 0.62,
      size: unit * 0.24,
    ),
    (OnboardingStep.ready, BlobArt.kabir) => (
      x: width * 0.2,
      y: _cardTop - tall(art, unit * 0.24) * 0.45,
      size: unit * 0.24,
    ),
    (_, BlobArt.kabir) => _hidden(art, 0.18),
    (_, BlobArt.meera) => _hidden(art, 0.78),
    (_, _) => _hidden(art, 0.9),
  };

  /// Where everybody looks while no finger is on the screen.
  Offset get focus => switch (step) {
    OnboardingStep.welcome => Offset(width * 0.5, -height * 0.4),
    OnboardingStep.budget => Offset(width * 0.2, stackTop + 10),
    OnboardingStep.spend => Offset(width * 0.42, receiptHeight - 80),
    OnboardingStep.split => Offset(width / 2, pizzaY),
    OnboardingStep.ready => Offset(width * 0.4, _cardTop - 90),
  };

  /// Direction from a blob's eyes to [target], eased so near things need
  /// only a small glance.
  Offset lookAt(BlobArt art, Offset target) {
    final spot = this.spot(art);
    final delta = Offset(
      target.dx - spot.x,
      spot.y + tall(art, spot.size) * 0.66 - target.dy,
    );
    final distance = delta.distance;
    return distance == 0
        ? Offset.zero
        : delta / distance * math.min(1, distance / 90);
  }
}
