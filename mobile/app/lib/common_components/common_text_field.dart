import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Labelled pill input (`Auth.tsx` fields): small muted label, surface fill,
/// optional leading icon and trailing widget, and an optional line below.
class CommonTextField extends StatelessWidget {
  const CommonTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.trailingLabel,
    this.prefixIcon,
    this.prefix,
    this.suffix,
    this.below,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.obscureText = false,
    this.isMonospace = false,
    this.enabled = true,
    this.inputFormatters,
    this.autofocus = false,
    this.isLabelVisible = true,
    this.textSize,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;

  /// Small text at the end of the label row, such as "(optional)".
  final String? trailingLabel;
  final IconData? prefixIcon;

  /// A custom leading widget; wins over [prefixIcon].
  final Widget? prefix;
  final Widget? suffix;

  /// Status or help line under the field.
  final Widget? below;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final bool isMonospace;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;

  /// False hides the label row; the label is still read by screen readers.
  final bool isLabelVisible;

  /// Overrides the 16 px input text (the web's Friends field is 14 px).
  final double? textSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_11,
      fontWeight: FontWeight.w500,
      color: colors.textMuted,
    );
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSize.radius_full),
      borderSide: BorderSide.none,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLabelVisible)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSize.padding_4,
              right: AppSize.padding_4,
              bottom: AppSize.padding_4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: labelStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailingLabel case final trailing?)
                  Text(
                    trailing,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_10,
                      color: colors.textMuted.withValues(
                        alpha: AppSize.opacity_70,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Semantics(
          label: isLabelVisible ? null : label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            autofocus: autofocus,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            obscureText: obscureText,
            enableSuggestions: !obscureText,
            autocorrect: false,
            enabled: enabled,
            style: AppFontStyles.appFont(
              fontSize: isMonospace
                  ? AppSize.fontSize_13
                  : textSize ?? AppSize.fontSize_16,
              color: colors.text,
              monospace: isMonospace,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: colors.surface,
              hintText: hintText,
              hintStyle: AppFontStyles.appFont(
                fontSize: isMonospace
                    ? AppSize.fontSize_13
                    : textSize ?? AppSize.fontSize_16,
                color: colors.textMuted.withValues(alpha: AppSize.opacity_60),
                monospace: isMonospace,
              ),
              constraints: const BoxConstraints(minHeight: AppSize.height_48),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_16,
                vertical: AppSize.padding_14,
              ),
              prefixIcon:
                  prefix ??
                  (prefixIcon == null
                      ? null
                      : Icon(
                          prefixIcon,
                          size: AppSize.icon_16,
                          color: colors.textMuted,
                        )),
              prefixIconConstraints: const BoxConstraints(
                minWidth: AppSize.width_44,
                minHeight: AppSize.height_48,
              ),
              suffixIcon: suffix,
              border: pill,
              enabledBorder: pill,
              disabledBorder: pill,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSize.radius_full),
                borderSide: BorderSide(
                  color: colors.mint,
                  width: AppSize.border_2,
                ),
              ),
            ),
          ),
        ),
        if (below case final belowWidget?)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSize.padding_12,
              top: AppSize.padding_4,
            ),
            child: belowWidget,
          ),
      ],
    );
  }
}
