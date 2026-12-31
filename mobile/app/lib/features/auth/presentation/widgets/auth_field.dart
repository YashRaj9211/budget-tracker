import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// The one or two big fields of an auth page (`auth/fields.tsx`). Larger and
/// plainer than `CommonTextField`, which is for dense in-app forms.
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.isLabelVisible = true,
    this.hintText,
    this.prefixText,
    this.actionLabel,
    this.onAction,
    this.focusNode,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.done,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Off when the page title already asks the question. Screen readers still
  /// get the label.
  final bool isLabelVisible;
  final String? hintText;
  final String? prefixText;

  /// Text button at the end, such as Show or Hide.
  final String? actionLabel;
  final VoidCallback? onAction;
  final FocusNode? focusNode;
  final VoidCallback? onSubmitted;
  final bool autofocus;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;

  static const double _padding = AppSize.padding_16;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final actionLabel = this.actionLabel;
    final prefixText = this.prefixText;
    final textStyle = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_17,
      color: colors.text,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSize.radius_18),
      borderSide: BorderSide(color: color, width: AppSize.border_2),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLabelVisible) ...[
          ExcludeSemantics(
            child: Text(
              label,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                color: colors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: AppSize.space_6),
        ],
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            enabled: enabled,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            autocorrect: false,
            inputFormatters: inputFormatters,
            cursorColor: colors.fg,
            style: textStyle,
            onChanged: onChanged,
            onSubmitted: onSubmitted == null
                ? null
                : (_) => onSubmitted?.call(),
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.surface,
              hintText: hintText,
              hintStyle: textStyle.copyWith(
                color: colors.textMuted.withValues(alpha: AppSize.opacity_60),
              ),
              contentPadding: const EdgeInsets.all(_padding),
              prefixIconConstraints: const BoxConstraints(),
              prefixIcon: prefixText == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: _padding),
                      child: Text(
                        prefixText,
                        style: textStyle.copyWith(color: colors.textMuted),
                      ),
                    ),
              suffixIcon: actionLabel == null
                  ? null
                  : TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.text,
                        minimumSize: const Size.square(AppSize.height_48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: _padding,
                        ),
                      ),
                      child: Text(
                        actionLabel,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_14,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                    ),
              border: border(colors.surface),
              enabledBorder: border(colors.surface),
              disabledBorder: border(colors.surface),
              focusedBorder: border(colors.fg),
            ),
          ),
        ),
      ],
    );
  }
}
