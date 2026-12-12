import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/friends/domain/usecases/accept_friend_request_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/refresh_friends_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/reject_friend_request_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/send_friend_request_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friend_requests_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friends_use_case.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_event.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_state.dart';

class FriendsBloc extends Bloc<FriendsEvent, FriendsState> {
  FriendsBloc({
    required this._watchFriendsUseCase,
    required this._watchFriendRequestsUseCase,
    required this._sendFriendRequestUseCase,
    required this._acceptFriendRequestUseCase,
    required this._rejectFriendRequestUseCase,
    required this._refreshFriendsUseCase,
  }) : super(const FriendsState()) {
    on<WatchFriends>(_onWatch, transformer: restartable());
    on<SelectFriendsTab>((event, emit) => emit(state.copyWith(tab: event.tab)));
    on<SendFriendRequest>(_onSend, transformer: droppable());
    on<AcceptFriendRequest>(_onAccept, transformer: droppable());
    on<RejectFriendRequest>(_onReject, transformer: droppable());
    on<RefreshFriendsList>(_onRefresh, transformer: droppable());
  }

  final WatchFriendsUseCase _watchFriendsUseCase;
  final WatchFriendRequestsUseCase _watchFriendRequestsUseCase;
  final SendFriendRequestUseCase _sendFriendRequestUseCase;
  final AcceptFriendRequestUseCase _acceptFriendRequestUseCase;
  final RejectFriendRequestUseCase _rejectFriendRequestUseCase;
  final RefreshFriendsUseCase _refreshFriendsUseCase;

  String _userId = '';

  Future<void> _onWatch(WatchFriends event, Emitter<FriendsState> emit) async {
    _userId = event.userId;
    emit(state.copyWith(status: FriendsStatus.loading));
    await emit.forEach(
      combineLatest2(
        _watchFriendsUseCase(),
        _watchFriendRequestsUseCase(event.userId),
      ),
      onData: (values) {
        final (friends, requests) = values;
        return state.copyWith(
          friends: friends,
          requests: requests,
          status: friends.isEmpty && requests.isEmpty
              ? FriendsStatus.empty
              : FriendsStatus.loaded,
        );
      },
    );
  }

  Future<void> _onSend(
    SendFriendRequest event,
    Emitter<FriendsState> emit,
  ) async {
    final identifier = event.identifier.trim();
    emit(state.copyWith(isSending: true, clearFailure: true));
    final result = await _sendFriendRequestUseCase(
      identifier: identifier,
      myUserId: _userId,
    );
    emit(
      result.fold(
        (failure) => state.copyWith(isSending: false, failure: failure),
        (_) => state.copyWith(
          isSending: false,
          action: FriendsAction.requestSent,
          actionName: identifier,
        ),
      ),
    );
  }

  Future<void> _onAccept(
    AcceptFriendRequest event,
    Emitter<FriendsState> emit,
  ) async {
    emit(state.copyWith(clearFailure: true));
    final result = await _acceptFriendRequestUseCase(event.request);
    emit(
      result.fold(
        (failure) => state.copyWith(failure: failure),
        (_) => state.copyWith(
          action: FriendsAction.accepted,
          actionName: event.request.person.firstName,
        ),
      ),
    );
  }

  Future<void> _onReject(
    RejectFriendRequest event,
    Emitter<FriendsState> emit,
  ) async {
    emit(state.copyWith(clearFailure: true));
    final result = await _rejectFriendRequestUseCase(event.request);
    emit(
      result.fold(
        (failure) => state.copyWith(failure: failure),
        (_) => state.copyWith(
          action: FriendsAction.rejected,
          actionName: event.request.person.firstName,
        ),
      ),
    );
  }

  Future<void> _onRefresh(
    RefreshFriendsList event,
    Emitter<FriendsState> emit,
  ) async {
    final result = await _refreshFriendsUseCase();
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (_) => emit(state.copyWith(clearFailure: true)),
    );
    if (!event.completer.isCompleted) {
      event.completer.complete();
    }
  }
}
