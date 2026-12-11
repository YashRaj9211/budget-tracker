import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_event.dart';

/// `SettleUpModal.tsx`: records a payment made outside the app.
abstract final class SettleUpSheet {
  static Future<void> show(
    BuildContext context, {
    required List<PersonRef> members,
    PersonRef? from,
    PersonRef? to,
    int amountMinor = 0,
  }) {
    final bloc = context.read<GroupDetailBloc>();
    return CommonBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _SettleView(
          members: members,
          from: from,
          to: to,
          amountMinor: amountMinor,
        ),
      ),
    );
  }
}

class _SettleView extends StatefulWidget {
  const _SettleView({
    required this.members,
    required this.from,
    required this.to,
    required this.amountMinor,
  });

  final List<PersonRef> members;
  final PersonRef? from;
  final PersonRef? to;
  final int amountMinor;

  @override
  State<_SettleView> createState() => _SettleViewState();
}

class _SettleViewState extends State<_SettleView> {
  static const List<int> _presets = [100, 250, 500, 1000, 2000, 5000];
  late final TextEditingController _amount = TextEditingController(
    text: widget.amountMinor > 0
        ? MoneyFormat.editable(widget.amountMinor)
        : '',
  );
  PersonRef? _from;
  PersonRef? _to;

  @override
  void initState() {
    super.initState();
    _from = widget.from;
    _to = widget.to;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _amountMinor {
    try {
      return Money.parsePaise(_amount.text.trim());
    } on FormatException {
      return 0;
    }
  }

  bool get _canSubmit =>
      _from != null && _to != null && _from?.id != _to?.id && _amountMinor > 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonSheetLayout(
      title: l10n.settleUpTitle,
      footer: CommonButton(
        label: l10n.recordPayment,
        isUppercase: false,
        onPressed: _canSubmit
            ? () {
                final from = _from;
                final to = _to;
                if (from == null || to == null) {
                  return;
                }
                context.read<GroupDetailBloc>().add(
                  RecordPayment(from: from, to: to, amountMinor: _amountMinor),
                );
                Navigator.of(context).pop();
              }
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settleUpNote,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          _PersonPicker(
            label: l10n.settlePaidBy,
            members: widget.members,
            selected: _from,
            onSelected: (person) => setState(() => _from = person),
          ),
          const SizedBox(height: AppSize.space_16),
          _PersonPicker(
            label: l10n.settlePaidTo,
            members: widget.members,
            selected: _to,
            disabledId: _from?.id,
            onSelected: (person) => setState(() => _to = person),
          ),
          const SizedBox(height: AppSize.space_16),
          CommonTextField(
            label: l10n.settleAmount,
            controller: _amount,
            hintText: '0.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSize.space_8),
          Wrap(
            spacing: AppSize.space_8,
            runSpacing: AppSize.space_8,
            children: [
              for (final preset in _presets)
                ActionChip(
                  label: Text(
                    MoneyFormat.rounded(preset * Money.paisePerRupee),
                  ),
                  backgroundColor: colors.surface,
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  onPressed: () => setState(() => _amount.text = '$preset'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonPicker extends StatelessWidget {
  const _PersonPicker({
    required this.label,
    required this.members,
    required this.selected,
    required this.onSelected,
    this.disabledId,
  });

  final String label;
  final List<PersonRef> members;
  final PersonRef? selected;
  final String? disabledId;
  final ValueChanged<PersonRef> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
            for (final person in members)
              ChoiceChip(
                label: Text(person.displayName),
                selected: selected?.id == person.id,
                showCheckmark: false,
                selectedColor: colors.ink,
                backgroundColor: colors.surface,
                shape: const StadiumBorder(),
                side: BorderSide.none,
                labelStyle: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_13,
                  fontWeight: FontWeight.w500,
                  color: selected?.id == person.id
                      ? colors.textOnInk
                      : colors.text,
                ),
                onSelected: person.id == disabledId
                    ? null
                    : (_) => onSelected(person),
              ),
          ],
        ),
      ],
    );
  }
}
