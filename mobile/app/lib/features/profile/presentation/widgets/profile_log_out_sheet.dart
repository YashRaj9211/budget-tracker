import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';

/// Asks before logging out. Logging out also deletes queued writes, so
/// changes that have not synced yet are called out with their count.
class ProfileLogOutSheet extends StatelessWidget {
  const ProfileLogOutSheet._();

  /// True when the user confirmed.
  static Future<bool> show(BuildContext context) async =>
      await CommonBottomSheet.show<bool>(
        context,
        builder: (_) => const ProfileLogOutSheet._(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final pending = context.select(
      (DataSyncBloc bloc) => bloc.state.pendingCount,
    );
    return CommonSheetLayout(
      title: l10n.logOutQuestion,
      footer: Row(
        children: [
          Expanded(
            child: CommonButton(
              label: l10n.cancel,
              variant: CommonButtonVariant.outline,
              labelFontSize: AppSize.fontSize_14,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
          const SizedBox(width: AppSize.space_8),
          Expanded(
            child: CommonButton(
              label: l10n.logOut,
              variant: CommonButtonVariant.danger,
              labelFontSize: AppSize.fontSize_14,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(
            height: AppSize.height_140,
            child: CommonIllustration(
              asset: AppAssets.profileLogOut,
              fallbackSize: AppSize.height_64,
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          Text(
            l10n.logOutBody,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              color: colors.textMuted,
              height: AppSize.lineHeight_relaxed,
            ),
          ),
          if (pending > 0) ...[
            const SizedBox(height: AppSize.space_12),
            Text(
              l10n.logOutUnsynced(pending),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                fontWeight: FontWeight.w500,
                color: colors.danger,
                height: AppSize.lineHeight_relaxed,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
