import 'package:flutter/material.dart';
import 'package:flutter_maps_app/core/style/app_style.dart';
import 'package:flutter_maps_app/l10n/app_localizations.dart';

String translateError(BuildContext context, String errorKey) {
  final l10n = AppLocalizations.of(context)!;
  return switch (errorKey) {
    'errorLocationDisabled' => l10n.errorLocationDisabled,
    'errorLocationDenied' => l10n.errorLocationDenied,
    'errorLocationPermanentlyDenied' => l10n.errorLocationPermanentlyDenied,
    'errorNetwork' => l10n.errorNetwork,
    'errorApi' => l10n.errorApi,
    'errorUnknown' => l10n.errorUnknown,
    _ => errorKey, // Return key if no translation found (or fallback)
  };
}

void showErrorSnackBar(BuildContext context, String errorKey) {
  final message = translateError(context, errorKey);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
}
