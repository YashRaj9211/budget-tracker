import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_icon_button.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/date_format.dart';

/// `MonthNavigator.tsx`: ‹ December 2026 ›.
class CommonMonthSwitcher extends StatelessWidget {
  const CommonMonthSwitcher({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final YearMonth month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        CommonIconButton(
          icon: LucideIcons.chevronLeft,
          semanticLabel: context.l10n.previousMonth,
          onTap: onPrevious,
        ),
        Expanded(
          child: Text(
            AppDateFormat.month(month),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_16,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
        ),
        CommonIconButton(
          icon: LucideIcons.chevronRight,
          semanticLabel: context.l10n.nextMonth,
          onTap: onNext,
        ),
      ],
    );
  }
}
