import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_status_sheet.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_event.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_state.dart';

/// `statusSheet.execute` for group actions: dispatches [event] and shows the
/// status sheet until the bloc reports the action's success or failure.
Future<void> runGroupAction(
  BuildContext context, {
  required GroupDetailBloc bloc,
  required GroupDetailEvent event,
  required String processingMessage,
  required String successMessage,
  String? processingTitle,
  String? successTitle,
  String? buttonText,
}) {
  final l10n = context.l10n;
  final before = bloc.state;
  final result = CommonStatusSheet.outcomeOf<GroupDetailState>(
    bloc.stream,
    isSuccess: (state) => state.actionCount > before.actionCount,
    errorOf: (state) => state.actionFailureCount > before.actionFailureCount
        ? state.failure?.message(l10n) ?? l10n.statusFailed
        : null,
  );
  bloc.add(event);
  return CommonStatusSheet.show(
    context,
    result: result,
    processingTitle: processingTitle,
    processingMessage: processingMessage,
    successTitle: successTitle,
    successMessage: successMessage,
    buttonText: buttonText,
  );
}
