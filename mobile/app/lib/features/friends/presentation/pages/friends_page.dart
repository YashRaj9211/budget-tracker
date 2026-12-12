import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_avatar.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_error_view.dart';
import 'package:flutter_app/common_components/common_offline_banner.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_skeleton.dart';
import 'package:flutter_app/common_components/common_status_sheet.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_bloc.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_event.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_state.dart';

/// Friends tab (`pages/Friends.tsx`, with sent and received requests apart).
class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  @override
  void initState() {
    super.initState();
    context.read<FriendsBloc>().add(
      WatchFriends(context.read<AuthBloc>().state.user?.id ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) => const _FriendsView();
}

class _FriendsView extends StatelessWidget {
  const _FriendsView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: context.colors.text,
        onRefresh: () {
          final event = RefreshFriendsList();
          context.read<FriendsBloc>().add(event);
          return event.completer.future;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSize.padding_16,
            AppSize.padding_16,
            AppSize.padding_16,
            AppSize.padding_128,
          ),
          children: const [
            _Header(),
            _OfflineBanner(),
            SizedBox(height: AppSize.space_16),
            _AddFriendCard(),
            SizedBox(height: AppSize.space_12),
            _Tabs(),
            SizedBox(height: AppSize.space_12),
            _TabBody(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = context.select(
      (FriendsBloc bloc) => bloc.state.friends.length,
    );
    return Row(
      children: [
        Icon(
          LucideIcons.userCheck,
          size: AppSize.icon_20,
          color: colors.textMuted,
        ),
        const SizedBox(width: AppSize.space_8),
        Expanded(
          child: Text(
            context.l10n.friendsHub,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_20,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
        ),
        CommonChip(label: context.l10n.friendsCount(count)),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataSyncBloc, DataSyncState>(
      buildWhen: (previous, current) =>
          previous.isOffline != current.isOffline ||
          previous.pendingCount != current.pendingCount,
      builder: (context, sync) => Padding(
        padding: EdgeInsets.only(
          top: sync.isOffline || sync.pendingCount > 0 ? AppSize.padding_8 : 0,
        ),
        child: CommonOfflineBanner(
          isOffline: sync.isOffline,
          pendingCount: sync.pendingCount,
        ),
      ),
    );
  }
}

class _AddFriendCard extends StatefulWidget {
  const _AddFriendCard();

  @override
  State<_AddFriendCard> createState() => _AddFriendCardState();
}

class _AddFriendCardState extends State<_AddFriendCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    final l10n = context.l10n;
    final bloc = context.read<FriendsBloc>();
    final count = bloc.state.actionCount;
    // As on the web, the field clears as soon as the invite is sent.
    _controller.clear();
    final result = CommonStatusSheet.outcomeOf(
      bloc.stream,
      isSuccess: (state) =>
          state.actionCount > count &&
          state.action == FriendsAction.requestSent,
      errorOf: (state) => state.isSending ? null : state.failure?.message(l10n),
    );
    bloc.add(SendFriendRequest(text));
    unawaited(
      CommonStatusSheet.show(
        context,
        result: result,
        processingTitle: l10n.friendsSendingTitle,
        processingMessage: l10n.friendsSendingMessage(text),
        successTitle: l10n.friendsInviteSent,
        successMessage: l10n.friendRequestSentTo(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.userPlus,
                size: AppSize.icon_16,
                color: colors.textMuted,
              ),
              const SizedBox(width: AppSize.space_8),
              Text(
                l10n.addFriend,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_15,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CommonTextField(
                  label: l10n.friendIdentifierHint,
                  isLabelVisible: false,
                  textSize: AppSize.fontSize_14,
                  controller: _controller,
                  hintText: l10n.friendIdentifierHint,
                  prefixIcon: LucideIcons.mail,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(context),
                ),
              ),
              const SizedBox(width: AppSize.space_8),
              BlocBuilder<FriendsBloc, FriendsState>(
                buildWhen: (previous, current) =>
                    previous.isSending != current.isSending,
                builder: (context, state) => Semantics(
                  button: true,
                  label: l10n.sendInvite,
                  excludeSemantics: true,
                  child: Material(
                    color: colors.ink,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: state.isSending ? null : () => _submit(context),
                      child: SizedBox.square(
                        dimension: AppSize.height_48,
                        child: state.isSending
                            ? const Padding(
                                padding: EdgeInsets.all(AppSize.padding_14),
                                child: CircularProgressIndicator(
                                  strokeWidth: AppSize.border_2,
                                ),
                              )
                            : Icon(
                                LucideIcons.send,
                                size: AppSize.icon_16,
                                color: colors.textOnInk,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const _InlineError(),
        ],
      ),
    );
  }
}

/// `bg-danger-soft` box with a shield icon under the field.
class _InlineError extends StatelessWidget {
  const _InlineError();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final failure = context.select((FriendsBloc bloc) => bloc.state.failure);
    if (failure == null) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(top: AppSize.padding_12),
      padding: const EdgeInsets.all(AppSize.padding_12),
      decoration: BoxDecoration(
        color: colors.dangerSoft,
        borderRadius: BorderRadius.circular(AppSize.radius_16),
      ),
      child: Row(
        children: [
          Icon(
            LucideIcons.shieldAlert,
            size: AppSize.icon_16,
            color: colors.danger,
          ),
          const SizedBox(width: AppSize.space_6),
          Expanded(
            child: Text(
              failure.message(context.l10n),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_13,
                color: colors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<FriendsBloc, FriendsState>(
      buildWhen: (previous, current) =>
          previous.tab != current.tab ||
          previous.friends.length != current.friends.length ||
          previous.requests.length != current.requests.length,
      builder: (context, state) => CommonSegmentedTabs<FriendsTab>(
        selected: state.tab,
        tabs: [
          (FriendsTab.friends, l10n.friendsTabLabel(state.friends.length)),
          (FriendsTab.pending, l10n.pendingTabLabel(state.requests.length)),
        ],
        onChanged: (tab) =>
            context.read<FriendsBloc>().add(SelectFriendsTab(tab)),
      ),
    );
  }
}

class _TabBody extends StatelessWidget {
  const _TabBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<FriendsBloc, FriendsState>(
      builder: (context, state) {
        if (state.status == FriendsStatus.initial ||
            state.status == FriendsStatus.loading) {
          return const Column(
            children: [
              CommonSkeleton(
                height: AppSize.height_64,
                radius: AppSize.radius_20,
              ),
              SizedBox(height: AppSize.space_8),
              CommonSkeleton(
                height: AppSize.height_64,
                radius: AppSize.radius_20,
              ),
            ],
          );
        }
        if (state.status == FriendsStatus.failure) {
          return CommonErrorView(
            title: l10n.couldNotLoadFriends,
            message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
            onRetry: () =>
                context.read<FriendsBloc>().add(RefreshFriendsList()),
          );
        }
        return state.tab == FriendsTab.friends
            ? _FriendList(state: state)
            : _PendingList(state: state);
      },
    );
  }
}

class _FriendList extends StatelessWidget {
  const _FriendList({required this.state});

  final FriendsState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    if (state.friends.isEmpty) {
      return _Empty(title: l10n.noFriendsYet, message: l10n.noFriendsHint);
    }
    return CommonCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, friend) in state.friends.indexed)
            Container(
              key: ValueKey(friend.id),
              decoration: BoxDecoration(border: _divider(context, index)),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_20,
                vertical: AppSize.padding_12,
              ),
              child: Row(
                children: [
                  CommonAvatar(
                    initials: _twoLetters(friend.person.displayName),
                    background: colors.lavender,
                    foreground: colors.ink,
                  ),
                  const SizedBox(width: AppSize.space_12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          friend.person.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_14,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ),
                        ),
                        Text(
                          '@${friend.person.username}'
                          '${friend.tag.isEmpty ? '' : '#${friend.tag}'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_12,
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CommonChip(
                    label: l10n.friendActive,
                    variant: CommonChipVariant.positive,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingList extends StatelessWidget {
  const _PendingList({required this.state});

  final FriendsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state.requests.isEmpty) {
      return _Empty(title: l10n.noPendingRequests);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.received.isNotEmpty) ...[
          _SectionLabel(l10n.receivedRequests),
          _RequestCard(requests: state.received),
          const SizedBox(height: AppSize.space_16),
        ],
        if (state.sent.isNotEmpty) ...[
          _SectionLabel(l10n.sentRequests),
          _RequestCard(requests: state.sent),
        ],
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.requests});

  final List<FriendRequestEntity> requests;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<FriendsBloc>();
    return CommonCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, request) in requests.indexed)
            Container(
              key: ValueKey(request.id),
              decoration: BoxDecoration(border: _divider(context, index)),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_20,
                vertical: AppSize.padding_4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.person.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_14,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              LucideIcons.clock,
                              size: AppSize.icon_12,
                              color: colors.textMuted,
                            ),
                            const SizedBox(width: AppSize.space_4),
                            Text(
                              l10n.awaitingResponse,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_12,
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (request.isIncoming) ...[
                    _RoundAction(
                      icon: LucideIcons.check,
                      label: l10n.acceptRequest,
                      background: colors.mint,
                      foreground: colors.ink,
                      onTap: () => _accept(context, request),
                    ),
                    _RoundAction(
                      icon: LucideIcons.x,
                      label: l10n.rejectRequest,
                      foreground: colors.danger,
                      onTap: () => bloc.add(RejectFriendRequest(request)),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.onTap,
    this.background,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color? background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: AppSize.height_24,
        child: SizedBox.square(
          dimension: AppSize.height_48,
          child: Center(
            child: Container(
              width: AppSize.height_36,
              height: AppSize.height_36,
              decoration: BoxDecoration(
                color: background ?? context.colors.card,
                shape: BoxShape.circle,
                border: background == null
                    ? Border.all(
                        color: foreground.withValues(alpha: AppSize.opacity_40),
                      )
                    : null,
              ),
              child: Icon(icon, size: AppSize.icon_16, color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: AppSize.padding_4,
      bottom: AppSize.padding_8,
    ),
    child: Text(
      text,
      style: AppFontStyles.appFont(
        fontSize: AppSize.fontSize_12,
        fontWeight: FontWeight.w500,
        color: context.colors.textMuted,
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSize.padding_24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_20),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              fontWeight: FontWeight.w500,
              color: colors.textMuted,
            ),
          ),
          if (message case final text?) ...[
            const SizedBox(height: AppSize.space_4),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// `divide-y divide-fg/5`: a hairline above every row but the first.
Border? _divider(BuildContext context, int index) => index == 0
    ? null
    : Border(
        top: BorderSide(
          color: context.colors.fg.withValues(alpha: AppSize.opacity_3),
        ),
      );

/// `name.slice(0, 2).toUpperCase()`.
String _twoLetters(String name) {
  final trimmed = name.trim();
  return (trimmed.length <= 2 ? trimmed : trimmed.substring(0, 2))
      .toUpperCase();
}

void _accept(BuildContext context, FriendRequestEntity request) {
  final l10n = context.l10n;
  final bloc = context.read<FriendsBloc>();
  final count = bloc.state.actionCount;
  final name = request.person.displayName.isEmpty
      ? l10n.friendFallbackName
      : request.person.displayName;
  final result = CommonStatusSheet.outcomeOf(
    bloc.stream,
    isSuccess: (state) =>
        state.actionCount > count && state.action == FriendsAction.accepted,
    errorOf: (state) => state.failure?.message(l10n),
  );
  bloc.add(AcceptFriendRequest(request));
  unawaited(
    CommonStatusSheet.show(
      context,
      result: result,
      processingTitle: l10n.friendsConnectingTitle,
      processingMessage: l10n.friendsConnectingMessage(name),
      successTitle: l10n.friendsConnectedTitle,
      successMessage: l10n.friendsConnected(name),
    ),
  );
}
