import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/tables/sync_columns.dart';

/// Friend requests from `GET /friendships`. Receiver = the API's `userId`,
/// sender = `friendId`. A request sent offline has `id = local-<uuid>`, an
/// empty receiver ID and the typed identifier as receiver name.
@DataClassName('FriendshipRow')
class Friendships extends Table with SyncColumns {
  TextColumn get id => text()();

  TextColumn get receiverId => text()();

  TextColumn get senderId => text()();

  /// `PENDING` or `ACCEPTED`.
  TextColumn get status => text()();

  DateTimeColumn get createdAt => dateTime()();

  TextColumn get receiverName => text().withDefault(const Constant(''))();

  TextColumn get receiverUsername => text().withDefault(const Constant(''))();

  TextColumn get senderName => text().withDefault(const Constant(''))();

  TextColumn get senderUsername => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
