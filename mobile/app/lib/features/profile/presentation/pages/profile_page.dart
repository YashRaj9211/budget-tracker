import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/routing/app_tab.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_header.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_log_out_sheet.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_section.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_event.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_state.dart';

/// Profile tab: account details, shortcuts, appearance and log-out. Uses the
/// app-wide AuthBloc and ThemeBloc.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileView();
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _logOut(BuildContext context) async {
    final bloc = context.read<AuthBloc>();
    if (await ProfileLogOutSheet.show(context)) {
      bloc.add(const LogOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<ThemeBloc, ThemeState>(
      listenWhen: (previous, current) =>
          current.failure != null && previous.failure != current.failure,
      listener: (context, state) {
        final failure = state.failure;
        if (failure != null) {
          CommonSnackbar.show(
            context,
            message: failure.message(context.l10n),
            isError: true,
          );
        }
      },
      child: BlocSelector<AuthBloc, AuthState, UserEntity?>(
        selector: (state) => state.user,
        builder: (context, user) {
          return SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSize.padding_16,
                AppSize.padding_16,
                AppSize.padding_16,
                AppSize.padding_128,
              ),
              children: [
                const _Title(),
                if (user != null) ...[
                  const SizedBox(height: AppSize.space_24),
                  ProfileHeader(user: user),
                  ProfileSection(
                    label: l10n.profileAccountSection,
                    child: ProfileRows(
                      rows: [
                        ProfileValueRow(
                          label: l10n.emailRowLabel,
                          value: user.email.isEmpty ? null : user.email,
                        ),
                        ProfileValueRow(
                          label: l10n.phoneRowLabel,
                          value: user.phone,
                        ),
                      ],
                    ),
                  ),
                ],
                const _ManageSection(),
                const _AppearanceSection(),
                const SizedBox(height: AppSize.space_24),
                ProfileRows(
                  rows: [
                    ProfileActionRow(
                      icon: LucideIcons.logOut,
                      label: l10n.logOut,
                      isDanger: true,
                      onTap: () => _logOut(context),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      context.l10n.profileTitle,
      style: AppFontStyles.appFont(
        fontSize: AppSize.fontSize_20,
        fontWeight: FontWeight.w500,
        color: context.colors.text,
      ),
    ),
  );
}

class _ManageSection extends StatelessWidget {
  const _ManageSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ProfileSection(
      label: l10n.profileManageSection,
      child: ProfileRows(
        rows: [
          ProfileActionRow(
            icon: LucideIcons.slidersVertical,
            label: l10n.budgetSettingsTitle,
            onTap: () => context.pushNamed(AppRouter.budgetName),
          ),
          // The rest are tabs, so they switch instead of stacking a page.
          ProfileActionRow(
            icon: LucideIcons.receipt,
            label: l10n.shortcutSplitLabel,
            onTap: () => context.goNamed(AppRouter.splitName),
          ),
          ProfileActionRow(
            icon: AppTab.friends.icon,
            label: l10n.shortcutFriendsLabel,
            onTap: () => context.goNamed(AppRouter.friendsName),
          ),
          ProfileActionRow(
            icon: AppTab.analytics.icon,
            label: l10n.shortcutAnalyticsLabel,
            onTap: () => context.goNamed(AppRouter.analyticsName),
          ),
        ],
      ),
    );
  }
}

/// System / light / dark choice, saved on the device.
class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ProfileSection(
      label: l10n.appearanceTitle,
      child: BlocSelector<ThemeBloc, ThemeState, ThemePreference>(
        selector: (state) => state.preference,
        builder: (context, selected) => CommonSegmentedTabs<ThemePreference>(
          selected: selected,
          tabs: [
            (ThemePreference.system, l10n.themeSystem),
            (ThemePreference.light, l10n.themeLight),
            (ThemePreference.dark, l10n.themeDark),
          ],
          onChanged: (preference) =>
              context.read<ThemeBloc>().add(ChangeThemePreference(preference)),
        ),
      ),
    );
  }
}
