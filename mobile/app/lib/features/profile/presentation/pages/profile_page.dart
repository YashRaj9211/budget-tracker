import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_appearance_card.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_contact_card.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_logout_card.dart';
import 'package:flutter_app/features/profile/presentation/widgets/profile_shortcuts.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_bloc.dart';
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

  @override
  Widget build(BuildContext context) {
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
                AppSize.padding_12,
                AppSize.padding_12,
                AppSize.padding_12,
                AppSize.padding_112,
              ),
              children: [
                const _Title(),
                const SizedBox(height: AppSize.space_16),
                if (user != null) ...[
                  ProfileHeroCard(user: user),
                  const SizedBox(height: AppSize.space_12),
                  ProfileContactCard(user: user),
                  const SizedBox(height: AppSize.space_12),
                ],
                const ProfileShortcuts(),
                const SizedBox(height: AppSize.space_12),
                const ProfileAppearanceCard(),
                const SizedBox(height: AppSize.space_12),
                const ProfileLogoutCard(),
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Row(
            children: [
              Icon(
                LucideIcons.user,
                size: AppSize.icon_20,
                color: colors.textMuted,
              ),
              const SizedBox(width: AppSize.space_8),
              Expanded(
                child: Text(
                  l10n.profileTitle,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_20,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSize.space_2),
        Text(
          l10n.profileSubtitle,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            color: colors.textMuted,
          ),
        ),
      ],
    );
  }
}
