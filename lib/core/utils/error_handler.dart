import 'package:flutter/widgets.dart';
import 'package:sample/l10n/app_localizations.dart';

class ErrorHandler {
  static String getLocalizedMessage(BuildContext context, String? errorCode, {String? fallbackMessage}) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return fallbackMessage ?? 'An error occurred';

    switch (errorCode) {
      // User intentionally cancelled (e.g. Google Sign-In dialog dismissed) — no message needed
      case 'cancelled':
        return '';
      case 'weak-password':
        return l10n.errorWeakPassword;
      case 'email-already-in-use':
        return l10n.errorEmailAlreadyInUse;
      case 'invalid-email':
        return l10n.errorInvalidEmail;
      case 'operation-not-allowed':
        return l10n.errorOperationNotAllowed;
      case 'user-disabled':
        return l10n.errorUserDisabled;
      case 'user-not-found':
        return l10n.errorUserNotFound;
      case 'wrong-password':
        return l10n.errorWrongPassword;
      case 'invalid-credential':
        return l10n.errorInvalidCredential;
      case 'too-many-requests':
        return l10n.errorTooManyRequests;
      case 'network-request-failed':
        return l10n.errorNetworkRequestFailed;
      case 'unknown':
        return l10n.errorUnknown;
      default:
        return fallbackMessage ?? l10n.errorUnknown;
    }
  }
}
