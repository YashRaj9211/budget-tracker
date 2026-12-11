import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_error_view.dart';
import 'package:flutter_app/common_components/common_month_switcher.dart';
import 'package:flutter_app/common_components/common_offline_banner.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_event.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_state.dart';
import 'package:flutter_app/features/home/presentation/widgets/home_budget_card.dart';
import 'package:flutter_app/features/home/presentation/widgets/home_skeleton.dart';
import 'package:flutter_app/features/home/presentation/widgets/home_snapshot_card.dart';
import 'package:flutter_app/features/home/presentation/widgets/transaction_day_group.dart';
import 'package:flutter_app/features/transactions/presentation/pages/transaction_form_sheet.dart';

/// Home tab. Starts watching the signed-in user's data and keeps "today"
/// current across midnight and app resumes.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthBloc>().state.user?.id ?? '';
    context.read<HomeBloc>().add(
      WatchHome(userId: userId, today: CalendarDate.today()),
    );
    _lifecycle = AppLifecycleListener(onResume: _updateToday);
    _scheduleMidnight();
  }

  void _updateToday() {
    context.read<HomeBloc>().add(UpdateToday(CalendarDate.today()));
  }

  void _scheduleMidnight() {
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(nextMidnight.difference(now), () {
      _updateToday();
      _scheduleMidnight();
    });
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.user?.id != current.user?.id && current.user != null,
      listener: (context, auth) => context.read<HomeBloc>().add(
        WatchHome(userId: auth.user?.id ?? '', today: CalendarDate.today()),
      ),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _refresh(BuildContext context) {
    final event = RefreshHome();
    context.read<HomeBloc>().add(event);
    return event.completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: context.colors.text,
            onRefresh: () => _refresh(context),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.padding_16,
                    AppSize.padding_8,
                    AppSize.padding_16,
                    AppSize.padding_16,
                  ),
                  sliver: SliverList.list(
                    children: const [
                      _MonthHeader(),
                      _OfflineBanner(),
                      SizedBox(height: AppSize.space_16),
                      _BudgetSection(),
                      _SnapshotSection(),
                      SizedBox(height: AppSize.space_24),
                      _ListHeader(),
                      SizedBox(height: AppSize.space_12),
                    ],
                  ),
                ),
                const _TransactionsSliver(),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSize.padding_128),
                ),
              ],
            ),
          ),
        ),
        const Positioned(
          right: AppSize.padding_16,
          bottom: AppSize.padding_112,
          child: _AddButton(),
        ),
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader();

  @override
  Widget build(BuildContext context) {
    final month = context.select((HomeBloc bloc) => bloc.state.month);
    final bloc = context.read<HomeBloc>();
    return CommonMonthSwitcher(
      month: month,
      onPrevious: () => bloc.add(const ChangeMonth(-1)),
      onNext: () => bloc.add(const ChangeMonth(1)),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataSyncBloc, DataSyncState>(
      buildWhen: (previous, current) =>
          previous.isOffline != current.isOffline ||
          previous.pendingCount != current.pendingCount,
      builder: (context, sync) {
        if (!sync.isOffline && sync.pendingCount == 0) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: AppSize.padding_8),
          child: CommonOfflineBanner(
            isOffline: sync.isOffline,
            pendingCount: sync.pendingCount,
          ),
        );
      },
    );
  }
}

class _BudgetSection extends StatelessWidget {
  const _BudgetSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.overview?.budgetCard != current.overview?.budgetCard ||
          previous.showBudgetOnly != current.showBudgetOnly ||
          previous.status != current.status,
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) {
          return const HomeBudgetSkeleton();
        }
        final summary = overview.budgetCard;
        return HomeBudgetCard(
          summary: summary,
          isFiltering: state.showBudgetOnly,
          onToggleFilter: summary == null
              ? null
              : () => context.read<HomeBloc>().add(const ToggleBudgetFilter()),
        );
      },
    );
  }
}

class _SnapshotSection extends StatelessWidget {
  const _SnapshotSection();

  @override
  Widget build(BuildContext context) {
    final snapshot = context.select(
      (HomeBloc bloc) => bloc.state.overview?.snapshot,
    );
    if (snapshot == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSize.padding_16),
      child: HomeSnapshotCard(snapshot: snapshot),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.showBudgetOnly != current.showBudgetOnly ||
          previous.overview?.budgetSpentMinor !=
              current.overview?.budgetSpentMinor ||
          previous.overview?.activeBudget != current.overview?.activeBudget,
      builder: (context, state) {
        final titleStyle = AppFontStyles.appFont(
          fontSize: AppSize.fontSize_15,
          fontWeight: FontWeight.w500,
          color: colors.text,
        );
        final budget = state.overview?.activeBudget;
        if (!state.showBudgetOnly || budget == null) {
          return Text(l10n.transactionsTitle, style: titleStyle);
        }
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.budgetExpensesTitle, style: titleStyle),
                  Text(
                    l10n.budgetExpensesSummary(
                      AppDateFormat.display(budget.startDate),
                      AppDateFormat.display(budget.endDate),
                      MoneyFormat.amount(state.overview?.budgetSpentMinor ?? 0),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSize.space_12),
            Material(
              color: colors.surface,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () =>
                    context.read<HomeBloc>().add(const ShowAllTransactions()),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSize.height_40,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSize.padding_12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.x,
                          size: AppSize.icon_14,
                          color: colors.text,
                        ),
                        const SizedBox(width: AppSize.space_4),
                        Text(
                          l10n.showAll,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_12,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TransactionsSliver extends StatelessWidget {
  const _TransactionsSliver();

  void _open(BuildContext context, FeedItem item) {
    final expense = item.expense;
    context.pushNamed(
      expense.isSplit
          ? AppRouter.splitExpenseDetailName
          : AppRouter.transactionDetailsName,
      pathParameters: {AppRouter.idParam: expense.id},
    );
  }

  void _edit(BuildContext context, FeedItem item) {
    TransactionFormSheet.show(context, editing: item.expense);
  }

  Future<void> _delete(BuildContext context, FeedItem item) async {
    final l10n = context.l10n;
    final bloc = context.read<HomeBloc>();
    final confirmed = await CommonConfirmationDialog.show(
      context,
      title: l10n.deleteTransactionTitle,
      message: l10n.deleteTransactionBody,
      confirmLabel: l10n.delete,
    );
    if (confirmed == true) {
      bloc.add(DeleteHomeExpense(item.expense.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.overview?.days != current.overview?.days ||
          previous.failure != current.failure ||
          previous.showBudgetOnly != current.showBudgetOnly,
      builder: (context, state) {
        const padding = EdgeInsets.symmetric(horizontal: AppSize.padding_16);
        final overview = state.overview;
        switch (state.status) {
          case HomeStatus.initial || HomeStatus.loading when overview == null:
            return const SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(child: HomeTransactionsSkeleton()),
            );
          case HomeStatus.failure:
            return SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(
                child: CommonErrorView(
                  title: l10n.couldNotLoadTransactions,
                  message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
                  onRetry: () => context.read<HomeBloc>().add(RefreshHome()),
                ),
              ),
            );
          case _ when overview == null || overview.days.isEmpty:
            return SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(
                child: _EmptyTransactions(isBudgetOnly: state.showBudgetOnly),
              ),
            );
          case _:
            final days = overview.days;
            return SliverPadding(
              padding: padding,
              sliver: SliverList.separated(
                itemCount: days.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSize.space_20),
                itemBuilder: (context, index) {
                  final day = days[index];
                  return TransactionDayGroup(
                    key: ValueKey(day.date),
                    day: day,
                    categoryNames: overview.categoryNames,
                    onOpen: (item) => _open(context, item),
                    onEdit: (item) => _edit(context, item),
                    onDelete: (item) => _delete(context, item),
                  );
                },
              ),
            );
        }
      },
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions({required this.isBudgetOnly});

  final bool isBudgetOnly;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_24),
      ),
      child: Column(
        children: [
          Icon(
            LucideIcons.receiptText,
            size: AppSize.icon_32,
            color: colors.textMuted,
          ),
          const SizedBox(height: AppSize.space_8),
          Text(
            isBudgetOnly ? l10n.noBudgetExpenses : l10n.noTransactionsThisMonth,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(height: AppSize.space_2),
          Text(
            l10n.addFirstExpenseHint,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// `AddTransactionForm.tsx` FAB: a 56 px ink circle above the bottom bar.
class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: context.l10n.addTransaction,
      excludeSemantics: true,
      child: Material(
        color: colors.ink,
        shape: const CircleBorder(),
        elevation: AppSize.space_8,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => TransactionFormSheet.show(context),
          child: SizedBox.square(
            dimension: AppSize.height_56,
            child: Icon(
              LucideIcons.receiptText,
              size: AppSize.icon_24,
              color: colors.textOnInk,
            ),
          ),
        ),
      ),
    );
  }
}
