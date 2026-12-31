import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';

/// What the new member's card shows so far. Empty lines are still to come.
final class MemberCardData extends Equatable {
  const MemberCardData({
    required this.name,
    required this.username,
    required this.email,
    this.budgetMinor,
  });

  final String name;
  final String username;
  final String email;

  /// The budget from the intro.
  final int? budgetMinor;

  @override
  List<Object?> get props => [name, username, email, budgetMinor];
}

/// The card on the sign-up stage. It fills in while the user types.
class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.data});

  final MemberCardData data;

  static double heightFor(MemberCardData data) =>
      data.budgetMinor == null ? 118 : 148;

  @override
  Widget build(BuildContext context) {
    final budgetMinor = data.budgetMinor;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white100,
        borderRadius: BorderRadius.circular(AppSize.radius_22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSize.padding_20),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxHeight: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Line(
                  text: data.name,
                  height: AppSize.height_32,
                  blankWidth: AppSize.width_128,
                  blankHeight: AppSize.height_20,
                  fontSize: AppSize.fontSize_22,
                  isStrong: true,
                ),
                _Line(
                  text: data.username.isEmpty ? '' : '@${data.username}',
                  blankWidth: AppSize.height_80,
                ),
                _Line(text: data.email, blankWidth: AppSize.height_160),
                if (budgetMinor != null) ...[
                  const SizedBox(height: AppSize.space_6),
                  Text(
                    context.l10n.memberCardBudget(
                      MoneyFormat.rounded(budgetMinor),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      color: AppColors.textOnAccent,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.text,
    required this.blankWidth,
    this.height = AppSize.height_24,
    this.blankHeight = AppSize.height_12,
    this.fontSize = AppSize.fontSize_14,
    this.isStrong = false,
  });

  final String text;
  final double height;
  final double blankWidth;
  final double blankHeight;
  final double fontSize;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Align(
        alignment: Alignment.centerLeft,
        child: text.isEmpty
            ? SizedBox(
                width: blankWidth,
                height: blankHeight,
                child: const DecoratedBox(
                  decoration: ShapeDecoration(
                    color: AppColors.blankLine,
                    shape: StadiumBorder(),
                  ),
                ),
              )
            : Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: fontSize,
                  fontWeight: isStrong ? FontWeight.w500 : FontWeight.w400,
                  color: isStrong
                      ? AppColors.textOnAccent
                      : AppColors.textOnAccentMuted,
                  tracking: isStrong ? AppSize.tracking_tight : 0,
                ),
              ),
      ),
    );
  }
}
