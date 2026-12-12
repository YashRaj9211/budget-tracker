import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_animated_logo.dart';
import 'package:flutter_app/common_components/common_error_view.dart';
import 'package:flutter_app/common_components/common_offline_banner.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';
import 'package:flutter_app/features/split/domain/entities/split_overview.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_event.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_state.dart';
import 'package:flutter_app/features/split/presentation/pages/create_group_sheet.dart';
import 'package:flutter_app/features/split/presentation/widgets/group_cover.dart';
import 'package:flutter_app/features/split/presentation/widgets/split_summary_header.dart';

/// Split tab: lent / owe tiles and the list of groups.
class SplitPage extends StatefulWidget {
  const SplitPage({super.key});

  @override
  State<SplitPage> createState() => _SplitPageState();
}

class _SplitPageState extends State<SplitPage> {
  @override
  void initState() {
    super.initState();
    context.read<SplitBloc>().add(
      WatchSplit(context.read<AuthBloc>().state.user?.id ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) => const _SplitView();
}

class _SplitView extends StatelessWidget {
  const _SplitView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SplitBloc, SplitState>(
      // Create-group failures are shown by the status sheet.
      listenWhen: (previous, current) =>
          previous.failure != current.failure &&
          current.failure != null &&
          !previous.isCreating,
      listener: (context, state) => CommonSnackbar.show(
        context,
        message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
        isError: true,
      ),
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: context.colors.text,
          onRefresh: () {
            final event = RefreshSplit();
            context.read<SplitBloc>().add(event);
            return event.completer.future;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSize.padding_16,
              AppSize.padding_16,
              AppSize.padding_16,
              AppSize.padding_128,
            ),
            children: [
              const SplitTitleRow(),
              const _Banner(),
              const SizedBox(height: AppSize.space_16),
              const SplitSummaryTiles(),
              const SizedBox(height: AppSize.space_12),
              const _Groups(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataSyncBloc, DataSyncState>(
      buildWhen: (previous, current) =>
          previous.isOffline != current.isOffline ||
          previous.pendingCount != current.pendingCount,
      builder: (context, sync) => Padding(
        padding: EdgeInsets.only(
          top: sync.isOffline || sync.pendingCount > 0 ? AppSize.padding_8 : 0,
        ),
        child: CommonOfflineBanner(
          isOffline: sync.isOffline,
          pendingCount: sync.pendingCount,
        ),
      ),
    );
  }
}

class _Groups extends StatelessWidget {
  const _Groups();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return BlocBuilder<SplitBloc, SplitState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.overview?.groups != current.overview?.groups,
      builder: (context, state) {
        final Widget body;
        switch (state.status) {
          case SplitStatus.initial || SplitStatus.loading:
            body = Container(
              padding: const EdgeInsets.all(AppSize.padding_32),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSize.radius_24),
              ),
              child: Column(
                children: [
                  CommonAnimatedLogo(
                    size: AppSize.height_56,
                    state: CommonAnimatedLogoState.loading,
                    semanticLabel: l10n.loadingGroups,
                  ),
                  const SizedBox(height: AppSize.space_8),
                  Text(
                    l10n.loadingGroups,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_13,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            );
          case SplitStatus.failure:
            body = CommonErrorView(
              title: l10n.couldNotLoadSplit,
              message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
              onRetry: () => context.read<SplitBloc>().add(RefreshSplit()),
            );
          case SplitStatus.empty:
            body = _EmptyGroups(onCreate: () => CreateGroupSheet.show(context));
          case SplitStatus.loaded:
            final groups = state.overview?.groups ?? const <GroupSummary>[];
            body = Column(
              children: [
                for (final summary in groups)
                  Padding(
                    key: ValueKey(summary.group.id),
                    padding: const EdgeInsets.only(bottom: AppSize.padding_12),
                    child: _GroupCard(summary: summary),
                  ),
              ],
            );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: AppSize.padding_4,
                bottom: AppSize.padding_12,
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.users,
                    size: AppSize.icon_16,
                    color: colors.textMuted,
                  ),
                  const SizedBox(width: AppSize.space_6),
                  Text(
                    l10n.yourGroups,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_15,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),
            body,
          ],
        );
      },
    );
  }
}

class _EmptyGroups extends StatelessWidget {
  const _EmptyGroups({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSize.padding_16),
        child: Column(
          children: [
            const SizedBox(
              height: AppSize.height_160,
              child: CommonIllustration(
                asset: AppAssets.emptyGroups,
                fallbackSize: AppSize.height_56,
              ),
            ),
            const SizedBox(height: AppSize.space_12),
            Text(
              l10n.noGroupsYet,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_15,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_8),
            Text(
              l10n.noGroupsBody,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSize.space_16),
            CommonButton(
              label: l10n.createFirstGroup,
              leadingIcon: LucideIcons.plus,
              isUppercase: false,
              onPressed: onCreate,
            ),
          ],
        ),
      ),
    );
  }
}

/// `GroupCard.tsx`: name and members on top, total spent and my balance
/// under a divider.
class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.summary});

  final GroupSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final group = summary.group;
    final balance = summary.myBalanceMinor;
    return CommonCard(
      onTap: () => context.pushNamed(
        AppRouter.groupDetailName,
        pathParameters: {AppRouter.idParam: group.id},
      ),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GroupCover(name: group.name, height: AppSize.height_112),
          Padding(
            padding: const EdgeInsets.all(AppSize.padding_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: AppSize.width_44,
                      height: AppSize.height_44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        group.name.isEmpty
                            ? '?'
                            : group.name.substring(0, 1).toUpperCase(),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_16,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSize.space_12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFontStyles.appFont(
                              fontSize: AppSize.fontSize_16,
                              fontWeight: FontWeight.w500,
                              color: colors.text,
                            ),
                          ),
                          const SizedBox(height: AppSize.space_4),
                          Row(
                            children: [
                              Icon(
                                LucideIcons.users,
                                size: AppSize.icon_14,
                                color: colors.textMuted,
                              ),
                              const SizedBox(width: AppSize.space_8),
                              Expanded(
                                child: Text(
                                  summary.memberNames,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFontStyles.appFont(
                                    fontSize: AppSize.fontSize_12,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: AppSize.icon_20,
                      color: colors.textMuted,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSize.padding_12,
                  ),
                  child: Divider(
                    height: AppSize.height_1,
                    thickness: AppSize.border_1,
                    color: colors.surface,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.totalSpentLabel,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_11,
                            color: colors.textMuted,
                          ),
                        ),
                        Text(
                          MoneyFormat.rounded(summary.totalSpentMinor),
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_16,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ).copyWith(fontFeatures: _tabular),
                        ),
                      ],
                    ),
                    // Muted text for settled, a signed figure otherwise: only the
                    // sign carries color, no pills or arrows.
                    if (balance == 0)
                      Text(
                        l10n.groupSettledUp,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          color: colors.textMuted,
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            balance > 0
                                ? l10n.owedToYouLabel
                                : l10n.youOweLabel,
                            style: AppFontStyles.appFont(
                              fontSize: AppSize.fontSize_11,
                              color: colors.textMuted,
                            ),
                          ),
                          Text(
                            '${balance > 0 ? '+' : '-'}${MoneyFormat.rounded(balance.abs())}',
                            style: AppFontStyles.appFont(
                              fontSize: AppSize.fontSize_16,
                              fontWeight: FontWeight.w500,
                              color: balance > 0
                                  ? colors.mintDeep
                                  : colors.danger,
                            ).copyWith(fontFeatures: _tabular),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];
