import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

String localizedError(BuildContext context, String message, {int? statusCode}) {
  final locale = Localizations.localeOf(context);
  if (locale.languageCode == 'en') return message;

  final l10n = AppLocalizations.of(context);
  return switch (statusCode) {
    401 => l10n.sessionExpired,
    403 => l10n.permissionDenied,
    404 => l10n.resourceNotFound,
    422 => l10n.validationFailed,
    429 => l10n.tooManyAttempts,
    500 => l10n.serverFailure,
    _ => _localizedKnownError(l10n, message),
  };
}

String _localizedKnownError(AppLocalizations l10n, String message) {
  final lower = message.toLowerCase();
  if (lower.contains('timed out') || lower.contains('timeout')) {
    return l10n.requestTimedOut;
  }
  if (lower.contains('connect') || lower.contains('connection')) {
    return l10n.connectionFailed;
  }
  if (lower.contains('permission')) return l10n.permissionDenied;
  if (lower.contains('not found') || lower.contains('could not be found')) {
    return l10n.resourceNotFound;
  }
  if (lower.contains('check the information') || lower.contains('validation')) {
    return l10n.validationGeneric;
  }
  if (lower.contains('too many attempts')) return l10n.tooManyAttempts;
  if (lower.contains('server') && lower.contains('error')) {
    return l10n.serverFailure;
  }
  return l10n.unknownError;
}
