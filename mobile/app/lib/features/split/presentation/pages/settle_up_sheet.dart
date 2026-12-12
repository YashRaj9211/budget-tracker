import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_event.dart';
import 'package:flutter_app/features/split/presentation/widgets/group_action_status.dart';
import 'package:flutter_app/features/split/presentation/widgets/pill_select.dart';

/// `SettleUpModal.tsx`: records a payment made outside the app.
abstract final class SettleUpSheet {
  static Future<void> show(
    BuildContext context, {
    required List<PersonRef> members,
    PersonRef? from,
    PersonRef? to,
    int amountMinor = 0,
  }) async {
    final bloc = context.read<GroupDetailBloc>();
    final payment = await CommonBottomSheet.show<RecordPayment>(
      context,
      builder: (_) => _SettleView(
        members: members,
        from: from,
        to: to,
        amountMinor: amountMinor,
      ),
    );
    if (payment == null || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    await runGroupAction(
      context,
      bloc: bloc,
      event: payment,
      processingMessage: l10n.settleProcessingMessage,
      successMessage: l10n.settleSuccessMessage(
        MoneyFormat.amount(payment.amountMinor),
        payment.to.displayName,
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
    final members = widget.members;
    _from = widget.from ?? members.firstOrNull;
    _to =
        widget.to ??
        members.where((member) => member.id != _from?.id).firstOrNull;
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

  void _submit() {
    final from = _from;
    final to = _to;
    if (from == null || to == null) {
      return;
    }
    Navigator.of(context)
        .pop(RecordPayment(from: from, to: to, amountMinor: _amountMinor));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final recipients = [
      for (final member in widget.members)
        if (member.id != _from?.id) member,
    ];
    return CommonSheetLayout(
      title: l10n.recordSettlementTitle,
      titleIcon: LucideIcons.handshake,
      titleIconColor: colors.mintDeep,
      footer: Row(
        children: [
          Expanded(
            child: CommonButton(
              label: l10n.cancel,
              variant: CommonButtonVariant.surface,
              isUppercase: false,
              labelFontSize: AppSize.fontSize_14,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: AppSize.space_12),
          Expanded(
            child: CommonButton(
              label: l10n.recordPayment,
              variant: CommonButtonVariant.accent,
              isUppercase: false,
              labelFontSize: AppSize.fontSize_14,
              onPressed: _canSubmit ? _submit : null,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSize.padding_16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSize.radius_20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _Labelled(
                    label: l10n.settlePayer,
                    child: PillSelect(
                      value: _from?.id,
                      placeholder: l10n.splitSelectPerson,
                      options: [
                        for (final member in widget.members)
                          (member.id, member.displayName),
                      ],
                      onChanged: (id) => setState(() {
                        _from = widget.members.firstWhere((m) => m.id == id);
                        if (_to?.id == id) {
                          _to = null;
                        }
                      }),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.padding_8,
                    vertical: AppSize.padding_14,
                  ),
                  child: Icon(
                    LucideIcons.arrowRight,
                    size: AppSize.icon_16,
                    color: colors.textMuted,
                  ),
                ),
                Expanded(
                  child: _Labelled(
                    label: l10n.settleRecipient,
                    child: PillSelect(
                      value: _to?.id,
                      placeholder: l10n.splitSelectPerson,
                      options: [
                        for (final member in recipients)
                          (member.id, member.displayName),
                      ],
                      onChanged: (id) => setState(
                        () => _to = recipients.firstWhere((m) => m.id == id),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          _Labelled(
            label: l10n.settleEnterAmount,
            child: Container(
              height: AppSize.height_48,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_16,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSize.radius_full),
              ),
              child: Row(
                children: [
                  Text(
                    MoneyFormat.symbol,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      fontWeight: FontWeight.w600,
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: AppSize.space_8),
                  Expanded(
                    child: TextField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      onChanged: (_) => setState(() {}),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_16,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: '0.00',
                        hintStyle: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_16,
                          fontWeight: FontWeight.w600,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          _Labelled(
            label: l10n.settlePresets,
            child: Wrap(
              spacing: AppSize.space_8,
              runSpacing: AppSize.space_8,
              children: [
                for (final preset in _presets)
                  _PresetChip(
                    label: MoneyFormat.rounded(preset * Money.paisePerRupee),
                    isSelected: _amount.text.trim() == '$preset',
                    onTap: () => setState(() => _amount.text = '$preset'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSize.padding_6),
          child: Text(
            label,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              fontWeight: FontWeight.w500,
              color: context.colors.textMuted,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final width =
        (MediaQuery.sizeOf(context).width -
            AppSize.padding_20 * 2 -
            AppSize.space_8 * 2) /
        3;
    return SizedBox(
      width: width,
      child: Material(
        color: isSelected ? colors.ink : colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_14),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSize.radius_14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSize.padding_8),
            child: Center(
              child: Text(
                label,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? colors.textOnInk : colors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
