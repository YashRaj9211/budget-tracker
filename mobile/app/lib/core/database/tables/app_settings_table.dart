import 'package:drift/drift.dart';

/// Device preferences (theme, last split choice) as key/value pairs.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
