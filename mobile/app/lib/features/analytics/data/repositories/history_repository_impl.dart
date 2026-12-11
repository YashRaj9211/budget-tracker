import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/analytics/data/datasources/history_remote_data_source.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';
import 'package:flutter_app/features/analytics/domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this._remote);

  final HistoryRemoteDataSource _remote;

  @override
  Future<Result<HistoryEntity>> fetchHistory(int months) async {
    try {
      return Success(await _remote.fetchHistory(months));
    } on Object catch (error, stackTrace) {
      AppLogger.error('History load failed', error, stackTrace);
      return Failed(mapExceptionToFailure(error));
    }
  }
}
