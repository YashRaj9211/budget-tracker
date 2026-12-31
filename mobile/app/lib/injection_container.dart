import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/data/labels_remote_data_source.dart';
import 'package:flutter_app/core/sync/label_sync.dart';
import 'package:flutter_app/features/analytics/data/datasources/history_remote_data_source.dart';
import 'package:flutter_app/features/analytics/data/repositories/history_repository_impl.dart';
import 'package:flutter_app/features/analytics/domain/repositories/history_repository.dart';
import 'package:flutter_app/features/analytics/domain/usecases/get_history_use_case.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/history_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_bloc.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_bloc.dart';
import 'package:flutter_app/features/home/domain/usecases/refresh_home_use_case.dart';
import 'package:flutter_app/features/home/domain/usecases/watch_home_data_use_case.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_state.dart';
import 'package:flutter_app/features/split/domain/usecases/watch_split_data_use_case.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_form_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_bloc.dart';
import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/app_settings_dao.dart';
import 'package:flutter_app/core/network/dio_client.dart';
import 'package:flutter_app/core/network/live_updates_client.dart';
import 'package:flutter_app/core/network/network_info.dart';
import 'package:flutter_app/core/network/session_storage.dart';
import 'package:flutter_app/core/sync/data_refresher.dart';
import 'package:flutter_app/core/sync/sync_lock.dart';
import 'package:flutter_app/core/sync/sync_service.dart';
import 'package:flutter_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:flutter_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/usecases/check_username_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/get_current_session_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/log_in_with_password_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/log_out_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/request_login_code_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/request_signup_code_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/verify_login_code_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/watch_session_use_case.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:flutter_app/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:flutter_app/features/budget/data/datasources/budget_remote_data_source.dart';
import 'package:flutter_app/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:flutter_app/features/budget/data/sync/budget_sync_handler.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:flutter_app/features/budget/domain/usecases/delete_budget_use_case.dart';
import 'package:flutter_app/features/budget/domain/usecases/discard_budget_change_use_case.dart';
import 'package:flutter_app/features/budget/domain/usecases/refresh_budgets_use_case.dart';
import 'package:flutter_app/features/budget/domain/usecases/save_budget_use_case.dart';
import 'package:flutter_app/features/budget/domain/usecases/watch_budgets_use_case.dart';
import 'package:flutter_app/features/data_sync/data/repositories/data_sync_repository_impl.dart';
import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/start_data_sync_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/stop_data_sync_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/watch_data_sync_status_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/watch_live_notices_use_case.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/friends/data/datasources/friends_local_data_source.dart';
import 'package:flutter_app/features/friends/data/datasources/friends_remote_data_source.dart';
import 'package:flutter_app/features/friends/data/repositories/friends_repository_impl.dart';
import 'package:flutter_app/features/friends/data/sync/friends_sync_handler.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';
import 'package:flutter_app/features/friends/domain/usecases/accept_friend_request_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/discard_friend_request_change_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/refresh_friends_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/reject_friend_request_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/send_friend_request_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friend_requests_use_case.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friends_use_case.dart';
import 'package:flutter_app/features/ledger/data/datasources/ledger_local_data_source.dart';
import 'package:flutter_app/features/ledger/data/datasources/ledger_remote_data_source.dart';
import 'package:flutter_app/features/ledger/data/repositories/ledger_repository_impl.dart';
import 'package:flutter_app/features/ledger/data/sync/ledger_sync_handler.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';
import 'package:flutter_app/features/ledger/domain/usecases/add_group_member_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/create_group_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_group_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/discard_expense_change_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/discard_group_change_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/keep_my_expense_change_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/leave_group_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/record_settlement_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/refresh_ledger_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/save_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/set_simplify_debts_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/set_share_in_budget_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/settle_share_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_categories_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_expenses_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_groups_use_case.dart';
import 'package:flutter_app/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:flutter_app/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/clear_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/get_intro_seen_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/get_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/keep_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/mark_intro_seen_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/save_starter_budget_use_case.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:flutter_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:flutter_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:flutter_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_app/features/settings/domain/usecases/save_theme_preference_use_case.dart';
import 'package:flutter_app/features/settings/domain/usecases/watch_theme_preference_use_case.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_bloc.dart';

final GetIt sl = GetIt.instance;

/// Dio without auth: token refresh and the one repeat after it.
const String plainDioName = 'plainDio';

/// Names of the [DataRefresher]s (one per data area).
const String ledgerRefresherName = 'ledgerRefresher';
const String budgetRefresherName = 'budgetRefresher';
const String friendsRefresherName = 'friendsRefresher';

/// Registers everything, in dependency order.
Future<void> init() async {
  _registerExternal();
  _registerCore();
  _registerDataSources();
  _registerRepositories();
  _registerUseCases();
  _registerBlocs();
}

void _registerExternal() {
  sl
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<Connectivity>(Connectivity.new)
    ..registerLazySingleton<AppDatabase>(AppDatabase.new);
}

void _registerCore() {
  sl
    ..registerLazySingleton<SessionStorage>(() => SessionStorage(sl()))
    ..registerLazySingleton<Dio>(createPlainDio, instanceName: plainDioName)
    ..registerLazySingleton<Dio>(
      () => createApiDio(
        sessionStorage: sl(),
        plainDio: sl(instanceName: plainDioName),
      ),
    )
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()))
    ..registerLazySingleton<LiveUpdatesClient>(() => LiveUpdatesClient(sl()))
    ..registerLazySingleton<SyncLock>(SyncLock.new)
    // DAOs.
    ..registerLazySingleton<AppSettingsDao>(
      () => sl<AppDatabase>().appSettingsDao,
    )
    ..registerLazySingleton(() => EntryPreferencesStore(sl()))
    ..registerLazySingleton<SyncService>(
      () => SyncService(
        queueDao: sl<AppDatabase>().syncQueueDao,
        networkInfo: sl(),
        lock: sl(),
        handlers: [
          LedgerSyncHandler(local: sl(), remote: sl()),
          BudgetSyncHandler(local: sl(), remote: sl()),
          FriendsSyncHandler(local: sl(), remote: sl()),
        ],
      ),
    );
}

void _registerDataSources() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<LedgerRemoteDataSource>(
      () => LedgerRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<LedgerLocalDataSource>(
      () => LedgerLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<HistoryRemoteDataSource>(
      () => HistoryRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BudgetRemoteDataSource>(
      () => BudgetRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BudgetLocalDataSource>(
      () => BudgetLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<LabelsRemoteDataSource>(
      () => LabelsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<FriendsRemoteDataSource>(
      () => FriendsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<FriendsLocalDataSource>(
      () => FriendsLocalDataSourceImpl(sl()),
    );
}

void _registerRepositories() {
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl()),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl()),
    )
    ..registerLazySingleton<LedgerRepositoryImpl>(
      () => LedgerRepositoryImpl(
        local: sl(),
        remote: sl(),
        syncService: sl(),
        lock: sl(),
      ),
    )
    ..registerLazySingleton<LedgerRepository>(() => sl<LedgerRepositoryImpl>())
    ..registerLazySingleton<DataRefresher>(
      () => sl<LedgerRepositoryImpl>(),
      instanceName: ledgerRefresherName,
    )
    ..registerLazySingleton<BudgetRepositoryImpl>(
      () => BudgetRepositoryImpl(
        local: sl(),
        remote: sl(),
        syncService: sl(),
        lock: sl(),
      ),
    )
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(sl()),
    )
    ..registerLazySingleton<BudgetRepository>(() => sl<BudgetRepositoryImpl>())
    ..registerLazySingleton<DataRefresher>(
      () => sl<BudgetRepositoryImpl>(),
      instanceName: budgetRefresherName,
    )
    ..registerLazySingleton<FriendsRepositoryImpl>(
      () => FriendsRepositoryImpl(
        local: sl(),
        remote: sl(),
        syncService: sl(),
        lock: sl(),
      ),
    )
    ..registerLazySingleton<FriendsRepository>(
      () => sl<FriendsRepositoryImpl>(),
    )
    ..registerLazySingleton<DataRefresher>(
      () => sl<FriendsRepositoryImpl>(),
      instanceName: friendsRefresherName,
    )
    ..registerLazySingleton(() => LabelSync(sl(), sl()))
    ..registerLazySingleton<DataSyncRepository>(
      () => DataSyncRepositoryImpl(
        database: sl(),
        syncService: sl(),
        networkInfo: sl(),
        liveUpdates: sl(),
        ledgerRefresher: sl(instanceName: ledgerRefresherName),
        budgetRefresher: sl(instanceName: budgetRefresherName),
        friendsRefresher: sl(instanceName: friendsRefresherName),
        labelSync: sl(),
      ),
    );
}

void _registerUseCases() {
  sl
    // Auth.
    ..registerLazySingleton(() => GetCurrentSessionUseCase(sl()))
    ..registerLazySingleton(() => WatchSessionUseCase(sl()))
    ..registerLazySingleton(() => LogInWithPasswordUseCase(sl()))
    ..registerLazySingleton(() => RequestLoginCodeUseCase(sl()))
    ..registerLazySingleton(() => VerifyLoginCodeUseCase(sl()))
    ..registerLazySingleton(() => CheckUsernameUseCase(sl()))
    ..registerLazySingleton(() => RequestSignupCodeUseCase(sl()))
    ..registerLazySingleton(() => SignUpUseCase(sl()))
    ..registerLazySingleton(() => LogOutUseCase(sl(), sl()))
    // Settings.
    ..registerLazySingleton(() => WatchThemePreferenceUseCase(sl()))
    ..registerLazySingleton(() => SaveThemePreferenceUseCase(sl()))
    // Data sync.
    ..registerLazySingleton(() => StartDataSyncUseCase(sl()))
    ..registerLazySingleton(() => StopDataSyncUseCase(sl()))
    ..registerLazySingleton(() => WatchDataSyncStatusUseCase(sl()))
    ..registerLazySingleton(() => WatchLiveNoticesUseCase(sl()))
    // Ledger.
    ..registerLazySingleton(() => WatchExpensesUseCase(sl()))
    ..registerLazySingleton(() => WatchCategoriesUseCase(sl()))
    ..registerLazySingleton(() => WatchGroupsUseCase(sl()))
    ..registerLazySingleton(() => RefreshLedgerUseCase(sl()))
    ..registerLazySingleton(() => SaveExpenseUseCase(sl()))
    ..registerLazySingleton(() => DeleteExpenseUseCase(sl()))
    ..registerLazySingleton(() => SettleShareUseCase(sl()))
    ..registerLazySingleton(() => SetShareInBudgetUseCase(sl()))
    ..registerLazySingleton(() => DiscardExpenseChangeUseCase(sl()))
    ..registerLazySingleton(() => KeepMyExpenseChangeUseCase(sl()))
    ..registerLazySingleton(() => RecordSettlementUseCase(sl()))
    ..registerLazySingleton(() => CreateGroupUseCase(sl()))
    ..registerLazySingleton(() => AddGroupMemberUseCase(sl()))
    ..registerLazySingleton(() => SetSimplifyDebtsUseCase(sl()))
    ..registerLazySingleton(() => LeaveGroupUseCase(sl()))
    ..registerLazySingleton(() => DeleteGroupUseCase(sl()))
    ..registerLazySingleton(() => DiscardGroupChangeUseCase(sl()))
    // Budget.
    ..registerLazySingleton(() => WatchBudgetsUseCase(sl()))
    ..registerLazySingleton(() => RefreshBudgetsUseCase(sl()))
    ..registerLazySingleton(() => WatchHomeDataUseCase(sl(), sl(), sl()))
    ..registerLazySingleton(() => GetHistoryUseCase(sl()))
    ..registerLazySingleton(() => WatchSplitDataUseCase(sl()))
    ..registerLazySingleton(() => RefreshHomeUseCase(sl(), sl()))
    ..registerLazySingleton(() => SaveBudgetUseCase(sl()))
    ..registerLazySingleton(() => DeleteBudgetUseCase(sl()))
    ..registerLazySingleton(() => DiscardBudgetChangeUseCase(sl()))
    // Onboarding.
    ..registerLazySingleton(() => GetIntroSeenUseCase(sl()))
    ..registerLazySingleton(() => MarkIntroSeenUseCase(sl()))
    ..registerLazySingleton(() => GetStarterAmountUseCase(sl()))
    ..registerLazySingleton(() => KeepStarterAmountUseCase(sl()))
    ..registerLazySingleton(() => ClearStarterAmountUseCase(sl()))
    ..registerLazySingleton(() => SaveStarterBudgetUseCase(sl(), sl(), sl()))
    // Friends.
    ..registerLazySingleton(() => WatchFriendsUseCase(sl()))
    ..registerLazySingleton(() => WatchFriendRequestsUseCase(sl()))
    ..registerLazySingleton(() => RefreshFriendsUseCase(sl()))
    ..registerLazySingleton(() => SendFriendRequestUseCase(sl()))
    ..registerLazySingleton(() => AcceptFriendRequestUseCase(sl()))
    ..registerLazySingleton(() => RejectFriendRequestUseCase(sl()))
    ..registerLazySingleton(() => DiscardFriendRequestChangeUseCase(sl()));
}

void _registerBlocs() {
  sl
    ..registerFactoryParam<AuthBloc, AuthSession, void>(
      (initialSession, _) => AuthBloc(
        initialSession: initialSession,
        watchSessionUseCase: sl(),
        logOutUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => ThemeBloc(
        watchThemePreferenceUseCase: sl(),
        saveThemePreferenceUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => HomeBloc(
        initialState: HomeState.initial(CalendarDate.today()),
        watchHomeDataUseCase: sl(),
        refreshHomeUseCase: sl(),
        deleteExpenseUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => TransactionDetailsBloc(
        watchExpensesUseCase: sl(),
        watchCategoriesUseCase: sl(),
        deleteExpenseUseCase: sl(),
        settleShareUseCase: sl(),
        setShareInBudgetUseCase: sl(),
        entryPreferences: sl(),
      ),
    )
    ..registerFactory(
      () => BudgetSettingsBloc(
        watchBudgetsUseCase: sl(),
        watchExpensesUseCase: sl(),
        saveBudgetUseCase: sl(),
        deleteBudgetUseCase: sl(),
        watchCategoriesUseCase: sl(),
        entryPreferences: sl(),
      ),
    )
    ..registerFactory(
      () => FriendsBloc(
        watchFriendsUseCase: sl(),
        watchFriendRequestsUseCase: sl(),
        sendFriendRequestUseCase: sl(),
        acceptFriendRequestUseCase: sl(),
        rejectFriendRequestUseCase: sl(),
        refreshFriendsUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => SplitBloc(
        watchSplitDataUseCase: sl(),
        refreshLedgerUseCase: sl(),
        createGroupUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => GroupDetailBloc(
        watchSplitDataUseCase: sl(),
        setSimplifyDebtsUseCase: sl(),
        addGroupMemberUseCase: sl(),
        recordSettlementUseCase: sl(),
        leaveGroupUseCase: sl(),
        deleteGroupUseCase: sl(),
        deleteExpenseUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => AnalyticsBloc(
        initialState: AnalyticsState.initial(CalendarDate.today()),
        watchHomeDataUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => SplitFormBloc(
        watchGroupsUseCase: sl(),
        watchFriendsUseCase: sl(),
        saveExpenseUseCase: sl(),
        entryPreferences: sl(),
      ),
    )
    ..registerFactory(() => HistoryBloc(getHistoryUseCase: sl()))
    ..registerFactory(
      () => TransactionFormBloc(
        entryPreferences: sl(),
        watchCategoriesUseCase: sl(),
        saveExpenseUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => DataSyncBloc(
        startDataSyncUseCase: sl(),
        stopDataSyncUseCase: sl(),
        watchDataSyncStatusUseCase: sl(),
        watchLiveNoticesUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => LoginBloc(
        logInWithPasswordUseCase: sl(),
        requestLoginCodeUseCase: sl(),
        verifyLoginCodeUseCase: sl(),
        clearStarterAmountUseCase: sl(),
        markIntroSeenUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => SignupBloc(
        checkUsernameUseCase: sl(),
        requestSignupCodeUseCase: sl(),
        signUpUseCase: sl(),
        getStarterAmountUseCase: sl(),
        saveStarterBudgetUseCase: sl(),
        markIntroSeenUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => OnboardingBloc(
        getIntroSeenUseCase: sl(),
        markIntroSeenUseCase: sl(),
        getStarterAmountUseCase: sl(),
        keepStarterAmountUseCase: sl(),
      ),
    );
}
