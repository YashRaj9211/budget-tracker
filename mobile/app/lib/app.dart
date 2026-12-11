import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/theme/app_theme.dart';
import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_app/features/data_sync/domain/entities/data_sync_status.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_event.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_event.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_state.dart';
import 'package:flutter_app/injection_container.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Root widget: app-wide BLoCs, theme and router.
class App extends StatefulWidget {
  const App({super.key, required this.initialSession});

  /// Read before the first frame, so a saved session opens Home directly.
  final AuthSession initialSession;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthBloc _authBloc = sl<AuthBloc>(param1: widget.initialSession)
    ..add(const WatchAuthSession());
  late final ThemeBloc _themeBloc = sl<ThemeBloc>()
    ..add(const WatchThemePreference());
  late final DataSyncBloc _dataSyncBloc = _startSync(sl<DataSyncBloc>());
  late final GoRouter _router = AppRouter.createRouter(_authBloc);

  DataSyncBloc _startSync(DataSyncBloc bloc) {
    final userId = _authBloc.state.user?.id;
    if (userId != null) {
      bloc.add(StartDataSync(userId));
    }
    return bloc;
  }

  @override
  void dispose() {
    _router.dispose();
    unawaited(_authBloc.close());
    unawaited(_dataSyncBloc.close());
    unawaited(_themeBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<ThemeBloc>.value(value: _themeBloc),
        BlocProvider<DataSyncBloc>.value(value: _dataSyncBloc),
      ],
      child: BlocSelector<ThemeBloc, ThemeState, ThemePreference>(
        selector: (state) => state.preference,
        builder: (context, preference) => MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: switch (preference) {
            ThemePreference.system => ThemeMode.system,
            ThemePreference.light => ThemeMode.light,
            ThemePreference.dark => ThemeMode.dark,
          },
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
          builder: (context, child) =>
              _SessionListeners(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}

/// Session side effects: starts and stops sync when the signed-in user
/// changes, says why the user was signed out when the token could not be
/// refreshed, and shows live friend notices.
class _SessionListeners extends StatelessWidget {
  const _SessionListeners({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.user?.id != current.user?.id,
          listener: (context, state) {
            final userId = state.user?.id;
            context.read<DataSyncBloc>().add(
              userId == null ? const StopDataSync() : StartDataSync(userId),
            );
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              !previous.isSessionExpired && current.isSessionExpired,
          listener: (context, state) => CommonSnackbar.show(
            context,
            message: context.l10n.errorSessionExpired,
            isError: true,
          ),
        ),
        BlocListener<DataSyncBloc, DataSyncState>(
          listenWhen: (previous, current) =>
              previous.noticeCount != current.noticeCount,
          listener: (context, state) {
            final notice = state.notice;
            if (notice == null) {
              return;
            }
            CommonSnackbar.show(
              context,
              message: switch (notice) {
                LiveNotice.friendRequestReceived =>
                  context.l10n.noticeFriendRequestReceived,
                LiveNotice.friendRequestAccepted =>
                  context.l10n.noticeFriendRequestAccepted,
              },
            );
          },
        ),
      ],
      child: child,
    );
  }
}
