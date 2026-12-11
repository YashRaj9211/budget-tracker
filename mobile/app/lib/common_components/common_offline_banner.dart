import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// "Offline · showing saved data", plus how many changes wait to sync.
class CommonOfflineBanner extends StatelessWidget {
  const CommonOfflineBanner({
    super.key,
    required this.isOffline,
    required this.pendingCount,
  });

  final bool isOffline;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    if (!isOffline && pendingCount == 0) {
      return const SizedBox.shrink();
    }
    final colors = context.colors;
    final l10n = context.l10n;
    final text = [
      if (isOffline) l10n.offlineBanner,
      if (pendingCount > 0) l10n.pendingSyncCount(pendingCount),
    ].join(' · ');
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSize.padding_12,
          vertical: AppSize.padding_8,
        ),
        decoration: BoxDecoration(
          color: isOffline ? colors.dangerSoft : colors.surface,
          borderRadius: BorderRadius.circular(AppSize.radius_full),
        ),
        child: Row(
          children: [
            Icon(
              isOffline ? LucideIcons.cloudOff : LucideIcons.refreshCw,
              size: AppSize.icon_14,
              color: isOffline ? colors.danger : colors.textMuted,
            ),
            const SizedBox(width: AppSize.space_8),
            Expanded(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: isOffline ? colors.danger : colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
