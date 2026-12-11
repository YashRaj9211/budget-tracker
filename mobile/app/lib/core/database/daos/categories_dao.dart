import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/categories_table.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.attachedDatabase);

  Stream<List<CategoryRow>> watchAll() => (select(
    categories,
  )..orderBy([(row) => OrderingTerm.asc(row.name)])).watch();

  Future<void> replaceAll(List<CategoriesCompanion> rows) =>
      transaction(() async {
        await delete(categories).go();
        await batch((batch) => batch.insertAll(categories, rows));
      });
}
