import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';
import 'package:flutter_app/features/analytics/domain/repositories/history_repository.dart';

class GetHistoryUseCase {
  const GetHistoryUseCase(this._repository);

  final HistoryRepository _repository;

  Future<Result<HistoryEntity>> call(int months) =>
      _repository.fetchHistory(months);
}
