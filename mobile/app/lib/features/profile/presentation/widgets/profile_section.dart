import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// A muted label over its content.
class ProfileSection extends StatelessWidget {
  const ProfileSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSize.padding_24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSize.padding_16,
              bottom: AppSize.padding_8,
            ),
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: context.colors.textMuted,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// White card holding rows split by hairlines.
class ProfileRows extends StatelessWidget {
  const ProfileRows({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      isNested: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0)
              Divider(
                height: AppSize.height_1,
                thickness: AppSize.border_1,
                indent: AppSize.padding_16,
                endIndent: AppSize.padding_16,
                color: context.colors.fg.withValues(alpha: AppSize.opacity_6),
              ),
            row,
          ],
        ],
      ),
    );
  }
}

/// Label on the left, read-only value on the right.
class ProfileValueRow extends StatelessWidget {
  const ProfileValueRow({super.key, required this.label, this.value});

  final String label;

  /// Null shows a muted "Not provided".
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = this.value;
    return MergeSemantics(
      child: _RowFrame(
        children: [
          Text(
            label,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(width: AppSize.space_16),
          Expanded(
            child: Text(
              value ?? context.l10n.notProvided,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                color: value == null ? colors.textMuted : colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon and label that open something. [isDanger] draws it red, without the
/// chevron.
class ProfileActionRow extends StatelessWidget {
  const ProfileActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: _RowFrame(
          children: [
            Icon(
              icon,
              size: AppSize.icon_18,
              color: isDanger ? colors.danger : colors.textMuted,
            ),
            const SizedBox(width: AppSize.space_12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_14,
                  fontWeight: FontWeight.w500,
                  color: isDanger ? colors.danger : colors.text,
                ),
              ),
            ),
            if (!isDanger)
              Icon(
                LucideIcons.chevronRight,
                size: AppSize.icon_18,
                color: colors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}

class _RowFrame extends StatelessWidget {
  const _RowFrame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSize.height_52),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_16,
        vertical: AppSize.padding_12,
      ),
      child: Row(children: children),
    ),
  );
}
