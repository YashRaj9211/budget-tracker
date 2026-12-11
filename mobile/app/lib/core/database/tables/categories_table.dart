import 'package:drift/drift.dart';

/// Shared categories from `GET /categories` (server-owned, read-only).
@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get colorHex => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
