import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-memory cache of the latest `vihi_media_token` captured from Set-Cookie.
///
/// This allows UI to rebuild immediately when the token changes (e.g. after GetMessages/ConfirmMediaUpload),
/// without waiting for async secure-storage reads.
class MediaTokenNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setToken(String? token) => state = token;
}

final mediaTokenProvider = NotifierProvider<MediaTokenNotifier, String?>(
  MediaTokenNotifier.new,
);

