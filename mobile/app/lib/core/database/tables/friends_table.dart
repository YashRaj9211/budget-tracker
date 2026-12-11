import 'package:drift/drift.dart';

/// Accepted friends from `GET /friends`.
@DataClassName('FriendRow')
class Friends extends Table {
  TextColumn get userId => text()();

  TextColumn get name => text()();

  TextColumn get username => text()();

  TextColumn get tag => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}
