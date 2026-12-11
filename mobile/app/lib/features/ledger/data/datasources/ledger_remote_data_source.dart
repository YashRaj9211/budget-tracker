import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/dio_exception_mapper.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/ledger/data/models/category_model.dart';
import 'package:flutter_app/features/ledger/data/models/expense_model.dart';
import 'package:flutter_app/features/ledger/data/models/group_model.dart';

abstract interface class LedgerRemoteDataSource {
  Future<List<ExpenseModel>> fetchExpenses();

  Future<SplitOverviewModel> fetchOverview();

  Future<List<CategoryModel>> fetchCategories();

  Future<ExpenseModel> createExpense(Map<String, Object?> body);

  Future<ExpenseModel> updateExpense(String id, Map<String, Object?> body);

  Future<void> deleteExpense(String id);

  Future<void> settleSplit(String splitId);

  Future<GroupModel> createGroup({
    required String name,
    required String? description,
    required List<String> memberIds,
  });

  Future<void> addGroupMember({
    required String groupId,
    required String userId,
  });

  Future<void> toggleSimplify(String groupId);

  Future<void> leaveGroup(String groupId);

  Future<void> deleteGroup(String groupId);
}

class LedgerRemoteDataSourceImpl implements LedgerRemoteDataSource {
  const LedgerRemoteDataSourceImpl(this._dio);

  static const String _name = 'name';
  static const String _description = 'description';
  static const String _simplifyDebts = 'simplifyDebts';
  static const String _memberIds = 'memberIds';

  final Dio _dio;

  @override
  Future<List<ExpenseModel>> fetchExpenses() => runApiCall(() async {
    final response = await _dio.get<Object?>(ApiEndpoints.expenses);
    return JsonReader.mapList(response.data)
        .map(ExpenseModel.fromJson)
        .toList();
  });

  @override
  Future<SplitOverviewModel> fetchOverview() => runApiCall(() async {
    final response = await _dio.get<Object?>(ApiEndpoints.splitOverview);
    return SplitOverviewModel.fromJson(JsonReader.map(response.data));
  });

  @override
  Future<List<CategoryModel>> fetchCategories() => runApiCall(() async {
    final response = await _dio.get<Object?>(ApiEndpoints.categories);
    return JsonReader.mapList(response.data)
        .map(CategoryModel.fromJson)
        .toList();
  });

  @override
  Future<ExpenseModel> createExpense(Map<String, Object?> body) =>
      runApiCall(() async {
        final response = await _dio.post<Object?>(
          ApiEndpoints.expenses,
          data: body,
        );
        return ExpenseModel.fromJson(JsonReader.map(response.data));
      });

  @override
  Future<ExpenseModel> updateExpense(String id, Map<String, Object?> body) =>
      runApiCall(() async {
        final response = await _dio.put<Object?>(
          ApiEndpoints.expense(id),
          data: body,
        );
        return ExpenseModel.fromJson(JsonReader.map(response.data));
      });

  @override
  Future<void> deleteExpense(String id) => runApiCall(() async {
    await _dio.delete<Object?>(ApiEndpoints.expense(id));
  });

  @override
  Future<void> settleSplit(String splitId) => runApiCall(() async {
    await _dio.put<Object?>(ApiEndpoints.settleSplit(splitId));
  });

  @override
  Future<GroupModel> createGroup({
    required String name,
    required String? description,
    required List<String> memberIds,
  }) => runApiCall(() async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.groups,
      data: {
        _name: name,
        _description: ?description,
        _simplifyDebts: true,
        _memberIds: memberIds,
      },
    );
    return GroupModel.fromJson(JsonReader.map(response.data));
  });

  @override
  Future<void> addGroupMember({
    required String groupId,
    required String userId,
  }) => runApiCall(() async {
    await _dio.post<Object?>(ApiEndpoints.groupMember(groupId, userId));
  });

  @override
  Future<void> toggleSimplify(String groupId) => runApiCall(() async {
    await _dio.put<Object?>(ApiEndpoints.toggleSimplify(groupId));
  });

  @override
  Future<void> leaveGroup(String groupId) => runApiCall(() async {
    await _dio.delete<Object?>(ApiEndpoints.leaveGroup(groupId));
  });

  @override
  Future<void> deleteGroup(String groupId) => runApiCall(() async {
    await _dio.delete<Object?>(ApiEndpoints.group(groupId));
  });
}
