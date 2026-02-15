import 'package:flutter/foundation.dart';

/// Generic messages shown to users when an error occurs in release mode.
const String genericLoadError = 'Something went wrong. Please try again.';
const String genericVideoLoadError = 'Couldn\'t load video. Please try again.';
const String genericFeedError = 'Couldn\'t load feed. Please try again.';

/// Returns a message safe to show to users. In debug mode returns [error].toString();
/// in release returns [genericMessage] and logs the full error.
String userFacingErrorMessage(
  Object error, {
  String genericMessage = genericLoadError,
}) {
  if (kDebugMode) {
    return error.toString();
  }
  debugPrint('userFacingErrorMessage: $error');
  return genericMessage;
}
