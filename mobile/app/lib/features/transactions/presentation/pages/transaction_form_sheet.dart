import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/amount_expression.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_event.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_state.dart';
import 'package:flutter_app/injection_container.dart';

/// Bottom sheet to add, or edit, an expense or income record.
abstract final class TransactionFormSheet {
  static Future<void> show(BuildContext context, {ExpenseEntity? editing}) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      return Future.value();
    }
    final me = PersonRef(id: user.id, name: user.name, username: user.username);
    return CommonBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider(
        create: (_) => sl<TransactionFormBloc>()
          ..add(
            OpenTransactionForm(
              me: me,
              today: CalendarDate.today(),
              editing: editing,
            ),
          ),
        child: const _TransactionFormView(),
      ),
    );
  }
}

class _TransactionFormView extends StatefulWidget {
  const _TransactionFormView();

  @override
  State<_TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<_TransactionFormView> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  bool _didSeed = false;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _seed(TransactionFormState state) {
    if (_didSeed || state.status == TransactionFormStatus.initial) {
      return;
    }
    _didSeed = true;
    _amount.text = state.amountText;
    _description.text = state.description;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<TransactionFormBloc, TransactionFormState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.amountText != current.amountText,
      listener: (context, state) {
        _seed(state);
        if (_amount.text != state.amountText) {
          _amount.value = TextEditingValue(
            text: state.amountText,
            selection: TextSelection.collapsed(offset: state.amountText.length),
          );
        }
        if (state.status == TransactionFormStatus.saved) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final bloc = context.read<TransactionFormBloc>();
        final isSaving = state.status == TransactionFormStatus.saving;
        return CommonSheetLayout(
          title: state.isEditing
              ? l10n.formEditTransaction
              : l10n.formAddTransaction,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.failure case final failure?)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSize.padding_12),
                  child: _ErrorText(message: failure.message(l10n)),
                ),
              CommonButton(
                label: state.isEditing
                    ? l10n.saveChanges
                    : state.isIncome
                    ? l10n.addIncomeButton
                    : l10n.addExpenseButton,
                isLoading: isSaving,
                isUppercase: false,
                onPressed: () => bloc.add(const SubmitTransactionForm()),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CommonSegmentedTabs<ExpenseType>(
                tabs: [
                  (ExpenseType.personal, l10n.typeExpense),
                  (ExpenseType.income, l10n.typeIncome),
                ],
                selected: state.type == ExpenseType.income
                    ? ExpenseType.income
                    : ExpenseType.personal,
                onChanged: (type) => bloc.add(ChangeFormType(type)),
              ),
              const SizedBox(height: AppSize.space_16),
              CommonTextField(
                label: l10n.amountLabel,
                controller: _amount,
                hintText: l10n.amountHint,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/ ]')),
                ],
                prefixIcon: LucideIcons.indianRupee,
                autofocus: !state.isEditing,
                onChanged: (text) => bloc.add(ChangeFormAmount(text)),
                below: _AmountHelper(text: state.amountText),
              ),
              const SizedBox(height: AppSize.space_16),
              CommonTextField(
                label: l10n.descriptionLabel,
                trailingLabel: l10n.optionalSuffix,
                controller: _description,
                hintText: l10n.descriptionHint,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (text) => bloc.add(ChangeFormDescription(text)),
              ),
              const SizedBox(height: AppSize.space_16),
              _DateRow(date: state.date),
              const SizedBox(height: AppSize.space_16),
              _CategoryPicker(state: state),
              if (state.type == ExpenseType.personal) ...[
                const SizedBox(height: AppSize.space_16),
                _BudgetToggle(isOn: state.includeInBudget),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSize.padding_12),
        decoration: BoxDecoration(
          color: colors.dangerSoft,
          borderRadius: BorderRadius.circular(AppSize.radius_16),
        ),
        child: Text(
          message,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            fontWeight: FontWeight.w500,
            color: colors.danger,
          ),
        ),
      ),
    );
  }
}

/// Shows the result of "120+80" under the field.
class _AmountHelper extends StatelessWidget {
  const _AmountHelper({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<TransactionFormBloc>();
    final result = AmountExpression.isExpression(text)
        ? AmountExpression.evaluate(text)
        : null;
    final operators = [
      (AmountExpression.plus, '+', l10n.operatorPlus),
      (AmountExpression.minus, '−', l10n.operatorMinus),
      (AmountExpression.times, '×', l10n.operatorTimes),
      (AmountExpression.divide, '÷', l10n.operatorDivide),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: AppSize.padding_8),
      child: Row(
        children: [
          for (final (operator, glyph, label) in operators)
            Padding(
              padding: const EdgeInsets.only(right: AppSize.padding_8),
              child: Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                child: Material(
                  color: colors.surface,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => bloc.add(AppendFormOperator(operator)),
                    child: SizedBox.square(
                      dimension: AppSize.height_40,
                      child: Center(
                        child: Text(
                          glyph,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_16,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (result != null)
            Text(
              '= ${MoneyFormat.amount(result)}',
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.date});

  final CalendarDate? date;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<TransactionFormBloc>();
    final today = CalendarDate.today();
    final yesterday = today.addDays(-1);
    final current = date;
    final isCustom =
        current != null && current != today && current != yesterday;
    Future<void> pick() async {
      final initial = current ?? today;
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime(initial.year, initial.month, initial.day),
        firstDate: DateTime(today.year - 10),
        lastDate: DateTime(today.year + 1, 12, 31),
      );
      if (picked != null) {
        bloc.add(
          ChangeFormDate(CalendarDate(picked.year, picked.month, picked.day)),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dateLabel,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_11,
            fontWeight: FontWeight.w500,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        Wrap(
          spacing: AppSize.space_8,
          runSpacing: AppSize.space_8,
          children: [
            _ChoiceChip(
              label: l10n.dateToday,
              isSelected: current == today,
              onTap: () => bloc.add(ChangeFormDate(today)),
            ),
            _ChoiceChip(
              label: l10n.dateYesterday,
              isSelected: current == yesterday,
              onTap: () => bloc.add(ChangeFormDate(yesterday)),
            ),
            _ChoiceChip(
              label: isCustom ? AppDateFormat.display(current) : l10n.datePick,
              icon: LucideIcons.calendar,
              isSelected: isCustom,
              onTap: pick,
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bloc = context.read<TransactionFormBloc>();
    if (state.categories.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.categoryLabel,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_11,
            fontWeight: FontWeight.w500,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        Wrap(
          spacing: AppSize.space_8,
          runSpacing: AppSize.space_8,
          children: [
            for (final category in state.categories)
              _ChoiceChip(
                label: category.name,
                isSelected: category.id == state.categoryId,
                onTap: () => bloc.add(
                  SelectFormCategory(
                    state.isIncome && category.id == state.categoryId
                        ? null
                        : category.id,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BudgetToggle extends StatelessWidget {
  const _BudgetToggle({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_16,
        vertical: AppSize.padding_4,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_20),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: isOn,
        activeThumbColor: colors.mint,
        activeTrackColor: colors.ink,
        title: Text(
          context.l10n.countInBudget,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            fontWeight: FontWeight.w500,
            color: colors.text,
          ),
        ),
        onChanged: (_) =>
            context.read<TransactionFormBloc>().add(const ToggleFormBudget()),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isSelected ? colors.textOnInk : colors.text;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.ink : colors.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.height_40),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: AppSize.icon_14, color: foreground),
                    const SizedBox(width: AppSize.space_6),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_13,
                      fontWeight: FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
