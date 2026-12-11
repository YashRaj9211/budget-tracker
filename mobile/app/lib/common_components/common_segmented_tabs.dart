import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `SegmentedTabs.tsx`: a surface pill with the active tab in ink.
class CommonSegmentedTabs<T> extends StatelessWidget {
  const CommonSegmentedTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  final List<(T, String)> tabs;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppSize.radius_full);
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_4),
      decoration: BoxDecoration(color: colors.surface, borderRadius: radius),
      child: Row(
        children: [
          for (final (value, label) in tabs)
            Expanded(
              child: Semantics(
                selected: value == selected,
                button: true,
                child: Material(
                  color: value == selected ? colors.ink : AppColors.transparent,
                  borderRadius: radius,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: () => onChanged(value),
                    child: AnimatedContainer(
                      duration: AppDurations.fast,
                      constraints: const BoxConstraints(
                        minHeight: AppSize.height_40,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSize.padding_4,
                      ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_14,
                          fontWeight: FontWeight.w500,
                          color: value == selected
                              ? colors.textOnInk
                              : colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
