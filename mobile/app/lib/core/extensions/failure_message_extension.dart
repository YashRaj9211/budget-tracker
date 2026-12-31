import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Localized text for a [Failure]. 4xx messages from the server are short,
/// user-facing sentences (the web app shows them as they are); 5xx, parsing
/// and unexpected errors always get a generic message.
extension FailureMessageX on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    TimeoutFailure() => l10n.errorTimeout,
    CacheFailure() => l10n.errorStorage,
    ValidationFailure(:final reason?) => _reasonMessage(reason, l10n),
    ValidationFailure(:final serverMessage?) => serverMessage,
    UnauthorizedFailure(:final serverMessage?) => serverMessage,
    NotFoundFailure(:final serverMessage?) => serverMessage,
    UnauthorizedFailure() => l10n.errorSessionExpired,
    ValidationFailure() ||
    NotFoundFailure() ||
    ServerFailure() ||
    ParsingFailure() ||
    UnexpectedFailure() => l10n.errorServer,
  };

  static String _reasonMessage(
    ValidationReason reason,
    AppLocalizations l10n,
  ) => switch (reason) {
    ValidationReason.nameRequired => l10n.errorNameRequired,
    ValidationReason.usernameRequired => l10n.errorUsernameRequired,
    ValidationReason.usernameInvalid => l10n.errorUsernameInvalid,
    ValidationReason.usernameUnavailable => l10n.usernameUnavailable,
    ValidationReason.emailRequired => l10n.errorEmailRequired,
    ValidationReason.emailInvalid => l10n.errorEmailInvalid,
    ValidationReason.passwordRequired => l10n.errorPasswordRequired,
    ValidationReason.passwordTooShort => l10n.errorPasswordTooShort,
    ValidationReason.codeIncomplete => l10n.errorCodeIncomplete,
    ValidationReason.identifierRequired => l10n.errorIdentifierRequired,
    ValidationReason.amountInvalid => l10n.errorAmountInvalid,
    ValidationReason.budgetDatesInvalid => l10n.errorBudgetDates,
    ValidationReason.budgetLimitInvalid => l10n.errorBudgetLimit,
  };
}
