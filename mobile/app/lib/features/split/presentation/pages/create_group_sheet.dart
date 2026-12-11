import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friends_use_case.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_event.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_state.dart';
import 'package:flutter_app/injection_container.dart';

/// `AddGroupModal.tsx`: name, description and friends to add.
abstract final class CreateGroupSheet {
  static Future<void> show(BuildContext context) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      return Future.value();
    }
    final bloc = context.read<SplitBloc>();
    final me = PersonRef(id: user.id, name: user.name, username: user.username);
    return CommonBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _CreateGroupView(me: me),
      ),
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
  bool _showError = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit(List<FriendEntity> friends) {
    if (_name.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    context.read<SplitBloc>().add(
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
    return BlocListener<SplitBloc, SplitState>(
      listenWhen: (previous, current) =>
          previous.createdCount != current.createdCount,
      listener: (context, state) => Navigator.of(context).pop(),
      child: StreamBuilder<List<FriendEntity>>(
        stream: sl<WatchFriendsUseCase>()(),
        builder: (context, snapshot) {
          final friends = snapshot.data ?? const <FriendEntity>[];
          return CommonSheetLayout(
            title: l10n.createGroupTitle,
            footer: BlocBuilder<SplitBloc, SplitState>(
              buildWhen: (previous, current) =>
                  previous.isCreating != current.isCreating,
              builder: (context, state) => CommonButton(
                label: l10n.createGroupButton,
                isUppercase: false,
                isLoading: state.isCreating,
                onPressed: () => _submit(friends),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CommonTextField(
                  label: l10n.groupNameLabel,
                  controller: _name,
                  hintText: l10n.groupNameHint,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) {
                    if (_showError) {
                      setState(() => _showError = false);
                    }
                  },
                  below: _showError
                      ? Padding(
                          padding: const EdgeInsets.only(
                            top: AppSize.padding_4,
                          ),
                          child: Text(
                            l10n.groupNameRequired,
                            style: AppFontStyles.appFont(
                              fontSize: AppSize.fontSize_12,
                              color: colors.danger,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: AppSize.space_16),
                CommonTextField(
                  label: l10n.groupDescriptionLabel,
                  trailingLabel: l10n.optionalSuffix,
                  controller: _description,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSize.space_16),
                Text(
                  l10n.groupAddFriends,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_11,
                    fontWeight: FontWeight.w500,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSize.space_8),
                if (friends.isEmpty)
                  Text(
                    l10n.groupNoFriends,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  )
                else
                  Wrap(
                    spacing: AppSize.space_8,
                    runSpacing: AppSize.space_8,
                    children: [
                      for (final friend in friends)
                        FilterChip(
                          label: Text(friend.person.displayName),
                          selected: _selected.contains(friend.id),
                          showCheckmark: false,
                          selectedColor: colors.ink,
                          backgroundColor: colors.surface,
                          labelStyle: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_13,
                            fontWeight: FontWeight.w500,
                            color: _selected.contains(friend.id)
                                ? colors.textOnInk
                                : colors.text,
                          ),
                          shape: const StadiumBorder(),
                          side: BorderSide.none,
                          onSelected: (on) => setState(() {
                            if (on) {
                              _selected.add(friend.id);
                            } else {
                              _selected.remove(friend.id);
                            }
                          }),
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
