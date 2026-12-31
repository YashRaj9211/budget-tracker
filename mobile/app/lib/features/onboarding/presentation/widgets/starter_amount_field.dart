import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';

/// The big amount on the stage. It can be typed; the slider and the coin
/// stack change it too.
class StarterAmountField extends StatefulWidget {
  const StarterAmountField({
    super.key,
    required this.amountMinor,
    required this.onChanged,
  });

  final int amountMinor;
  final ValueChanged<int> onChanged;

  @override
  State<StarterAmountField> createState() => _StarterAmountFieldState();
}

class _StarterAmountFieldState extends State<StarterAmountField> {
  late final TextEditingController _controller = TextEditingController(
    text: MoneyFormat.rounded(widget.amountMinor),
  );

  @override
  void didUpdateWidget(StarterAmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = MoneyFormat.rounded(widget.amountMinor);
    if (text != _controller.text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_40,
      fontWeight: FontWeight.w500,
      color: AppColors.textOnAccent,
      height: AppSize.lineHeight_tight,
      tracking: AppSize.tracking_tight,
    );
    return Semantics(
      label: context.l10n.introAmountLabel,
      child: IntrinsicWidth(
        child: TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: const [_RupeeFormatter()],
          cursorColor: AppColors.textOnAccent,
          style: style,
          decoration: const InputDecoration(
            isDense: true,
            filled: false,
            contentPadding: EdgeInsets.only(bottom: AppSize.padding_2),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: AppColors.underlineOnAccent,
                width: AppSize.border_2,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: AppColors.textOnAccent,
                width: AppSize.border_2,
              ),
            ),
          ),
          onChanged: (text) => widget.onChanged(_RupeeFormatter.parse(text)),
        ),
      ),
    );
  }
}

/// Keeps `₹1,23,456` grouped while typing.
class _RupeeFormatter extends TextInputFormatter {
  const _RupeeFormatter();

  static final RegExp _notDigit = RegExp(r'\D');
  static const int _maxDigits = 9;

  /// Paise, at most the largest starter budget.
  static int parse(String text) {
    final digits = text.replaceAll(_notDigit, '');
    if (digits.isEmpty) {
      return 0;
    }
    if (digits.length > _maxDigits) {
      return StarterBudget.maxAmountMinor;
    }
    final amount = int.parse(digits) * Money.paisePerRupee;
    return amount > StarterBudget.maxAmountMinor
        ? StarterBudget.maxAmountMinor
        : amount;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = MoneyFormat.rounded(parse(newValue.text));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
