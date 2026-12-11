import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/dio_exception_mapper.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/budget/data/models/budget_model.dart';

abstract interface class BudgetRemoteDataSource {
  Future<List<BudgetModel>> fetchBudgets();

  /// Upserts by the client ID, so repeating it is safe.
  Future<BudgetModel> saveBudget(BudgetModel budget);

  Future<void> deleteBudget(String id);
}

class BudgetRemoteDataSourceImpl implements BudgetRemoteDataSource {
  const BudgetRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<BudgetModel>> fetchBudgets() => runApiCall(() async {
    final response = await _dio.get<Object?>(ApiEndpoints.budgets);
    return JsonReader.mapList(response.data).map(BudgetModel.fromJson).toList();
  });

  @override
  Future<BudgetModel> saveBudget(BudgetModel budget) => runApiCall(() async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.budgets,
      data: budget.toRequestJson(),
    );
    return BudgetModel.fromJson(JsonReader.map(response.data));
  });

  @override
  Future<void> deleteBudget(String id) => runApiCall(() async {
    await _dio.delete<Object?>(ApiEndpoints.budget(id));
  });
}
