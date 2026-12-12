import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `BottomSheet.tsx`: card sheet with a handle, a title row with a close
/// button, scrolling content and an optional fixed footer.
abstract final class CommonBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: AppColors.transparent,
    barrierColor: context.colors.ink.withValues(alpha: AppSize.opacity_40),
    builder: builder,
  );
}

class CommonSheetLayout extends StatelessWidget {
  const CommonSheetLayout({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.onClose,
    this.titleIcon,
    this.titleIconColor,
  });

  final String title;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onClose;

  /// Icon before the title (20 px, muted unless [titleIconColor] is set).
  final IconData? titleIcon;
  final Color? titleIconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final divider = BorderSide(color: colors.surface);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSize.radius_32),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: AppSize.padding_12,
                bottom: AppSize.padding_4,
              ),
              child: Container(
                width: AppSize.width_40,
                height: AppSize.height_4,
                decoration: BoxDecoration(
                  color: colors.fg.withValues(alpha: AppSize.opacity_15),
                  borderRadius: BorderRadius.circular(AppSize.radius_full),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_16,
              ),
              decoration: BoxDecoration(border: Border(bottom: divider)),
              child: Row(
                children: [
                  if (titleIcon case final icon?) ...[
                    Icon(
                      icon,
                      size: AppSize.icon_20,
                      color: titleIconColor ?? colors.textMuted,
                    ),
                    const SizedBox(width: AppSize.space_8),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_17,
                        fontWeight: FontWeight.w500,
                        color: colors.text,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: context.l10n.close,
                    excludeSemantics: true,
                    child: SizedBox.square(
                      dimension: AppSize.height_48,
                      child: Center(
                        child: Material(
                          color: colors.surface,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap:
                                onClose ??
                                () => Navigator.of(context).maybePop(),
                            child: SizedBox.square(
                              dimension: AppSize.height_32,
                              child: Icon(
                                LucideIcons.x,
                                size: AppSize.icon_16,
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSize.padding_16),
                child: child,
              ),
            ),
            if (footer case final footerWidget?)
              Container(
                decoration: BoxDecoration(border: Border(top: divider)),
                padding: const EdgeInsets.fromLTRB(
                  AppSize.padding_16,
                  AppSize.padding_12,
                  AppSize.padding_16,
                  AppSize.padding_16,
                ),
                child: SafeArea(top: false, child: footerWidget),
              ),
          ],
        ),
      ),
    );
  }
}
