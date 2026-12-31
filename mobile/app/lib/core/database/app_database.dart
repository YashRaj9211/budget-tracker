import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:flutter_app/core/database/daos/app_settings_dao.dart';
import 'package:flutter_app/core/database/daos/budgets_dao.dart';
import 'package:flutter_app/core/database/daos/categories_dao.dart';
import 'package:flutter_app/core/database/daos/expenses_dao.dart';
import 'package:flutter_app/core/database/daos/friends_dao.dart';
import 'package:flutter_app/core/database/daos/groups_dao.dart';
import 'package:flutter_app/core/database/daos/sync_queue_dao.dart';
import 'package:flutter_app/core/database/tables/app_settings_table.dart';
import 'package:flutter_app/core/database/tables/budgets_table.dart';
import 'package:flutter_app/core/database/tables/categories_table.dart';
import 'package:flutter_app/core/database/tables/expense_splits_table.dart';
import 'package:flutter_app/core/database/tables/expenses_table.dart';
import 'package:flutter_app/core/database/tables/friends_table.dart';
import 'package:flutter_app/core/database/tables/friendships_table.dart';
import 'package:flutter_app/core/database/tables/group_members_table.dart';
import 'package:flutter_app/core/database/tables/split_groups_table.dart';
import 'package:flutter_app/core/database/tables/sync_queue_table.dart';

part 'app_database.g.dart';

/// The local database. Each schema change bumps [schemaVersion] and adds an
/// `onUpgrade` step to [migration]; user data is never dropped.
@DriftDatabase(
  tables: [
    AppSettings,
    Categories,
    Expenses,
    ExpenseSplits,
    SplitGroups,
    GroupMembers,
    Friends,
    Friendships,
    Budgets,
    SyncQueue,
  ],
  daos: [
    AppSettingsDao,
    CategoriesDao,
    ExpensesDao,
    GroupsDao,
    FriendsDao,
    BudgetsDao,
    SyncQueueDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// The file is opened on the first query, so an open failure reaches the
  /// caller's stream or future instead of failing app start-up.
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            LazyDatabase(() async => driftDatabase(name: _databaseName)),
      );

  static const String _databaseName = 'divvit';

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(budgets, budgets.alertThreshold);
      }
      if (from < 3) {
        await migrator.addColumn(expenseSplits, expenseSplits.includeInBudget);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Prefix of settings that belong to the signed-in user (cleared with
  /// their data). Other settings, such as the theme, stay.
  static const String userSettingPrefix = 'user.';

  /// Removes everything that belongs to the signed-in user (on log out).
  /// Device settings such as the theme stay.
  Future<void> clearUserData() => transaction(() async {
    await appSettingsDao.deleteWithPrefix(userSettingPrefix);
    for (final table in <TableInfo<Table, Object?>>[
      syncQueue,
      expenseSplits,
      expenses,
      groupMembers,
      splitGroups,
      friendships,
      friends,
      budgets,
      categories,
    ]) {
      await delete(table).go();
    }
  });
}
