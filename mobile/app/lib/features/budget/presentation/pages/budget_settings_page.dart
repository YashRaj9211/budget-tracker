import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_bar.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_bloc.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_event.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_state.dart';

/// `/budget`: create budgets and manage saved ones.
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
    return BlocListener<BudgetSettingsBloc, BudgetSettingsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == BudgetSettingsStatus.saved) {
          CommonSnackbar.show(context, message: l10n.budgetSaved);
        } else if (state.status == BudgetSettingsStatus.failure) {
          CommonSnackbar.show(
            context,
            message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
            isError: true,
          );
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.canvas,
        body: SafeArea(
          child: Column(
            children: [
              CommonAppBar(title: l10n.budgetSettingsTitle),
              const Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(AppSize.padding_16),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BudgetForm(),
                      SizedBox(height: AppSize.space_16),
                      _SavedBudgets(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetForm extends StatefulWidget {
  const _BudgetForm();

  @override
  State<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<_BudgetForm> {
  static const List<int> _quickAmounts = [5000, 10000, 20000, 50000];
  final _limit = TextEditingController();

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _pick(
    BuildContext context,
    CalendarDate initial,
    ValueChanged<CalendarDate> onPicked,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(initial.year - 5),
      lastDate: DateTime(initial.year + 10),
    );
    if (picked != null) {
      onPicked(CalendarDate(picked.year, picked.month, picked.day));
    }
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
        int limit;
        try {
          limit = Money.parsePaise(state.limitText.replaceAll(',', ''));
        } on FormatException {
          limit = 0;
        }
        final days = state.totalDays;
        return CommonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.newBudgetTarget,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_16,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              Text(
                l10n.newBudgetSubtitle,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: AppSize.space_16),
              _Label(l10n.durationPresets),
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
                children: [
                  Expanded(
                    child: _DateField(
                      label: l10n.startDate,
                      date: state.start,
                      onTap: () => _pick(
                        context,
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
                        context,
                        state.end,
                        (date) => bloc.add(ChangeBudgetEnd(date)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSize.space_16),
              CommonTextField(
                label: l10n.totalLimit,
                controller: _limit,
                hintText: '0.00',
                prefixIcon: LucideIcons.indianRupee,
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
                      onTap: () => bloc.add(ChangeBudgetLimit('$amount')),
                    ),
                ],
              ),
              const SizedBox(height: AppSize.space_16),
              Container(
                padding: const EdgeInsets.all(AppSize.padding_12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSize.radius_20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.budgetSummaryDays(days),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                    ),
                    if (limit > 0 && days > 0)
                      Text(
                        l10n.budgetSummaryDaily(
                          MoneyFormat.rounded(limit ~/ days),
                        ),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (state.overlaps) ...[
                const SizedBox(height: AppSize.space_8),
                Text(
                  l10n.budgetOverlapWarning,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.danger,
                  ),
                ),
              ],
              const SizedBox(height: AppSize.space_16),
              CommonButton(
                label: l10n.saveBudget,
                isUppercase: false,
                isLoading: state.status == BudgetSettingsStatus.saving,
                onPressed: () => bloc.add(const SaveBudget()),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedBudgets extends StatelessWidget {
  const _SavedBudgets();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final items = context.select((BudgetSettingsBloc bloc) => bloc.state.items);
    if (items.isEmpty) {
      return CommonCard(
        padding: const EdgeInsets.all(AppSize.padding_24),
        child: Column(
          children: [
            Icon(
              LucideIcons.calendarRange,
              size: AppSize.icon_28,
              color: colors.textMuted,
            ),
            const SizedBox(height: AppSize.space_8),
            Text(
              l10n.noBudgetsYet,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_15,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_4),
            Text(
              l10n.noBudgetsBody,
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
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.savedBudgets,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_15,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ),
              CommonChip(label: l10n.budgetCycles(items.length)),
            ],
          ),
          const SizedBox(height: AppSize.space_12),
          for (final item in items)
            Padding(
              key: ValueKey(item.budget.id),
              padding: const EdgeInsets.only(bottom: AppSize.padding_8),
              child: _BudgetTile(item: item),
            ),
        ],
      ),
    );
  }
}

class _BudgetTile extends StatelessWidget {
  const _BudgetTile({required this.item});

  final BudgetListItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final budget = item.budget;
    final (label, variant) = switch (item.phase) {
      BudgetPhase.active => (l10n.phaseActive, CommonChipVariant.positive),
      BudgetPhase.upcoming => (l10n.phaseUpcoming, CommonChipVariant.info),
      BudgetPhase.past => (l10n.phasePast, CommonChipVariant.neutral),
    };
    return Container(
      padding: const EdgeInsets.only(left: AppSize.padding_12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSize.padding_12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSize.space_8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        MoneyFormat.rounded(budget.amountMinor),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_15,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      CommonChip(label: label, variant: variant),
                    ],
                  ),
                  const SizedBox(height: AppSize.space_4),
                  Text(
                    '${AppDateFormat.display(budget.startDate)} → '
                    '${AppDateFormat.display(budget.endDate)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                  Text(
                    '${l10n.budgetSummaryDays(budget.totalDays)} · '
                    '${l10n.budgetSpentOfLimit(MoneyFormat.rounded(item.spentMinor))}',
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.deleteBudgetLabel,
            excludeSemantics: true,
            child: IconButton(
              onPressed: () async {
                final bloc = context.read<BudgetSettingsBloc>();
                final confirmed = await CommonConfirmationDialog.show(
                  context,
                  title: l10n.deleteBudgetTitle,
                  message: l10n.deleteBudgetBody,
                  confirmLabel: l10n.delete,
                );
                if (confirmed) {
                  bloc.add(RemoveBudget(budget.id));
                }
              },
              icon: Icon(
                LucideIcons.trash2,
                size: AppSize.icon_16,
                color: colors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSize.padding_8),
    child: Text(
      text,
      style: AppFontStyles.appFont(
        fontSize: AppSize.fontSize_11,
        fontWeight: FontWeight.w500,
        color: context.colors.textMuted,
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.height_40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_14),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_13,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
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
        Material(
          color: colors.surface,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: SizedBox(
              height: AppSize.height_48,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.padding_12,
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.calendar,
                      size: AppSize.icon_14,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: AppSize.space_6),
                    Expanded(
                      child: Text(
                        AppDateFormat.display(date),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          color: colors.text,
                        ),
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
  }
}
