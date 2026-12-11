import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/error/failures.dart';

enum TransactionFormStatus { initial, editing, saving, saved, failure }

final class TransactionFormState extends Equatable {
  const TransactionFormState({
    this.status = TransactionFormStatus.initial,
    this.type = ExpenseType.personal,
    this.amountText = '',
    this.description = '',
    this.date,
    this.categoryId,
    this.includeInBudget = true,
    this.categories = const [],
    this.me,
    this.editingId,
    this.hasPickedCategory = false,
    this.methods = const [],
    this.account,
    this.failure,
  });

  final TransactionFormStatus status;
  final ExpenseType type;
  final String amountText;
  final String description;
  final CalendarDate? date;
  final String? categoryId;
  final bool includeInBudget;
  final List<CategoryEntity> categories;
  final PersonRef? me;

  /// Local ID of the record being edited.
  final String? editingId;

  /// The user chose a category, so typing no longer changes it.
  final bool hasPickedCategory;

  /// Payment methods on this phone, and the chosen one.
  final List<String> methods;
  final String? account;
  final Failure? failure;

  bool get isEditing => editingId != null;
  bool get isIncome => type == ExpenseType.income;

  TransactionFormState copyWith({
    TransactionFormStatus? status,
    ExpenseType? type,
    String? amountText,
    String? description,
    CalendarDate? date,
    String? categoryId,
    bool clearCategory = false,
    bool? includeInBudget,
    List<CategoryEntity>? categories,
    PersonRef? me,
    String? editingId,
    bool? hasPickedCategory,
    List<String>? methods,
    String? account,
    Failure? failure,
    bool clearFailure = false,
  }) => TransactionFormState(
    status: status ?? this.status,
    type: type ?? this.type,
    amountText: amountText ?? this.amountText,
    description: description ?? this.description,
    date: date ?? this.date,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
    includeInBudget: includeInBudget ?? this.includeInBudget,
    categories: List.unmodifiable(categories ?? this.categories),
    me: me ?? this.me,
    editingId: editingId ?? this.editingId,
    hasPickedCategory: hasPickedCategory ?? this.hasPickedCategory,
    methods: methods ?? this.methods,
    account: account ?? this.account,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    type,
    amountText,
    description,
    date,
    categoryId,
    includeInBudget,
    categories,
    me,
    editingId,
    hasPickedCategory,
    methods,
    account,
    failure,
  ];
}
