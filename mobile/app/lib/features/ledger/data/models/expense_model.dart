import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/expenses_dao.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/ledger/data/models/person_model.dart';

class ExpenseSplitModel {
  const ExpenseSplitModel({
    required this.id,
    required this.user,
    required this.amountMinor,
    required this.splitType,
    required this.isPaid,
    required this.includeInBudget,
    this.percentageBasisPoints,
  });

  factory ExpenseSplitModel.fromJson(Map<String, dynamic> json) {
    final userId = JsonReader.id(json[_userId]);
    return ExpenseSplitModel(
      id: JsonReader.id(json[_id]),
      user: PersonModel.fromJson(JsonReader.optionalMap(json[_user]), userId),
      amountMinor: JsonReader.paise(json[_amount]),
      splitType: JsonReader.string(json[_splitType]),
      isPaid: JsonReader.boolean(json[_isPaid]),
      includeInBudget: JsonReader.boolean(
        json[_includeInBudget],
        fallback: true,
      ),
      percentageBasisPoints: JsonReader.optionalPaise(json[_percentage]),
    );
  }

  static const String _id = 'id';
  static const String _userId = 'userId';
  static const String _user = 'user';
  static const String _amount = 'amount';
  static const String _splitType = 'splitType';
  static const String _isPaid = 'isPaid';
  static const String _includeInBudget = 'includeInBudget';
  static const String _percentage = 'percentage';

  final String id;
  final PersonModel user;
  final int amountMinor;
  final String splitType;
  final bool isPaid;
  final bool includeInBudget;
  final int? percentageBasisPoints;

  ExpenseSplitsCompanion toCompanion(String expenseId) =>
      ExpenseSplitsCompanion.insert(
        id: id,
        expenseId: expenseId,
        userId: user.id,
        userName: Value(user.name),
        username: Value(user.username),
        amountMinor: amountMinor,
        splitType: splitType,
        percentageBasisPoints: Value(percentageBasisPoints),
        isPaid: isPaid,
        includeInBudget: Value(includeInBudget),
      );
}

/// An expense as the server sends it.
class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.description,
    required this.note,
    required this.type,
    required this.isSettlement,
    required this.includeInBudget,
    required this.expenseDate,
    required this.createdAt,
    required this.updatedAt,
    required this.payer,
    required this.categoryId,
    required this.groupId,
    required this.splits,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    final payerId = JsonReader.id(json[_userId]);
    final splits = JsonReader.mapList(json[_splits])
        .map(ExpenseSplitModel.fromJson)
        .toList();
    var payer = PersonModel.fromJson(
      JsonReader.optionalMap(json[_user]),
      payerId,
    );
    if (payer.name.isEmpty) {
      for (final split in splits) {
        if (split.user.id == payerId) {
          payer = split.user;
        }
      }
    }
    return ExpenseModel(
      id: JsonReader.id(json[_id]),
      amountMinor: JsonReader.paise(json[_amount]),
      currency:
          JsonReader.optionalString(json[_currency]) ?? Money.defaultCurrency,
      description: JsonReader.string(json[_description]),
      note: JsonReader.optionalString(json[_note]),
      type: JsonReader.string(json[_type]),
      isSettlement: JsonReader.boolean(json[_isSettlement]),
      includeInBudget: JsonReader.boolean(
        json[_includeInBudget],
        fallback: true,
      ),
      expenseDate: CalendarDate.fromUtc(JsonReader.dateTime(json[_expenseDate]))
          .utcMidnight,
      createdAt: JsonReader.dateTime(json[_createdAt]),
      updatedAt: JsonReader.dateTime(json[_updatedAt]),
      payer: payer,
      categoryId: JsonReader.optionalString(json[_categoryId]),
      groupId: JsonReader.optionalString(json[_groupId]),
      splits: splits,
    );
  }

  static const String _id = 'id';
  static const String _amount = 'amount';
  static const String _currency = 'currency';
  static const String _description = 'description';
  static const String _note = 'note';
  static const String _type = 'type';
  static const String _isSettlement = 'isSettlement';
  static const String _includeInBudget = 'includeInBudget';
  static const String _expenseDate = 'expenseDate';
  static const String _createdAt = 'createdAt';
  static const String _updatedAt = 'updatedAt';
  static const String _userId = 'userId';
  static const String _user = 'user';
  static const String _categoryId = 'categoryId';
  static const String _groupId = 'groupId';
  static const String _splits = 'splits';

  final String id;
  final int amountMinor;
  final String currency;
  final String description;
  final String? note;
  final String type;
  final bool isSettlement;
  final bool includeInBudget;
  final DateTime expenseDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PersonModel payer;
  final String? categoryId;

  /// Server group ID.
  final String? groupId;
  final List<ExpenseSplitModel> splits;

  /// Drift rows; [localGroupId] is this expense's group as stored locally.
  ExpenseRecord toRecord({required String? localGroupId}) => ExpenseRecord(
    expense: ExpensesCompanion.insert(
      id: id,
      serverId: Value(id),
      amountMinor: amountMinor,
      currencyCode: currency,
      description: description,
      note: Value(note),
      type: type,
      isSettlement: isSettlement,
      includeInBudget: includeInBudget,
      expenseDate: expenseDate,
      createdAt: createdAt,
      updatedAt: updatedAt,
      payerUserId: payer.id,
      payerName: Value(payer.name),
      payerUsername: Value(payer.username),
      categoryId: Value(categoryId),
      groupId: Value(localGroupId),
    ),
    splits: [for (final split in splits) split.toCompanion(id)],
  );
}
