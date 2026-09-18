import '../../core/errors/failure.dart';
import 'generated/app_localizations.dart';

extension FailureLocalization on Failure {
  String localizedMessage(AppLocalizations l10n) {
    final backendMessage = message?.trim();
    if (backendMessage != null && backendMessage.isNotEmpty) {
      return backendMessage;
    }

    return switch (messageType) {
      FailureMessageType.unexpected => l10n.errorUnexpectedMessage,
      FailureMessageType.networkConnection =>
        l10n.errorNetworkConnectionMessage,
      FailureMessageType.requestCancelled => l10n.errorRequestCancelledMessage,
      FailureMessageType.unexpectedNetwork =>
        l10n.errorUnexpectedNetworkMessage,
      // Backend rejections without a 5xx do not establish a server outage.
      FailureMessageType.server =>
        code != null && code! >= 500 && code! < 600
            ? l10n.errorServerMessage
            : l10n.errorUnexpectedMessage,
      FailureMessageType.unauthorized => l10n.errorUnauthorizedMessage,
      FailureMessageType.validation => l10n.errorValidationMessage,
    };
  }
}
