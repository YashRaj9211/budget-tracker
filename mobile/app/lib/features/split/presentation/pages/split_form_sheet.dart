import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/features/transactions/presentation/pages/transaction_form_sheet.dart';

/// Add-expense sheet in split mode: the shared add form, split from the
/// start. With [fixedGroupId] the group is fixed.
abstract final class SplitFormSheet {
  static Future<void> show(BuildContext context, {String? fixedGroupId}) =>
      TransactionFormSheet.show(
        context,
        splitOnly: true,
        fixedGroupId: fixedGroupId,
      );
}
