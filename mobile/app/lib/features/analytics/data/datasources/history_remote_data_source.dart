import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/dio_exception_mapper.dart';
import 'package:flutter_app/features/analytics/data/models/history_model.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';

abstract interface class HistoryRemoteDataSource {
  Future<HistoryEntity> fetchHistory(int months);
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  const HistoryRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<HistoryEntity> fetchHistory(int months) => runApiCall(() async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.analytics,
      queryParameters: {ApiEndpoints.monthsParam: months},
    );
    return HistoryModel.fromJson(response.data);
  });
}
