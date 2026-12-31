import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/get_intro_seen_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/get_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/keep_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/mark_intro_seen_use_case.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_state.dart';

/// The intro before sign-up. Only the budget amount is kept; the purchases
/// and the dinner are practice.
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    required this._getIntroSeenUseCase,
    required this._markIntroSeenUseCase,
    required this._getStarterAmountUseCase,
    required this._keepStarterAmountUseCase,
  }) : super(const OnboardingState()) {
    on<LoadOnboarding>(_onLoad);
    on<ShowNextStep>(_onNext);
    on<ShowPreviousStep>(_onPrevious);
    on<ReturnToBudgetStep>(_onReturnToBudget);
    on<ChangeStarterAmount>(_onChangeAmount);
    on<ConfirmStarterAmount>(_onConfirmAmount, transformer: droppable());
    on<TogglePurchase>(_onTogglePurchase);
    on<ToggleDinnerFriend>(_onToggleFriend);
    on<LeaveOnboarding>(_onLeave, transformer: droppable());
  }

  final GetIntroSeenUseCase _getIntroSeenUseCase;
  final MarkIntroSeenUseCase _markIntroSeenUseCase;
  final GetStarterAmountUseCase _getStarterAmountUseCase;
  final KeepStarterAmountUseCase _keepStarterAmountUseCase;

  Future<void> _onLoad(
    LoadOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    final isSeen = await _getIntroSeenUseCase();
    final amountMinor = await _getStarterAmountUseCase();
    emit(
      state.copyWith(
        status: OnboardingStatus.loaded,
        isIntroSeen: isSeen,
        amountMinor: amountMinor,
      ),
    );
  }

  void _onNext(ShowNextStep event, Emitter<OnboardingState> emit) {
    final next = state.step.index + 1;
    if (next < OnboardingStep.values.length) {
      emit(state.copyWith(step: OnboardingStep.values[next]));
    }
  }

  void _onPrevious(ShowPreviousStep event, Emitter<OnboardingState> emit) {
    final previous = state.step.index - 1;
    if (previous >= 0) {
      emit(state.copyWith(step: OnboardingStep.values[previous]));
    }
  }

  void _onReturnToBudget(
    ReturnToBudgetStep event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(step: OnboardingStep.budget));
  }

  void _onChangeAmount(
    ChangeStarterAmount event,
    Emitter<OnboardingState> emit,
  ) {
    final amount = event.amountMinor.clamp(0, StarterBudget.maxAmountMinor);
    emit(state.copyWith(amountMinor: amount));
  }

  Future<void> _onConfirmAmount(
    ConfirmStarterAmount event,
    Emitter<OnboardingState> emit,
  ) async {
    if (state.amountMinor <= 0) {
      return;
    }
    // A failed write only means the budget has to be set again after
    // sign-up, so it does not hold the intro up.
    await _keepStarterAmountUseCase(state.amountMinor);
    emit(state.copyWith(step: OnboardingStep.spend));
  }

  void _onTogglePurchase(TogglePurchase event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(purchases: _toggled(state.purchases, event.purchase)));
  }

  void _onToggleFriend(
    ToggleDinnerFriend event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(friends: _toggled(state.friends, event.friend)));
  }

  Future<void> _onLeave(
    LeaveOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    await _markIntroSeenUseCase();
  }

  static List<T> _toggled<T>(List<T> list, T item) => list.contains(item)
      ? list.where((other) => other != item).toList()
      : [...list, item];
}
