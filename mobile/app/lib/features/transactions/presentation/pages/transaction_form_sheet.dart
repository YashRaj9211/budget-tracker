import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_category_icon.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/amount_expression.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_form_bloc.dart';
import 'package:flutter_app/features/split/presentation/widgets/split_form_body.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_event.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_state.dart';
import 'package:flutter_app/injection_container.dart';

/// Bottom sheet to add, or edit, an expense or income record.
abstract final class TransactionFormSheet {
  /// With [splitOnly] the form is a split from the start and the type
  /// switch is hidden; [fixedGroupId] also fixes the group.
  static Future<void> show(
    BuildContext context, {
    ExpenseEntity? editing,
    bool splitOnly = false,
    String? fixedGroupId,
  }) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      return Future.value();
    }
    final me = PersonRef(id: user.id, name: user.name, username: user.username);
    final asSplit = splitOnly || fixedGroupId != null;
    return CommonBottomSheet.show<void>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => sl<TransactionFormBloc>()
              ..add(
                OpenTransactionForm(
                  me: me,
                  today: CalendarDate.today(),
                  editing: editing,
                  asSplit: asSplit,
                ),
              ),
          ),
          BlocProvider(
            create: (_) => sl<SplitFormBloc>()
              ..add(
                OpenSplitForm(
                  me: me,
                  fixedGroupId: fixedGroupId,
                  editing: editing?.isSplit ?? false ? editing : null,
                ),
              ),
          ),
        ],
        child: _TransactionFormView(
          isSplitOnly: asSplit,
          isGroupFixed: fixedGroupId != null,
        ),
      ),
    );
  }
}

class _TransactionFormView extends StatefulWidget {
  const _TransactionFormView({
    required this.isSplitOnly,
    required this.isGroupFixed,
  });

  final bool isSplitOnly;
  final bool isGroupFixed;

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

  /// Mirrors the shared fields into the split part of the form.
  void _syncSplit(BuildContext context, TransactionFormState state) {
    final split = context.read<SplitFormBloc>();
    final result = AmountExpression.isExpression(state.amountText)
        ? AmountExpression.evaluate(state.amountText)
        : null;
    split
      ..add(
        ChangeSplitAmount(
          result == null ? state.amountText : MoneyFormat.editable(result),
        ),
      )
      ..add(ChangeSplitDescription(state.description));
    final date = state.date;
    if (date != null) {
      split.add(ChangeSplitDate(date));
    }
    String? name;
    for (final category in state.categories) {
      if (category.id == state.categoryId) {
        name = category.name;
      }
    }
    final isCustom = TransactionFormBloc.isCustomId(state.categoryId);
    split.add(
      ChangeSplitEntry(
        categoryId: isCustom ? null : state.categoryId,
        categoryName: name,
        customCategory: isCustom ? name : null,
        account: state.account,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<TransactionFormBloc, TransactionFormState>(
          listenWhen: (previous, current) =>
              previous.amountText != current.amountText ||
              previous.description != current.description ||
              previous.date != current.date ||
              previous.categoryId != current.categoryId ||
              previous.account != current.account ||
              previous.categories != current.categories,
          listener: _syncSplit,
        ),
        BlocListener<SplitFormBloc, SplitFormState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == SplitFormStatus.saved) {
              Navigator.of(context).pop();
            } else if (state.status == SplitFormStatus.failure) {
              CommonSnackbar.show(
                context,
                message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
                isError: true,
              );
            }
          },
        ),
      ],
      child: _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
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
        final split = context.watch<SplitFormBloc>().state;
        final isSplit = state.type == ExpenseType.split;
        final isSaving = isSplit
            ? split.status == SplitFormStatus.saving
            : state.status == TransactionFormStatus.saving;
        final splitProblem = isSplit ? splitProblemText(l10n, split) : null;
        final failureText = isSplit
            ? splitProblem
            : state.failure?.message(l10n);
        return CommonSheetLayout(
          title: state.isEditing
              ? l10n.formEditTransaction
              : widget.isGroupFixed
              ? l10n.groupExpenseTitle
              : isSplit
              ? l10n.splitFormTitle
              : l10n.formAddTransaction,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (failureText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSize.padding_12),
                  child: _ErrorText(message: failureText),
                ),
              CommonButton(
                label: state.isEditing
                    ? l10n.saveChanges
                    : isSplit
                    ? l10n.splitAddButton
                    : state.isIncome
                    ? l10n.addIncomeButton
                    : l10n.addExpenseButton,
                isLoading: isSaving,
                isUppercase: false,
                onPressed: () => isSplit
                    ? context.read<SplitFormBloc>().add(const SubmitSplit())
                    : bloc.add(const SubmitTransactionForm()),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isSplitOnly && !(state.isEditing && isSplit)) ...[
                CommonSegmentedTabs<ExpenseType>(
                  tabs: [
                    (ExpenseType.personal, l10n.typeExpense),
                    (ExpenseType.income, l10n.typeIncome),
                    if (!state.isEditing) (ExpenseType.split, l10n.chipSplit),
                  ],
                  selected: state.type,
                  onChanged: (type) => bloc.add(ChangeFormType(type)),
                ),
                const SizedBox(height: AppSize.space_16),
              ],
              _AmountCard(
                controller: _amount,
                text: state.amountText,
                type: state.type,
                autofocus: !state.isEditing,
              ),
              const SizedBox(height: AppSize.space_16),
              CommonTextField(
                label: l10n.descriptionLabel,
                trailingLabel: l10n.optionalSuffix,
                controller: _description,
                hintText: l10n.descriptionHint,
                prefix: _DescriptionIcon(state: state),
                textCapitalization: TextCapitalization.sentences,
                onChanged: (text) => bloc.add(ChangeFormDescription(text)),
              ),
              if (isSplit) ...[
                const SizedBox(height: AppSize.space_16),
                const SplitFormBody(),
              ],
              const SizedBox(height: AppSize.space_16),
              _DateRow(date: state.date),
              const SizedBox(height: AppSize.space_16),
              _CategoryPicker(state: state),
              if (state.type == ExpenseType.personal) ...[
                const SizedBox(height: AppSize.space_16),
                _BudgetCheckbox(isOn: state.includeInBudget),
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

class _DateRow extends StatefulWidget {
  const _DateRow({required this.date});

  final CalendarDate? date;

  @override
  State<_DateRow> createState() => _DateRowState();
}

class _DateRowState extends State<_DateRow> {
  bool _showCalendar = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<TransactionFormBloc>();
    final today = CalendarDate.today();
    final yesterday = today.addDays(-1);
    final current = widget.date;
    final isCustom =
        current != null && current != today && current != yesterday;
    final initial = current ?? today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dateLabel,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            fontWeight: FontWeight.w500,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ChoiceChip(
                label: l10n.dateToday,
                isSelected: current == today,
                onTap: () {
                  bloc.add(ChangeFormDate(today));
                  setState(() => _showCalendar = false);
                },
              ),
              const SizedBox(width: AppSize.space_8),
              _ChoiceChip(
                label: l10n.dateYesterday,
                isSelected: current == yesterday,
                onTap: () {
                  bloc.add(ChangeFormDate(yesterday));
                  setState(() => _showCalendar = false);
                },
              ),
              const SizedBox(width: AppSize.space_8),
              _ChoiceChip(
                label: isCustom
                    ? AppDateFormat.display(current)
                    : l10n.datePick,
                icon: LucideIcons.calendar,
                isSelected: isCustom || _showCalendar,
                onTap: () => setState(() => _showCalendar = !_showCalendar),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: AppDurations.medium,
          alignment: Alignment.topCenter,
          child: _showCalendar
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSize.padding_8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppSize.radius_20),
                    ),
                    child: CalendarDatePicker(
                      initialDate: DateTime(
                        initial.year,
                        initial.month,
                        initial.day,
                      ),
                      firstDate: DateTime(today.year - 10),
                      lastDate: DateTime(today.year + 1, 12, 31),
                      onDateChanged: (picked) {
                        bloc.add(
                          ChangeFormDate(
                            CalendarDate(picked.year, picked.month, picked.day),
                          ),
                        );
                        setState(() => _showCalendar = false);
                      },
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Payment method and category pickers (`CategoryAccountSelector.tsx`):
/// pills, an "add" row, and hold-to-delete.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TransactionFormBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PillSection(
          label: l10n.paymentMethodLabel,
          addLabel: l10n.addMethod,
          addHint: l10n.methodHint,
          items: [for (final method in state.methods) (method, method)],
          selectedKey: state.account,
          onSelect: (key) => bloc.add(SelectFormMethod(key)),
          onAdd: (name) => bloc.add(AddFormMethod(name)),
          onDelete: (key) => bloc.add(DeleteFormMethod(key)),
          deleteTitle: l10n.deleteMethodTitle,
          deleteBody: l10n.deleteMethodBody,
          cannotDelete: l10n.cannotDeleteMethod,
        ),
        const SizedBox(height: AppSize.space_16),
        _PillSection(
          label: l10n.categoryLabel,
          addLabel: l10n.addCategory,
          addHint: l10n.categoryAddHint,
          items: [
            for (final category in state.categories)
              (category.id, category.name),
          ],
          selectedKey: state.categoryId,
          onSelect: (key) => bloc.add(
            SelectFormCategory(
              state.isIncome && key == state.categoryId ? null : key,
            ),
          ),
          onAdd: (name) => bloc.add(AddFormCategory(name)),
          onDelete: (key) => bloc.add(DeleteFormCategory(key)),
          deleteTitle: l10n.deleteCategoryTitle,
          deleteBody: l10n.deleteCategoryBody,
          cannotDelete: l10n.cannotDeleteCategory,
        ),
      ],
    );
  }
}

class _PillSection extends StatefulWidget {
  const _PillSection({
    required this.label,
    required this.addLabel,
    required this.addHint,
    required this.items,
    required this.selectedKey,
    required this.onSelect,
    required this.onAdd,
    required this.onDelete,
    required this.deleteTitle,
    required this.deleteBody,
    required this.cannotDelete,
  });

  final String label;
  final String addLabel;
  final String addHint;

  /// (key, name) pairs.
  final List<(String, String)> items;
  final String? selectedKey;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onDelete;
  final String deleteTitle;
  final String Function(String name) deleteBody;
  final String Function(String name) cannotDelete;

  @override
  State<_PillSection> createState() => _PillSectionState();
}

class _PillSectionState extends State<_PillSection> {
  final _input = TextEditingController();
  bool _adding = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _input.text.trim();
    if (text.isEmpty) {
      return;
    }
    widget.onAdd(text);
    _input.clear();
    setState(() => _adding = false);
  }

  Future<void> _confirmDelete(String key, String name) async {
    final l10n = context.l10n;
    if (widget.items.length <= 1) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          backgroundColor: dialogContext.colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSize.radius_24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSize.padding_20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.cannotDeleteTitle,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_17,
                    fontWeight: FontWeight.w500,
                    color: dialogContext.colors.text,
                  ),
                ),
                const SizedBox(height: AppSize.space_8),
                Text(
                  widget.cannotDelete(name),
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_13,
                    color: dialogContext.colors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSize.space_16),
                CommonButton(
                  label: l10n.gotIt,
                  isUppercase: false,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }
    final confirmed = await CommonConfirmationDialog.show(
      context,
      title: widget.deleteTitle,
      message: widget.deleteBody(name),
      confirmLabel: l10n.delete,
    );
    if (confirmed) {
      widget.onDelete(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(width: AppSize.space_6),
            Expanded(
              child: Text(
                l10n.holdToDelete,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_10,
                  color: colors.textMuted.withValues(alpha: AppSize.opacity_60),
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(AppSize.radius_full),
              onTap: () => setState(() => _adding = !_adding),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.padding_8,
                  vertical: AppSize.padding_6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.plus,
                      size: AppSize.icon_12,
                      color: colors.fg,
                    ),
                    const SizedBox(width: AppSize.space_4),
                    Text(
                      _adding ? l10n.cancel : widget.addLabel,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_11,
                        fontWeight: FontWeight.w500,
                        color: colors.fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_adding)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSize.padding_10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    onSubmitted: (_) => _submit(),
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.text,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: colors.surface,
                      hintText: widget.addHint,
                      hintStyle: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted.withValues(
                          alpha: AppSize.opacity_60,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSize.padding_14,
                        vertical: AppSize.padding_10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSize.radius_full,
                        ),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSize.space_8),
                Material(
                  color: colors.ink,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSize.padding_12,
                        vertical: AppSize.padding_10,
                      ),
                      child: Text(
                        l10n.saveShort,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          fontWeight: FontWeight.w500,
                          color: colors.textOnInk,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSize.space_6),
        Wrap(
          spacing: AppSize.space_6,
          runSpacing: AppSize.space_6,
          children: [
            for (final (key, name) in widget.items)
              _ChoiceChip(
                label: name,
                isSelected: key == widget.selectedKey,
                onTap: () => widget.onSelect(key),
                onLongPress: () => _confirmDelete(key, name),
              ),
          ],
        ),
      ],
    );
  }
}

class _BudgetCheckbox extends StatelessWidget {
  const _BudgetCheckbox({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bloc = context.read<TransactionFormBloc>();
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppSize.radius_20),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSize.radius_20),
        onTap: () => bloc.add(const ToggleFormBudget()),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSize.padding_16,
            vertical: AppSize.padding_12,
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: AppSize.icon_20,
                child: Checkbox(
                  value: isOn,
                  activeColor: colors.ink,
                  checkColor: colors.textOnInk,
                  side: BorderSide(color: colors.textMuted),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSize.radius_6),
                  ),
                  onChanged: (_) => bloc.add(const ToggleFormBudget()),
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              Text(
                context.l10n.countInBudget,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_14,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Auto icon in the description field, from the typed text and category.
class _DescriptionIcon extends StatelessWidget {
  const _DescriptionIcon({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    String? categoryName;
    for (final category in state.categories) {
      if (category.id == state.categoryId) {
        categoryName = category.name;
      }
    }
    final hasText = state.description.trim().isNotEmpty;
    final visual = CategorySuggestion.visualFor(
      category: categoryName,
      description: state.description,
      isIncome: state.isIncome,
    );
    return Padding(
      padding: const EdgeInsets.only(left: AppSize.padding_8),
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: hasText
            ? CommonCategoryIcon(visual: visual, size: 32)
            : Opacity(
                opacity: AppSize.opacity_60,
                child: Container(
                  width: AppSize.width_32,
                  height: AppSize.height_32,
                  decoration: BoxDecoration(
                    color: colors.card,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    CommonCategoryIcon.iconFor(visual.icon),
                    size: AppSize.icon_16,
                    color: colors.textMuted,
                  ),
                ),
              ),
      ),
    );
  }
}

/// `AmountCalculatorInput.tsx`: the big centered amount with the live
/// result and the + − × ÷ keys.
class _AmountCard extends StatefulWidget {
  const _AmountCard({
    required this.controller,
    required this.text,
    required this.type,
    required this.autofocus,
  });

  final TextEditingController controller;
  final String text;
  final ExpenseType type;
  final bool autofocus;

  @override
  State<_AmountCard> createState() => _AmountCardState();
}

class _AmountCardState extends State<_AmountCard> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  /// Like the web's blur: a sum is replaced by its result.
  void _onFocus() {
    if (_focus.hasFocus) {
      return;
    }
    final text = widget.controller.text;
    if (!AmountExpression.isExpression(text)) {
      return;
    }
    final result = AmountExpression.evaluate(text);
    if (result != null) {
      context.read<TransactionFormBloc>().add(
        ChangeFormAmount(MoneyFormat.editable(result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<TransactionFormBloc>();
    final accent = switch (widget.type) {
      ExpenseType.income => colors.mintDeep,
      ExpenseType.split => colors.fg,
      ExpenseType.personal => colors.danger,
    };
    final result = AmountExpression.isExpression(widget.text)
        ? AmountExpression.evaluate(widget.text)
        : null;
    final operators = [
      (AmountExpression.plus, '+', l10n.operatorPlus),
      (AmountExpression.minus, '−', l10n.operatorMinus),
      (AmountExpression.times, '×', l10n.operatorTimes),
      (AmountExpression.divide, '÷', l10n.operatorDivide),
    ];
    final hasText = widget.text.isNotEmpty;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focus.requestFocus,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSize.padding_16,
          AppSize.padding_12,
          AppSize.padding_16,
          AppSize.padding_16,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSize.radius_24),
        ),
        child: Column(
          children: [
            Text(
              l10n.amountLabel.toUpperCase(),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_11,
                fontWeight: FontWeight.w500,
                color: colors.textMuted,
              ).copyWith(letterSpacing: AppSize.letterSpacing_1),
            ),
            const SizedBox(height: AppSize.space_4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Opacity(
                  opacity: AppSize.opacity_60,
                  child: Text(
                    MoneyFormat.symbol,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_30,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(width: AppSize.space_4),
                Flexible(
                  child: IntrinsicWidth(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppSize.width_24,
                      ),
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _focus,
                        autofocus: widget.autofocus,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.+\-*/ ]'),
                          ),
                        ],
                        onChanged: (text) => bloc.add(ChangeFormAmount(text)),
                        cursorColor: accent,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_36,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: l10n.amountHint,
                          hintStyle: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_36,
                            fontWeight: FontWeight.w700,
                            color: colors.textMuted.withValues(
                              alpha: AppSize.opacity_30,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (result != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSize.padding_4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.padding_10,
                    vertical: AppSize.padding_2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.mint.withValues(alpha: AppSize.opacity_20),
                    borderRadius: BorderRadius.circular(AppSize.radius_full),
                  ),
                  child: Text(
                    '= ${MoneyFormat.amount(result)}',
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      fontWeight: FontWeight.w600,
                      color: colors.mintDeep,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSize.space_8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (index, (operator, glyph, label))
                    in operators.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSize.space_8),
                  Semantics(
                    button: true,
                    label: label,
                    excludeSemantics: true,
                    child: Opacity(
                      opacity: hasText ? 1 : AppSize.opacity_40,
                      child: Material(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(
                          AppSize.radius_full,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            AppSize.radius_full,
                          ),
                          onTap: hasText
                              ? () => bloc.add(AppendFormOperator(operator))
                              : null,
                          child: SizedBox(
                            width: AppSize.width_44,
                            height: AppSize.height_36,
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
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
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
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onLongPress!();
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.height_36),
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
                      fontSize: AppSize.fontSize_12,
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
