import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';

abstract interface class HistoryRepository {
  /// [months] is 1 to 12.
  Future<Result<HistoryEntity>> fetchHistory(int months);
}
