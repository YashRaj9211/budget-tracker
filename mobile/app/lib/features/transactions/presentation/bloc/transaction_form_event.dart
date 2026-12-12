import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';

sealed class TransactionFormEvent extends Equatable {
  const TransactionFormEvent();

  @override
  List<Object?> get props => const [];
}

/// Opens the form for a new record, or for [editing].
final class OpenTransactionForm extends TransactionFormEvent {
  const OpenTransactionForm({
    required this.me,
    required this.today,
    this.editing,
    this.asSplit = false,
  });

  final PersonRef me;
  final CalendarDate today;
  final ExpenseEntity? editing;

  /// Start in split mode (opened from a group or the Split tab).
  final bool asSplit;

  @override
  List<Object?> get props => [me, today, editing, asSplit];
}

final class ChangeFormType extends TransactionFormEvent {
  const ChangeFormType(this.type);

  final ExpenseType type;

  @override
  List<Object?> get props => [type];
}

final class ChangeFormAmount extends TransactionFormEvent {
  const ChangeFormAmount(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class AppendFormOperator extends TransactionFormEvent {
  const AppendFormOperator(this.operator);

  final String operator;

  @override
  List<Object?> get props => [operator];
}

final class ChangeFormDescription extends TransactionFormEvent {
  const ChangeFormDescription(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class ChangeFormDate extends TransactionFormEvent {
  const ChangeFormDate(this.date);

  final CalendarDate date;

  @override
  List<Object?> get props => [date];
}

/// A null [categoryId] clears the category (income only).
final class SelectFormCategory extends TransactionFormEvent {
  const SelectFormCategory(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class ToggleFormBudget extends TransactionFormEvent {
  const ToggleFormBudget();
}

final class SubmitTransactionForm extends TransactionFormEvent {
  const SubmitTransactionForm();
}

final class SelectFormMethod extends TransactionFormEvent {
  const SelectFormMethod(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class AddFormMethod extends TransactionFormEvent {
  const AddFormMethod(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class DeleteFormMethod extends TransactionFormEvent {
  const DeleteFormMethod(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class AddFormCategory extends TransactionFormEvent {
  const AddFormCategory(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class DeleteFormCategory extends TransactionFormEvent {
  const DeleteFormCategory(this.categoryId);

  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}
