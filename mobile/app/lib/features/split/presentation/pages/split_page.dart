import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_error_view.dart';
import 'package:flutter_app/common_components/common_offline_banner.dart';
import 'package:flutter_app/common_components/common_skeleton.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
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
import 'package:flutter_app/features/split/presentation/pages/split_form_sheet.dart';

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
      listenWhen: (previous, current) =>
          previous.failure != current.failure && current.failure != null,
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
              Text(
                l10n.splitTitle,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_20,
                  fontWeight: FontWeight.w500,
                  color: context.colors.text,
                ),
              ),
              const _Banner(),
              const SizedBox(height: AppSize.space_12),
              const _Tiles(),
              const SizedBox(height: AppSize.space_12),
              const _Actions(),
              const SizedBox(height: AppSize.space_16),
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

class _Tiles extends StatelessWidget {
  const _Tiles();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overview = context.select((SplitBloc bloc) => bloc.state.overview);
    final tiles = [
      (l10n.youLent, overview?.lentMinor ?? 0, CommonCardVariant.mint),
      (l10n.youOwe, overview?.oweMinor ?? 0, CommonCardVariant.white),
      (l10n.netTotal, overview?.netMinor ?? 0, CommonCardVariant.ink),
    ];
    return Row(
      children: [
        for (final (index, (label, amount, variant)) in tiles.indexed) ...[
          if (index > 0) const SizedBox(width: AppSize.space_8),
          Expanded(
            child: CommonCard(
              variant: variant,
              isNested: true,
              child: _Tile(
                label: label,
                amount: amount,
                isOnInk: variant == CommonCardVariant.ink,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.amount,
    required this.isOnInk,
  });

  final String label;
  final int amount;
  final bool isOnInk;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isOnInk ? colors.textOnInk : colors.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            color: isOnInk ? colors.textOnInkMuted : colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSize.space_4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            MoneyFormat.rounded(amount),
            maxLines: 1,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_18,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: CommonButton(
            label: l10n.addGroup,
            leadingIcon: LucideIcons.plus,
            variant: CommonButtonVariant.surface,
            isUppercase: false,
            height: AppSize.height_44,
            onPressed: () => CreateGroupSheet.show(context),
          ),
        ),
        const SizedBox(width: AppSize.space_8),
        Expanded(
          child: CommonButton(
            label: l10n.addSplit,
            leadingIcon: LucideIcons.plus,
            isUppercase: false,
            height: AppSize.height_44,
            onPressed: () => SplitFormSheet.show(context),
          ),
        ),
      ],
    );
  }
}

class _Groups extends StatelessWidget {
  const _Groups();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SplitBloc, SplitState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.overview?.groups != current.overview?.groups,
      builder: (context, state) {
        switch (state.status) {
          case SplitStatus.initial || SplitStatus.loading:
            return const Column(
              children: [
                CommonSkeleton(
                  height: AppSize.height_96,
                  radius: AppSize.radius_28,
                ),
                SizedBox(height: AppSize.space_8),
                CommonSkeleton(
                  height: AppSize.height_96,
                  radius: AppSize.radius_28,
                ),
              ],
            );
          case SplitStatus.failure:
            return CommonErrorView(
              title: l10n.couldNotLoadSplit,
              message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
              onRetry: () => context.read<SplitBloc>().add(RefreshSplit()),
            );
          case SplitStatus.empty:
            return _EmptyGroups(onCreate: () => CreateGroupSheet.show(context));
          case SplitStatus.loaded:
            final groups = state.overview?.groups ?? const <GroupSummary>[];
            return Column(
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
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_24),
      ),
      child: Column(
        children: [
          Icon(
            LucideIcons.users,
            size: AppSize.icon_32,
            color: colors.textMuted,
          ),
          const SizedBox(height: AppSize.space_8),
          Text(
            l10n.noGroupsYet,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          CommonButton(
            label: l10n.createFirstGroup,
            isUppercase: false,
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.summary});

  final GroupSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final group = summary.group;
    final balance = summary.myBalanceMinor;
    final (text, color) = balance > 0
        ? (l10n.groupOwedToYou(MoneyFormat.amount(balance)), colors.mintDeep)
        : balance < 0
        ? (l10n.groupYouOwe(MoneyFormat.amount(-balance)), colors.danger)
        : (l10n.groupSettledUp, colors.textMuted);
    return CommonCard(
      onTap: () => context.pushNamed(
        AppRouter.groupDetailName,
        pathParameters: {AppRouter.idParam: group.id},
      ),
      child: Row(
        children: [
          Container(
            width: AppSize.width_40,
            height: AppSize.height_40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.lavender,
              shape: BoxShape.circle,
            ),
            child: Text(
              group.name.isEmpty
                  ? '?'
                  : group.name.substring(0, 1).toUpperCase(),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_16,
                fontWeight: FontWeight.w500,
                color: colors.ink,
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
                    fontSize: AppSize.fontSize_15,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
                Text(
                  summary.memberNames,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.textMuted,
                  ),
                ),
                Text(
                  l10n.groupTotalSpent(
                    MoneyFormat.rounded(summary.totalSpentMinor),
                  ),
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSize.space_8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSize.width_96),
            child: Text(
              text,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
