import '../../../../l10n/app_localizations.dart';

String localizeVerificationError(
  AppLocalizations l10n,
  String? message, {
  required String fallback,
}) {
  final cleaned = (message ?? '')
      .replaceFirst(RegExp(r'^(Bad state: |Exception: )'), '')
      .trim();
  if (cleaned.isEmpty) return fallback;

  final uploadFailedMatch = RegExp(
    r'^Verification upload failed \(([^)]+)\)$',
  ).firstMatch(cleaned);
  if (uploadFailedMatch != null) {
    return l10n.verificationUploadFailed(uploadFailedMatch.group(1)!);
  }

  return switch (cleaned) {
    'Verification status is not available yet' =>
      l10n.verificationStatusUnavailable,
    'Selfie verification could not be started' => l10n.selfieCouldNotStart,
    'Aadhaar verification could not be started' =>
      l10n.aadhaarCouldNotBeStarted,
    'Verification file is unavailable' => l10n.verificationFileUnavailable,
    'Verification file is too large. Please try again.' =>
      l10n.verificationFileTooLarge,
    'Verification upload timed out. Please try again.' =>
      l10n.verificationUploadTimedOut,
    'Selfie verification could not be submitted' => l10n.selfieCouldNotSubmit,
    'Verification result is not available yet' =>
      l10n.verificationResultUnavailable,
    _ => cleaned,
  };
}
