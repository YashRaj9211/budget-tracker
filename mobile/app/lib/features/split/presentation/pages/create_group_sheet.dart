import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_status_sheet.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friends_use_case.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_event.dart';
import 'package:flutter_app/features/split/presentation/widgets/friend_pick_row.dart';
import 'package:flutter_app/injection_container.dart';

/// `AddGroupModal.tsx`: name, description and friends to add.
abstract final class CreateGroupSheet {
  static Future<void> show(BuildContext context) async {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      return;
    }
    final bloc = context.read<SplitBloc>();
    final me = PersonRef(id: user.id, name: user.name, username: user.username);
    // Like the web, the form closes first and the status sheet follows.
    final request = await CommonBottomSheet.show<CreateGroup>(
      context,
      builder: (_) => _CreateGroupView(me: me),
    );
    if (request == null || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    final count = bloc.state.createdCount;
    final result = CommonStatusSheet.outcomeOf(
      bloc.stream,
      isSuccess: (state) => state.createdCount > count,
      errorOf: (state) =>
          state.isCreating ? null : state.failure?.message(l10n),
    );
    bloc.add(request);
    await CommonStatusSheet.show(
      context,
      result: result,
      processingMessage: l10n.groupCreatingMessage(request.name),
      successMessage: l10n.groupCreatedMessage(request.name),
    );
  }
}

class _CreateGroupView extends StatefulWidget {
  const _CreateGroupView({required this.me});

  final PersonRef me;

  @override
  State<_CreateGroupView> createState() => _CreateGroupViewState();
}

class _CreateGroupViewState extends State<_CreateGroupView> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final Set<String> _selected = {};

  /// Visual only, as on the web: the colour is not sent to the server.
  _GroupColor _color = _GroupColor.lavender;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit(List<FriendEntity> friends) {
    if (_name.text.trim().isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      CreateGroup(
        name: _name.text.trim(),
        description: _description.text.trim(),
        me: widget.me,
        members: [
          for (final friend in friends)
            if (_selected.contains(friend.id)) friend.person,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return StreamBuilder<List<FriendEntity>>(
      stream: sl<WatchFriendsUseCase>()(),
      builder: (context, snapshot) {
        final friends = snapshot.data ?? const <FriendEntity>[];
        return CommonSheetLayout(
          title: l10n.createGroupTitle,
          titleIcon: LucideIcons.users,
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
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _name,
                  builder: (context, value, child) => CommonButton(
                    label: l10n.createGroupButton,
                    isUppercase: false,
                    labelFontSize: AppSize.fontSize_14,
                    onPressed: value.text.trim().isEmpty
                        ? null
                        : () => _submit(friends),
                  ),
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CommonTextField(
                label: l10n.groupNameLabel,
                controller: _name,
                hintText: l10n.groupNameHint,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSize.space_16),
              CommonTextField(
                label: l10n.groupDescriptionLabel,
                trailingLabel: l10n.optionalSuffix,
                controller: _description,
                hintText: l10n.groupDescriptionHint,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSize.space_16),
              _ColorThemePicker(
                selected: _color,
                onSelect: (color) => setState(() => _color = color),
              ),
              const SizedBox(height: AppSize.space_16),
              Text(
                l10n.groupMembersCount(_selected.length + 1),
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: AppSize.space_6),
              _CreatorRow(initial: widget.me.initials),
              const SizedBox(height: AppSize.space_8),
              if (friends.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSize.padding_12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSize.radius_16),
                  ),
                  child: Text(
                    l10n.groupNoFriends,
                    textAlign: TextAlign.center,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: AppSize.height_160,
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final friend in friends)
                        FriendPickRow(
                          key: ValueKey(friend.id),
                          person: friend.person,
                          isSelected: _selected.contains(friend.id),
                          onTap: () => setState(() {
                            if (!_selected.remove(friend.id)) {
                              _selected.add(friend.id);
                            }
                          }),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// "You (Creator) - Always included".
class _CreatorRow extends StatelessWidget {
  const _CreatorRow({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_16),
      ),
      child: Row(
        children: [
          Container(
            width: AppSize.width_32,
            height: AppSize.height_32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.mint,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial.isEmpty ? '?' : initial.substring(0, 1),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: colors.fg,
              ),
            ),
          ),
          const SizedBox(width: AppSize.space_10),
          Expanded(
            child: Text(
              l10n.creatorYou,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSize.padding_8,
              vertical: AppSize.padding_2,
            ),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppSize.radius_full),
            ),
            child: Text(
              l10n.alwaysIncluded,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_11,
                color: colors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _GroupColor { mint, lavender, pink, blue, yellow }

/// "Color theme" row of five swatches; the chosen one gets a ring and a check.
class _ColorThemePicker extends StatelessWidget {
  const _ColorThemePicker({required this.selected, required this.onSelect});

  final _GroupColor selected;
  final ValueChanged<_GroupColor> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              LucideIcons.palette,
              size: AppSize.icon_14,
              color: colors.textMuted,
            ),
            const SizedBox(width: AppSize.space_6),
            Text(
              l10n.groupColorTheme,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: colors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSize.space_6),
        Wrap(
          spacing: AppSize.space_10,
          children: [
            for (final option in _GroupColor.values)
              _Swatch(
                color: option,
                isSelected: option == selected,
                onTap: () => onSelect(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final _GroupColor color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final (fill, foreground, label) = switch (color) {
      _GroupColor.mint => (
        colors.mint,
        AppColors.textOnAccent,
        l10n.groupColorMint,
      ),
      _GroupColor.lavender => (
        colors.lavender,
        AppColors.textOnAccent,
        l10n.groupColorLavender,
      ),
      _GroupColor.pink => (
        AppColors.rose200,
        AppColors.rose900,
        l10n.groupColorPink,
      ),
      _GroupColor.blue => (
        AppColors.sky200,
        AppColors.sky900,
        l10n.groupColorBlue,
      ),
      _GroupColor.yellow => (
        AppColors.amber200,
        AppColors.amber900,
        l10n.groupColorYellow,
      ),
    };
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: isSelected ? AppSize.selectedSwatchScale : 1,
          duration: AppDurations.fast,
          child: AnimatedOpacity(
            opacity: isSelected ? 1 : AppSize.opacity_70,
            duration: AppDurations.fast,
            // ring-2 ring-fg ring-offset-2: a 2 px gap in the sheet colour,
            // then a 2 px ring.
            child: Container(
              padding: const EdgeInsets.all(AppSize.border_2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colors.fg : AppColors.transparent,
                  width: AppSize.border_2,
                ),
              ),
              child: Container(
                width: AppSize.width_36,
                height: AppSize.height_36,
                decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                child: isSelected
                    ? Icon(
                        LucideIcons.check,
                        size: AppSize.icon_16,
                        color: foreground,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
