import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_empty_view.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';

/// Fallback for unknown links and invalid route arguments.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: CommonEmptyView(
          icon: LucideIcons.fileQuestion,
          title: l10n.pageNotFoundTitle,
          message: l10n.pageNotFoundBody,
          action: CommonButton(
            label: l10n.goHome,
            onPressed: () => context.goNamed(AppRouter.homeName),
          ),
        ),
      ),
    );
  }
}
