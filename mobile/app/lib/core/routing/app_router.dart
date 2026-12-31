import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/routing/go_router_refresh_stream.dart';
import 'package:flutter_app/core/routing/main_shell.dart';
import 'package:flutter_app/core/routing/not_found_page.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/history_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/pages/analytics_page.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_event.dart';
import 'package:flutter_app/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_app/features/auth/presentation/pages/signup_page.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_bloc.dart';
import 'package:flutter_app/features/budget/presentation/pages/budget_settings_page.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_bloc.dart';
import 'package:flutter_app/features/friends/presentation/pages/friends_page.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_app/features/home/presentation/pages/home_page.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:flutter_app/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:flutter_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/pages/group_detail_page.dart';
import 'package:flutter_app/features/split/presentation/pages/split_expense_detail_page.dart';
import 'package:flutter_app/features/split/presentation/pages/split_page.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/pages/transaction_details_page.dart';
import 'package:flutter_app/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_app/injection_container.dart';

/// Every route of the app. Paths follow `docs/ANALYSIS.md` §2.
abstract final class AppRouter {
  static const String welcomeName = 'welcome';
  static const String welcomePath = '/welcome';
  static const String loginName = 'login';
  static const String loginPath = '/login';
  static const String signupName = 'signup';
  static const String signupPath = '/signup';

  static const String homeName = 'home';
  static const String homePath = '/';
  static const String splitName = 'split';
  static const String splitPath = '/split';
  static const String friendsName = 'friends';
  static const String friendsPath = '/friends';
  static const String analyticsName = 'analytics';
  static const String analyticsPath = '/analytics';
  static const String profileName = 'profile';
  static const String profilePath = '/profile';

  static const String transactionDetailsName = 'transactionDetails';
  static const String transactionDetailsPath = '/transaction/:$idParam';
  static const String budgetName = 'budget';
  static const String budgetPath = '/budget';
  static const String groupDetailName = 'groupDetail';
  static const String groupDetailPath = 'group/:$idParam';
  static const String splitExpenseDetailName = 'splitExpenseDetail';
  static const String splitExpenseDetailPath = 'expense/:$idParam';

  /// Path parameter holding a record ID.
  static const String idParam = 'id';

  static const Set<String> _publicPaths = {welcomePath, loginPath, signupPath};

  static GoRouter createRouter(AuthBloc authBloc) {
    final redirect = _AuthRedirect();
    return GoRouter(
      initialLocation: homePath,
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) => redirect(authBloc.state, state),
      errorBuilder: (context, state) => const NotFoundPage(),
      routes: [
        GoRoute(
          name: transactionDetailsName,
          path: transactionDetailsPath,
          builder: (context, state) {
            final id = state.pathParameters[idParam];
            if (id == null || id.isEmpty) {
              return const NotFoundPage();
            }
            return BlocProvider(
              create: (_) => sl<TransactionDetailsBloc>(),
              child: TransactionDetailsPage(transactionId: id),
            );
          },
        ),
        GoRoute(
          name: budgetName,
          path: budgetPath,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<BudgetSettingsBloc>(),
            child: const BudgetSettingsPage(),
          ),
        ),
        GoRoute(
          name: welcomeName,
          path: welcomePath,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<OnboardingBloc>()..add(const LoadOnboarding()),
            child: const OnboardingPage(),
          ),
        ),
        GoRoute(
          name: loginName,
          path: loginPath,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<LoginBloc>(),
            child: const LoginPage(),
          ),
        ),
        GoRoute(
          name: signupName,
          path: signupPath,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<SignupBloc>()..add(const LoadStarterAmount()),
            child: const SignupPage(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: homeName,
                  path: homePath,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<HomeBloc>(),
                    child: const HomePage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: splitName,
                  path: splitPath,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<SplitBloc>(),
                    child: const SplitPage(),
                  ),
                  routes: [
                    GoRoute(
                      name: groupDetailName,
                      path: groupDetailPath,
                      builder: (context, state) {
                        final id = state.pathParameters[idParam];
                        final user = authBloc.state.user;
                        if (id == null || id.isEmpty || user == null) {
                          return const NotFoundPage();
                        }
                        return MultiBlocProvider(
                          providers: [
                            BlocProvider(create: (_) => sl<GroupDetailBloc>()),
                            // The web keeps the Split tiles above an open group.
                            BlocProvider(create: (_) => sl<SplitBloc>()),
                          ],
                          child: GroupDetailPage(
                            groupId: id,
                            me: PersonRef(
                              id: user.id,
                              name: user.name,
                              username: user.username,
                            ),
                          ),
                        );
                      },
                    ),
                    GoRoute(
                      name: splitExpenseDetailName,
                      path: splitExpenseDetailPath,
                      builder: (context, state) {
                        final id = state.pathParameters[idParam];
                        if (id == null || id.isEmpty) {
                          return const NotFoundPage();
                        }
                        return BlocProvider(
                          create: (_) => sl<TransactionDetailsBloc>(),
                          child: SplitExpenseDetailPage(expenseId: id),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: friendsName,
                  path: friendsPath,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<FriendsBloc>(),
                    child: const FriendsPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: analyticsName,
                  path: analyticsPath,
                  builder: (context, state) => MultiBlocProvider(
                    providers: [
                      BlocProvider(create: (_) => sl<AnalyticsBloc>()),
                      BlocProvider(create: (_) => sl<HistoryBloc>()),
                    ],
                    child: const AnalyticsPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: profileName,
                  path: profilePath,
                  builder: (context, state) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Signed-out users go to Welcome. A page they opened by link, or were on
/// when the session expired, is opened after sign-in; after a deliberate
/// log-out the next sign-in starts at Home.
class _AuthRedirect {
  String? _pendingLocation;
  bool _wasAuthenticated = false;

  String? call(AuthState auth, GoRouterState state) {
    final wasAuthenticated = _wasAuthenticated;
    _wasAuthenticated = auth.isAuthenticated;
    final path = state.uri.path;
    final isPublic = AppRouter._publicPaths.contains(path);
    if (!auth.isAuthenticated) {
      if (isPublic) {
        return null;
      }
      final location = state.uri.toString();
      final isLogOut = wasAuthenticated && !auth.isSessionExpired;
      _pendingLocation = isLogOut || location == AppRouter.homePath
          ? null
          : location;
      return AppRouter.welcomePath;
    }
    if (isPublic) {
      final target = _pendingLocation ?? AppRouter.homePath;
      _pendingLocation = null;
      return target;
    }
    return null;
  }
}
