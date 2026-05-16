import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cache/app_media_cache_manager.dart';
import '../storage/auth_storage.dart';

/// In-memory cache of the latest `vihi_media_token` captured from Set-Cookie.
///
/// On first build, hydrates from secure storage so the token survives app restarts.
/// Subsequent updates come from the cookie interceptor in [api_client.dart].
///
/// Also keeps [MediaTokenAccessor.currentToken] in sync so the cache manager's
/// [AuthenticatedFileService] can read the token without Riverpod.
class MediaTokenNotifier extends Notifier<String?> {
  @override
  String? build() {
    _hydrate();
    return null;
  }

  Future<void> _hydrate() async {
    final storage = ref.read(authStorageProvider);
    final persisted = await storage.getMediaToken();
    if (!ref.mounted || persisted == null || persisted.isEmpty) return;
    if (state == persisted && MediaTokenAccessor.currentToken == persisted) {
      return;
    }
    state = persisted;
    MediaTokenAccessor.currentToken = persisted;
  }

  void setToken(String? token) {
    if (!ref.mounted) return;
    final normalized = token?.isNotEmpty == true ? token : null;
    if (state == normalized && MediaTokenAccessor.currentToken == normalized) {
      return;
    }
    state = normalized;
    MediaTokenAccessor.currentToken = normalized;
  }

  void clear() {
    if (!ref.mounted) return;
    if (state == null && MediaTokenAccessor.currentToken == null) return;
    state = null;
    MediaTokenAccessor.currentToken = null;
  }
}

final mediaTokenProvider = NotifierProvider<MediaTokenNotifier, String?>(
  MediaTokenNotifier.new,
);
