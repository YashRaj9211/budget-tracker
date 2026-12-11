import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/app_settings_table.dart';

part 'app_settings_dao.g.dart';

@DriftAccessor(tables: [AppSettings])
class AppSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$AppSettingsDaoMixin {
  AppSettingsDao(super.attachedDatabase);

  Stream<String?> watchValue(String key) {
    final query = select(appSettings)..where((row) => row.key.equals(key));
    return query.watchSingleOrNull().map((row) => row?.value);
  }

  Future<String?> readValue(String key) async {
    final query = select(appSettings)..where((row) => row.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  Future<void> deleteValue(String key) =>
      (delete(appSettings)..where((row) => row.key.equals(key))).go();

  /// Removes every value whose key starts with [prefix].
  Future<void> deleteWithPrefix(String prefix) =>
      (delete(appSettings)..where((row) => row.key.like('$prefix%'))).go();

  Future<void> writeValue(String key, String value) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }
}
