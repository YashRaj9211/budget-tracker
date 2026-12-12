import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_icon_button.dart';
import 'package:flutter_app/common_components/common_status_sheet.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_bloc.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_event.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_state.dart';
import 'package:flutter_app/features/split/presentation/widgets/pill_select.dart';

/// `/budget` (`Budget.tsx`): create budgets, manage saved ones, and the
/// category and payment-method lists.
class BudgetSettingsPage extends StatefulWidget {
  const BudgetSettingsPage({super.key});

  @override
  State<BudgetSettingsPage> createState() => _BudgetSettingsPageState();
}

class _BudgetSettingsPageState extends State<BudgetSettingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<BudgetSettingsBloc>().add(
      WatchBudgetSettings(
        userId: context.read<AuthBloc>().state.user?.id ?? '',
        today: CalendarDate.today(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const _BudgetSettingsView();
}

class _BudgetSettingsView extends StatelessWidget {
  const _BudgetSettingsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSize.padding_12,
            AppSize.padding_12,
            AppSize.padding_12,
            AppSize.padding_32,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            const _Header(),
            const SizedBox(height: AppSize.space_16),
            const _BudgetForm(),
            const SizedBox(height: AppSize.space_16),
            const _SavedBudgets(),
            const SizedBox(height: AppSize.space_16),
            BlocSelector<
              BudgetSettingsBloc,
              BudgetSettingsState,
              List<CategoryEntity>
            >(
              selector: (state) => state.categories,
              builder: (context, categories) => _NamesCard(
                title: l10n.categoriesTitle,
                hint: l10n.categoriesHint,
                names: [for (final category in categories) category.name],
                onDelete: (index) => context.read<BudgetSettingsBloc>().add(
                  DeleteBudgetCategory(categories[index]),
                ),
              ),
            ),
            const SizedBox(height: AppSize.space_16),
            BlocSelector<BudgetSettingsBloc, BudgetSettingsState, List<String>>(
              selector: (state) => state.methods,
              builder: (context, methods) => _NamesCard(
                title: l10n.paymentMethodsTitle,
                hint: l10n.paymentMethodsHint,
                names: methods,
                onDelete: (index) => context.read<BudgetSettingsBloc>().add(
                  DeleteBudgetMethod(methods[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back button, title and the cycle count.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = context.select(
      (BudgetSettingsBloc bloc) => bloc.state.items.length,
    );
    return Row(
      children: [
        CommonIconButton(
          icon: LucideIcons.arrowLeft,
          semanticLabel: l10n.goBack,
          iconSize: AppSize.icon_18,
          onTap: () => context.pop(),
        ),
        const SizedBox(width: AppSize.space_12),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l10n.budgetSettingsTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_20,
                fontWeight: FontWeight.w500,
                color: context.colors.text,
              ),
            ),
          ),
        ),
        if (count > 0) CommonChip(label: l10n.budgetCycles(count)),
      ],
    );
  }
}

/// `BudgetForm.tsx`.
class _BudgetForm extends StatefulWidget {
  const _BudgetForm();

  @override
  State<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<_BudgetForm> {
  static const List<int> _quickAmounts = [5000, 10000, 20000, 50000];
  static const List<int> _thresholds = [50, 75, 80, 90, 100];
  static const int _percent = 100;

  final _limit = TextEditingController();
  Timer? _savedTimer;
  bool _isSaved = false;

  @override
  void dispose() {
    _savedTimer?.cancel();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _pick(
    CalendarDate initial,
    ValueChanged<CalendarDate> onPicked, {
    CalendarDate? first,
  }) async {
    final firstDate = first ?? CalendarDate(initial.year - 5, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: DateTime(initial.year + 10),
    );
    if (picked != null) {
      onPicked(CalendarDate(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _save() async {
    final bloc = context.read<BudgetSettingsBloc>();
    final state = bloc.state;
    if (state.formReason != null) {
      bloc.add(const RevealBudgetErrors());
      return;
    }
    final l10n = context.l10n;
    final result = CommonStatusSheet.outcomeOf<BudgetSettingsState>(
      bloc.stream,
      isSuccess: (next) => next.status == BudgetSettingsStatus.saved,
      errorOf: (next) => next.status == BudgetSettingsStatus.failure
          ? next.failure?.message(l10n) ?? l10n.errorUnexpected
          : null,
    );
    bloc.add(const SaveBudget());
    await CommonStatusSheet.show(
      context,
      result: result,
      processingTitle: l10n.budgetSavingTitle,
      processingMessage: l10n.budgetSavingMessage(
        MoneyFormat.amount(state.limitMinor),
        state.totalDays,
      ),
      successTitle: l10n.budgetSavedTitle,
      successMessage: l10n.budgetSavedMessage(
        AppDateFormat.display(state.start),
        AppDateFormat.display(state.end),
      ),
      onSuccess: _flashSaved,
    );
  }

  void _flashSaved() {
    if (!mounted) {
      return;
    }
    setState(() => _isSaved = true);
    _savedTimer?.cancel();
    _savedTimer = Timer(AppDurations.budgetSavedFlash, () {
      if (mounted) {
        setState(() => _isSaved = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<BudgetSettingsBloc>();
    return BlocConsumer<BudgetSettingsBloc, BudgetSettingsState>(
      listenWhen: (previous, current) =>
          previous.limitText != current.limitText,
      listener: (context, state) {
        if (_limit.text != state.limitText) {
          _limit.text = state.limitText;
        }
      },
      builder: (context, state) {
        final presets = [
          (BudgetPreset.thisMonth, l10n.presetThisMonth),
          (BudgetPreset.next30, l10n.presetNext30),
          (BudgetPreset.next14, l10n.presetNext14),
          (BudgetPreset.next7, l10n.presetNext7),
        ];
        final thresholdLabels = {
          50: l10n.threshold50,
          75: l10n.threshold75,
          80: l10n.threshold80,
          90: l10n.threshold90,
          100: l10n.threshold100,
        };
        final limit = state.limitMinor;
        final days = state.end.isBefore(state.start) ? 0 : state.totalDays;
        final reason = state.formReason;
        final status = state.status;
        final error = state.showErrors && reason != null
            ? ValidationFailure(reason: reason).message(l10n)
            : status == BudgetSettingsStatus.failure
            ? state.failure?.message(l10n)
            : null;
        return CommonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FormTitle(
                title: l10n.newBudgetTarget,
                subtitle: l10n.newBudgetSubtitle,
              ),
              const SizedBox(height: AppSize.space_20),
              _Label(l10n.durationPresets, bottom: AppSize.padding_8),
              Wrap(
                spacing: AppSize.space_8,
                runSpacing: AppSize.space_8,
                children: [
                  for (final (preset, label) in presets)
                    _Pill(
                      label: label,
                      onTap: () => bloc.add(ApplyBudgetPreset(preset)),
                    ),
                ],
              ),
              const SizedBox(height: AppSize.space_16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _DateField(
                      label: l10n.startDate,
                      date: state.start,
                      onTap: () => _pick(
                        state.start,
                        (date) => bloc.add(ChangeBudgetStart(date)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSize.space_12),
                  Expanded(
                    child: _DateField(
                      label: l10n.endDate,
                      date: state.end,
                      onTap: () => _pick(
                        state.end.isBefore(state.start)
                            ? state.start
                            : state.end,
                        (date) => bloc.add(ChangeBudgetEnd(date)),
                        first: state.start,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSize.space_16),
              _Label(l10n.totalLimit),
              CommonTextField(
                label: l10n.totalLimit,
                isLabelVisible: false,
                controller: _limit,
                hintText: '0.00',
                textSize: AppSize.fontSize_14,
                prefix: Padding(
                  padding: const EdgeInsets.only(left: AppSize.padding_16),
                  child: Text(
                    MoneyFormat.symbol,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      fontWeight: FontWeight.w500,
                      color: colors.textMuted,
                    ),
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (text) => bloc.add(ChangeBudgetLimit(text)),
              ),
              const SizedBox(height: AppSize.space_8),
              Wrap(
                spacing: AppSize.space_8,
                runSpacing: AppSize.space_8,
                children: [
                  for (final amount in _quickAmounts)
                    _Pill(
                      label: MoneyFormat.rounded(amount * Money.paisePerRupee),
                      isSelected: state.limitText == '$amount',
                      isSmall: true,
                      onTap: () => bloc.add(ChangeBudgetLimit('$amount')),
                    ),
                ],
              ),
              const SizedBox(height: AppSize.space_16),
              _Label(l10n.alertThresholdLabel),
              PillSelect(
                value: '${state.alertThreshold}',
                placeholder: l10n.alertThresholdLabel,
                backgroundColor: colors.surface,
                options: [
                  for (final percent in _thresholds)
                    ('$percent', thresholdLabels[percent] ?? '$percent'),
                ],
                onChanged: (value) {
                  final percent = int.tryParse(value);
                  if (percent != null) {
                    bloc.add(ChangeBudgetThreshold(percent));
                  }
                },
              ),
              if (days > 0 && limit > 0) ...[
                const SizedBox(height: AppSize.space_16),
                _Summary(
                  days: days,
                  dailyMinor: (limit / days).round(),
                  alertMinor: (limit * state.alertThreshold / _percent).round(),
                  threshold: state.alertThreshold,
                ),
              ],
              if (state.overlaps) ...[
                const SizedBox(height: AppSize.space_8),
                Text(
                  l10n.budgetOverlapWarning,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.textMuted,
                  ),
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: AppSize.space_16),
                Container(
                  padding: const EdgeInsets.all(AppSize.padding_12),
                  decoration: BoxDecoration(
                    color: colors.dangerSoft,
                    borderRadius: BorderRadius.circular(AppSize.radius_16),
                  ),
                  child: Text(
                    error,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      fontWeight: FontWeight.w500,
                      color: colors.danger,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSize.space_24),
              CommonButton(
                label: _isSaved ? l10n.budgetSavedBang : l10n.saveBudget,
                leadingIcon: _isSaved ? LucideIcons.check : LucideIcons.save,
                isUppercase: false,
                labelFontSize: AppSize.fontSize_14,
                onPressed: status == BudgetSettingsStatus.saving ? null : _save,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FormTitle extends StatelessWidget {
  const _FormTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: AppSize.width_40,
          height: AppSize.width_40,
          decoration: BoxDecoration(color: colors.mint, shape: BoxShape.circle),
          child: Icon(
            LucideIcons.circlePlus,
            size: AppSize.icon_20,
            color: colors.ink,
          ),
        ),
        const SizedBox(width: AppSize.space_12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_16,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              Text(
                subtitle,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Live calculation: period, daily allowance and the alert amount.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.days,
    required this.dailyMinor,
    required this.alertMinor,
    required this.threshold,
  });

  final int days;
  final int dailyMinor;
  final int alertMinor;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final valueStyle = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      fontWeight: FontWeight.w500,
      color: colors.text,
    );
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_20),
      ),
      child: Column(
        children: [
          _SummaryRow(
            icon: LucideIcons.calendarRange,
            label: l10n.budgetPeriodLabel,
            value: Text(l10n.budgetSummaryDays(days), style: valueStyle),
          ),
          const SizedBox(height: AppSize.space_10),
          _SummaryRow(
            icon: LucideIcons.sparkles,
            label: l10n.dailyAllowanceLabel,
            value: Text(
              l10n.budgetPerDay(MoneyFormat.rounded(dailyMinor)),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_13,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
          ),
          const SizedBox(height: AppSize.space_10),
          _SummaryRow(
            icon: LucideIcons.bell,
            label: l10n.alertTriggersAt,
            value: Text(
              l10n.alertTriggerValue(
                MoneyFormat.rounded(alertMinor),
                threshold,
              ),
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: AppSize.icon_13, color: colors.textMuted),
        const SizedBox(width: AppSize.space_6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
        ),
        value,
      ],
    );
  }
}

/// The saved list, or the empty card.
class _SavedBudgets extends StatelessWidget {
  const _SavedBudgets();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final items = context.select((BudgetSettingsBloc bloc) => bloc.state.items);
    if (items.isEmpty) {
      return CommonCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSize.padding_16,
          vertical: AppSize.padding_40,
        ),
        child: Column(
          children: [
            Container(
              width: AppSize.width_48,
              height: AppSize.width_48,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.calendarRange,
                size: AppSize.icon_22,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSize.space_12),
            Text(
              l10n.noBudgetsYet,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_15,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSize.width_320),
              child: Text(
                l10n.noBudgetsBody,
                textAlign: TextAlign.center,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSize.width_32,
                height: AppSize.width_32,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.calendarRange,
                  size: AppSize.icon_16,
                  color: colors.text,
                ),
              ),
              const SizedBox(width: AppSize.space_10),
              Expanded(
                child: _CardHeading(
                  title: l10n.savedBudgets,
                  hint: l10n.savedBudgetsHint,
                ),
              ),
              CommonChip(label: '${items.length}'),
            ],
          ),
          const SizedBox(height: AppSize.space_16),
          for (final (index, item) in items.indexed) ...[
            if (index > 0) const SizedBox(height: AppSize.space_12),
            _BudgetTile(key: ValueKey(item.budget.id), item: item),
          ],
        ],
      ),
    );
  }
}

/// `BudgetListItem.tsx` in its narrow-screen layout.
class _BudgetTile extends StatefulWidget {
  const _BudgetTile({super.key, required this.item});

  final BudgetListItem item;

  @override
  State<_BudgetTile> createState() => _BudgetTileState();
}

class _BudgetTileState extends State<_BudgetTile> {
  bool _isConfirming = false;

  Future<void> _delete() async {
    final bloc = context.read<BudgetSettingsBloc>();
    final l10n = context.l10n;
    final before = bloc.state;
    final result = CommonStatusSheet.outcomeOf<BudgetSettingsState>(
      bloc.stream,
      isSuccess: (next) => next.removedCount > before.removedCount,
      errorOf: (next) => next.removeFailureCount > before.removeFailureCount
          ? next.failure?.message(l10n) ?? l10n.errorUnexpected
          : null,
    );
    setState(() => _isConfirming = false);
    bloc.add(RemoveBudget(widget.item.budget.id));
    await CommonStatusSheet.show(
      context,
      result: result,
      processingTitle: l10n.budgetDeletingTitle,
      processingMessage: l10n.budgetDeletingMessage,
      successTitle: l10n.budgetRemovedTitle,
      successMessage: l10n.budgetRemovedMessage,
      buttonText: l10n.statusDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final budget = widget.item.budget;
    final phase = widget.item.phase;
    final isActive = phase == BudgetPhase.active;
    final (label, variant) = switch (phase) {
      BudgetPhase.active => (l10n.phaseActive, CommonChipVariant.positive),
      BudgetPhase.upcoming => (l10n.phaseUpcoming, CommonChipVariant.info),
      BudgetPhase.past => (l10n.phasePast, CommonChipVariant.neutral),
    };
    final (iconBackground, iconColor) = switch (phase) {
      BudgetPhase.active => (colors.mint, colors.ink),
      BudgetPhase.upcoming => (
        colors.lavender.withValues(alpha: AppSize.opacity_30),
        colors.lavenderDeep,
      ),
      BudgetPhase.past => (colors.card, colors.textMuted),
    };
    final days = budget.totalDays;
    final dailyMinor = days > 0 ? (budget.amountMinor / days).round() : 0;
    final muted = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: colors.textMuted,
    );
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_16),
      decoration: BoxDecoration(
        color: isActive
            ? colors.surface
            : colors.surface.withValues(alpha: AppSize.opacity_70),
        borderRadius: BorderRadius.circular(AppSize.radius_20),
        border: isActive
            ? Border.all(
                color: colors.mint.withValues(alpha: AppSize.opacity_60),
                width: AppSize.border_1,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppSize.width_40,
                height: AppSize.width_40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.calendarRange,
                  size: AppSize.icon_18,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.budgetRange(
                              AppDateFormat.display(budget.startDate),
                              AppDateFormat.display(budget.endDate),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFontStyles.appFont(
                              fontSize: AppSize.fontSize_14,
                              fontWeight: FontWeight.w500,
                              color: colors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSize.space_8),
                        CommonChip(label: label, variant: variant),
                      ],
                    ),
                    const SizedBox(height: AppSize.space_4),
                    Row(
                      children: [
                        Text(l10n.budgetSummaryDays(days), style: muted),
                        const SizedBox(width: AppSize.space_12),
                        Icon(
                          LucideIcons.bell,
                          size: AppSize.icon_11,
                          color: colors.textMuted,
                        ),
                        const SizedBox(width: AppSize.space_4),
                        Flexible(
                          child: Text(
                            l10n.alertAtPercent(budget.alertThreshold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_4),
          Divider(
            height: AppSize.space_12,
            thickness: AppSize.border_1,
            color: colors.fg.withValues(alpha: AppSize.opacity_30),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MoneyFormat.rounded(budget.amountMinor),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_15,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      l10n.budgetPerDayShort(MoneyFormat.rounded(dailyMinor)),
                      style: muted,
                    ),
                  ],
                ),
              ),
              if (_isConfirming)
                _ConfirmDelete(
                  onConfirm: _delete,
                  onCancel: () => setState(() => _isConfirming = false),
                )
              else
                CommonIconButton(
                  icon: LucideIcons.trash2,
                  semanticLabel: l10n.deleteBudgetLabel,
                  variant: CommonIconButtonVariant.card,
                  iconColor: colors.textMuted,
                  size: AppSize.width_32,
                  iconSize: AppSize.icon_15,
                  onTap: () => setState(() => _isConfirming = true),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Delete?" with confirm and cancel circles.
class _ConfirmDelete extends StatelessWidget {
  const _ConfirmDelete({required this.onConfirm, required this.onCancel});

  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_8,
        vertical: AppSize.padding_4,
      ),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSize.radius_full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSize.padding_4),
            child: Text(
              l10n.budgetDeletePrompt,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_11,
                fontWeight: FontWeight.w500,
                color: colors.danger,
              ),
            ),
          ),
          const SizedBox(width: AppSize.space_6),
          _Circle(
            icon: LucideIcons.check,
            label: l10n.confirmDeleteLabel,
            background: colors.danger,
            foreground: colors.textOnInk,
            onTap: onConfirm,
          ),
          const SizedBox(width: AppSize.space_6),
          _Circle(
            icon: LucideIcons.x,
            label: l10n.cancel,
            background: colors.surface,
            foreground: colors.textMuted,
            onTap: onCancel,
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSize.width_28,
          height: AppSize.width_28,
          child: Icon(icon, size: AppSize.icon_13, color: foreground),
        ),
      ),
    ),
  );
}

/// "Categories" and "Payment methods": chips with × while more than one is
/// left.
class _NamesCard extends StatelessWidget {
  const _NamesCard({
    required this.title,
    required this.hint,
    required this.names,
    required this.onDelete,
  });

  final String title;
  final String hint;
  final List<String> names;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final canDelete = names.length > 1;
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _CardHeading(title: title, hint: hint),
              ),
              CommonChip(label: '${names.length}'),
            ],
          ),
          const SizedBox(height: AppSize.space_16),
          Wrap(
            spacing: AppSize.space_6,
            runSpacing: AppSize.space_6,
            children: [
              for (final (index, name) in names.indexed)
                Container(
                  key: ValueKey(name),
                  padding: EdgeInsets.only(
                    left: AppSize.padding_12,
                    right: canDelete ? AppSize.padding_4 : AppSize.padding_12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSize.radius_full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSize.padding_6,
                        ),
                        child: Text(
                          name,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_12,
                            fontWeight: FontWeight.w500,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                      if (canDelete)
                        Semantics(
                          button: true,
                          label: l10n.deleteNamed(name),
                          excludeSemantics: true,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => onDelete(index),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSize.padding_4),
                              child: Icon(
                                LucideIcons.x,
                                size: AppSize.icon_12,
                                color: colors.textMuted.withValues(
                                  alpha: AppSize.opacity_50,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardHeading extends StatelessWidget {
  const _CardHeading({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_15,
            fontWeight: FontWeight.w500,
            color: colors.text,
          ),
        ),
        Text(
          hint,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            color: colors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.bottom = AppSize.padding_6});

  final String text;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: Text(
      text,
      style: AppFontStyles.appFont(
        fontSize: AppSize.fontSize_12,
        fontWeight: FontWeight.w500,
        color: context.colors.textMuted,
      ),
    ),
  );
}

/// Preset and quick-amount pills; quick amounts turn ink when chosen.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.isSmall = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.ink : colors.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? AppSize.padding_12 : AppSize.padding_14,
              vertical: isSmall ? AppSize.padding_4 : AppSize.padding_6,
            ),
            child: Text(
              label,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: isSelected ? colors.textOnInk : colors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final CalendarDate date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label),
        Semantics(
          button: true,
          label: label,
          child: Material(
            color: colors.surface,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Container(
                height: AppSize.height_44,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.padding_16,
                ),
                child: Text(
                  AppDateFormat.display(date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
