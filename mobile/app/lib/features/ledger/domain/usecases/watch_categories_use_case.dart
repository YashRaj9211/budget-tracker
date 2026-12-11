import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class WatchCategoriesUseCase {
  const WatchCategoriesUseCase(this._repository);

  final LedgerRepository _repository;

  Stream<List<CategoryEntity>> call() => _repository.watchCategories();
}
