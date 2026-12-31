import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_loading_view.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_stage.dart';

/// Frame of the sign-up and sign-in pages (`auth/AuthScene.tsx`): the intro's
/// stage, and a panel with one question. While [loadingTitle] is set and a
/// request runs, the whole screen becomes [AuthLoadingView].
class AuthScene extends StatelessWidget {
  const AuthScene({
    super.key,
    required this.stage,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onBack,
    this.note,
    this.progress,
    this.errorMessage,
    this.onSubmit,
    this.isSubmitting = false,
    this.loadingTitle,
    this.footer = const [],
  });

  final AuthStage stage;
  final String title;
  final Widget? note;

  /// For example "2 of 4".
  final String? progress;
  final List<Widget> fields;
  final String? errorMessage;
  final String submitLabel;

  /// Null disables the main button.
  final VoidCallback? onSubmit;
  final bool isSubmitting;
  final String? loadingTitle;
  final VoidCallback onBack;

  /// Quieter actions under the main button.
  final List<Widget> footer;

  static TextStyle noteStyle(BuildContext context) => AppFontStyles.appFont(
    fontSize: AppSize.fontSize_14,
    color: context.colors.textMuted,
    height: AppSize.lineHeight_relaxed,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final loading = loadingTitle;
    final note = this.note;
    final isLoading = isSubmitting && loading != null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The stage is light in both themes.
      value: isLoading && Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isLoading ? colors.canvas : colors.card,
        body: AnimatedSwitcher(
          duration: AppDurations.normal,
          child: isLoading
              ? AuthLoadingView(key: const ValueKey(true), title: loading)
              : CustomScrollView(
                  key: const ValueKey(false),
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _stage(context)),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.card,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(AuthStage.overlap),
                              ),
                            ),
                            child: SafeArea(
                              top: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSize.padding_24,
                                  AppSize.padding_24,
                                  AppSize.padding_24,
                                  AppSize.padding_16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        title,
                                        style: AppFontStyles.appFont(
                                          fontSize: AppSize.fontSize_26,
                                          fontWeight: FontWeight.w500,
                                          color: colors.text,
                                          height: AppSize.lineHeight_tight,
                                          tracking: AppSize.tracking_tight,
                                        ),
                                      ),
                                    ),
                                    if (note != null) ...[
                                      const SizedBox(height: AppSize.space_8),
                                      note,
                                    ],
                                    const SizedBox(height: AppSize.space_16),
                                    ...fields,
                                    _Error(message: errorMessage),
                                    CommonButton(
                                      label: submitLabel,
                                      loadingLabel: submitLabel,
                                      isLoading: isSubmitting,
                                      height: AppSize.height_52,
                                      labelFontSize: AppSize.fontSize_14,
                                      onPressed: onSubmit,
                                    ),
                                    if (footer.isNotEmpty)
                                      const SizedBox(height: AppSize.space_4),
                                    ...footer,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _stage(BuildContext context) {
    final progress = this.progress;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The keyboard takes room from the stage first, down to this.
        const SizedBox(width: double.infinity, height: AppSize.height_112),
        Positioned.fill(bottom: -AuthStage.overlap, child: stage),
        Positioned(
          left: AppSize.space_8,
          right: AppSize.space_24,
          top: MediaQuery.paddingOf(context).top,
          height: AppSize.height_56,
          child: Row(
            children: [
              IconButton(
                tooltip: context.l10n.goBack,
                onPressed: onBack,
                icon: const Icon(
                  LucideIcons.arrowLeft,
                  size: AppSize.icon_20,
                  color: AppColors.textOnAccent,
                ),
              ),
              const Spacer(),
              if (progress != null)
                Text(
                  progress,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    color: AppColors.textOnAccent,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) {
      return const SizedBox(height: AppSize.space_24);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSize.padding_10),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            color: context.colors.danger,
            height: AppSize.lineHeight_sm,
          ),
        ),
      ),
    );
  }
}
