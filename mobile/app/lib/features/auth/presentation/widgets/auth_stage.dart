import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_blob_art.dart';
import 'package:flutter_app/common_components/common_clay_blob.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/features/auth/presentation/widgets/member_card.dart';

/// What stands on the stage: the member card being filled in, the group, or
/// the envelope.
enum AuthSceneKind { card, group, mail }

/// The coloured upper part of the sign-up and sign-in pages, in the style of
/// the intro. The blobs watch the field and shut their eyes at a password.
class AuthStage extends StatelessWidget {
  const AuthStage({
    super.key,
    required this.kind,
    required this.color,
    required this.typedLength,
    required this.eyes,
    required this.stepKey,
    this.card,
  });

  final AuthSceneKind kind;
  final Color color;

  /// Characters in the current field: the eyes run along with the cursor.
  final int typedLength;
  final BlobEyes eyes;

  /// A new value makes the blobs blink once.
  final Object stepKey;
  final MemberCardData? card;

  /// The stage colour continues this far under the panel's rounded corners.
  static const double overlap = AppSize.radius_28;

  static const Curve _spring = Cubic(0.34, 1.36, 0.64, 1);
  static const double _topBar = 52;
  static const double _maxCardWidth = 300;
  static const double _maxMailHeight = 310;

  /// Share of the holder's height below the card's top edge.
  static const double _hold = 0.363;
  static const int _fullLine = 22;

  @override
  Widget build(BuildContext context) {
    final isStill = MediaQuery.disableAnimationsOf(context);
    final duration = isStill ? Duration.zero : AppDurations.travel;
    final card = this.card;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: AnimatedContainer(
          duration: isStill ? Duration.zero : AppDurations.slow,
          color: color,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final inset = MediaQuery.paddingOf(context).top + _topBar;
              final height = constraints.maxHeight - overlap;
              final unit = math.min(width, (height - inset + _topBar) * 0.95);
              final cardHeight = card == null
                  ? 0.0
                  : MemberCard.heightFor(card);
              final cardWidth = math.min(width * 0.76, _maxCardWidth);
              final youOnCard = math.min(unit * 0.5, 205.0);
              // On a short stage the card slides behind the panel, so the
              // blob stays in view.
              final cardTop = math.min(
                cardHeight + AppSize.space_24,
                height - inset - youOnCard * BlobArt.holder.aspect * 0.64,
              );
              // The fingertips reach over the card's top edge.
              final holderY =
                  cardTop - youOnCard * BlobArt.holder.aspect * _hold;
              final mailSize =
                  (height - inset).clamp(AppSize.height_80, _maxMailHeight) /
                  BlobArt.mail.aspect;
              final look = Offset(
                -0.8 + 1.6 * math.min(typedLength / _fullLine, 1),
                0.95,
              );
              final isCard = kind == AuthSceneKind.card;
              final spots = <BlobArt, ({double x, double y, double size})>{
                if (kind == AuthSceneKind.group) ...{
                  BlobArt.meera: (
                    x: width * 0.8,
                    y: -unit * 0.22,
                    size: unit * 0.4,
                  ),
                  BlobArt.kabir: (
                    x: width * 0.17,
                    y: -unit * 0.12,
                    size: unit * 0.52,
                  ),
                  BlobArt.you: (
                    x: width * 0.48,
                    y: -unit * 0.2,
                    size: unit * 0.58,
                  ),
                },
                if (isCard)
                  BlobArt.holder: (x: width / 2, y: holderY, size: youOnCard),
                if (kind == AuthSceneKind.mail)
                  BlobArt.mail: (
                    x: width / 2,
                    y: -mailSize * 0.05,
                    size: mailSize,
                  ),
              };
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final MapEntry(key: art, value: spot) in spots.entries)
                    AnimatedPositioned(
                      key: ValueKey(art),
                      duration: duration,
                      curve: _spring,
                      left: spot.x - spot.size / 2,
                      bottom: spot.y + overlap,
                      width: spot.size,
                      height: spot.size * art.aspect,
                      child: CommonClayBlob(
                        art: art,
                        look: look,
                        blinkKey: stepKey,
                        // Only "you" peeks at a shown password.
                        eyes:
                            (art != BlobArt.meera && art != BlobArt.kabir) ||
                                eyes == BlobEyes.open
                            ? eyes
                            : BlobEyes.closed,
                      ),
                    ),
                  if (card != null)
                    AnimatedPositioned(
                      key: const ValueKey('card'),
                      duration: duration,
                      curve: _spring,
                      left: (width - cardWidth) / 2,
                      width: cardWidth,
                      height: cardHeight,
                      bottom: isCard
                          ? cardTop - cardHeight + overlap
                          : -cardHeight - overlap,
                      child: MemberCard(data: card),
                    ),
                  if (isCard)
                    AnimatedPositioned(
                      key: const ValueKey('hands'),
                      duration: duration,
                      curve: _spring,
                      left: (width - youOnCard) / 2,
                      bottom: holderY + overlap,
                      width: youOnCard,
                      height: youOnCard * BlobArt.holder.aspect,
                      child: Image.asset(
                        AppAssets.onboardingHands,
                        fit: BoxFit.fill,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
