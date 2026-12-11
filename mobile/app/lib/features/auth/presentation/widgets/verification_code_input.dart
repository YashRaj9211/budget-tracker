import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

/// Six code boxes over one invisible text field, so typing, deleting,
/// pasting and SMS/e-mail code autofill all work like a normal field.
class VerificationCodeInput extends StatefulWidget {
  const VerificationCodeInput({
    super.key,
    required this.code,
    required this.onChanged,
    this.enabled = true,
  });

  /// The current code, from the BLoC.
  final String code;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<VerificationCodeInput> createState() => _VerificationCodeInputState();
}

class _VerificationCodeInputState extends State<VerificationCodeInput> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.code,
  );
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(VerificationCodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.code != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.code,
        selection: TextSelection.collapsed(offset: widget.code.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    return Semantics(
      label: context.l10n.verificationCodeLabel,
      textField: true,
      value: code,
      child: SizedBox(
        height: AppSize.height_52,
        child: Stack(
          children: [
            Row(
              children: [
                for (var index = 0; index < AuthValidator.codeLength; index++)
                  Expanded(
                    child: Center(
                      child: _CodeBox(
                        key: ValueKey(index),
                        digit: index < code.length ? code[index] : '',
                        isActive:
                            _focusNode.hasFocus &&
                            (index == code.length ||
                                (index == AuthValidator.codeLength - 1 &&
                                    code.length == AuthValidator.codeLength)),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  autofocus: true,
                  showCursor: false,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AuthValidator.codeLength),
                  ],
                  onChanged: widget.onChanged,
                  decoration: const InputDecoration.collapsed(hintText: null),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({super.key, required this.digit, required this.isActive});

  final String digit;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isFilled = digit.isNotEmpty;
    final isHighlighted = isFilled || isActive;
    return Container(
      width: AppSize.width_44,
      height: AppSize.height_52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isHighlighted ? colors.card : colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_18),
        border: Border.all(
          color: isHighlighted
              ? colors.fg
              : colors.fg.withValues(alpha: AppSize.opacity_10),
          width: AppSize.border_1,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: isFilled
                      ? colors.mint.withValues(alpha: AppSize.opacity_60)
                      : colors.mint,
                  spreadRadius: AppSize.border_2,
                ),
              ]
            : null,
      ),
      child: Text(
        digit,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_20,
          fontWeight: FontWeight.w700,
          color: colors.text,
          monospace: true,
        ),
      ),
    );
  }
}
