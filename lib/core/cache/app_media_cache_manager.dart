import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:media_kit/media_kit.dart';

import '../network/media_cdn_config.dart';
import 'app_media_cache_config.dart';

/// Singleton accessor for the current media CDN token.
///
/// Updated by [MediaTokenNotifier] so the [AuthenticatedFileService] can read
/// the token without a Riverpod dependency.
///
/// [onTokenExpired] is called once when a CDN request returns 403. The callback
/// should trigger a fresh token fetch (e.g. call GetMe) and update
/// [currentToken]. Set it during app initialisation.
class MediaTokenAccessor {
  MediaTokenAccessor._();
  static String? currentToken;

  /// Called by [AuthenticatedFileService] when a CDN request returns 403.
  /// The implementation should fetch a fresh token (e.g. via GetMe), persist
  /// it, and update [currentToken] before the future completes.
  static Future<void> Function()? onTokenExpired;
}

/// [FileService] that injects a `Cookie: vihi_media_token=<jwt>` header on
/// requests to allowed media CDN hosts. Non-CDN requests pass through
/// unchanged.
///
/// On a 403 from a CDN host, calls [MediaTokenAccessor.onTokenExpired] to
/// fetch a fresh token, then retries the request exactly once.
class AuthenticatedFileService extends HttpFileService {
  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final uri = Uri.tryParse(url);
    final isCdn = uri != null && isAllowedMediaCdnHost(uri.host);

    final response = await _getWithToken(url, headers: headers, isCdn: isCdn);

    if (isCdn &&
        response.statusCode == 403 &&
        MediaTokenAccessor.onTokenExpired != null) {
      await MediaTokenAccessor.onTokenExpired!();
      return _getWithToken(url, headers: headers, isCdn: true);
    }

    return response;
  }

  Future<FileServiceResponse> _getWithToken(
    String url, {
    Map<String, String>? headers,
    required bool isCdn,
  }) {
    final merged = <String, String>{...?headers};
    if (isCdn) {
      final token = MediaTokenAccessor.currentToken;
      if (token != null && token.isNotEmpty) {
        final existing = merged['Cookie'];
        merged['Cookie'] = existing != null
            ? '$existing; vihi_media_token=$token'
            : 'vihi_media_token=$token';
      }
    }
    return super.get(url, headers: merged.isEmpty ? null : merged);
  }
}

/// Creates a [Media] for HLS playback with auth headers when needed.
///
/// When the URL is for an allowed media CDN and [MediaTokenAccessor.currentToken]
/// is set, adds `Cookie: vihi_media_token=...` so media_kit can authenticate
/// without token in the URL (auth via Set-Cookie from GetPlaybackURLs).
///
/// Proxy URLs (http://127.0.0.1/...) are passed through without headers;
/// the proxy adds auth when fetching from the CDN origin.
Media mediaForHlsPlayback(String url) {
  final uri = Uri.tryParse(url);
  final isCdn = uri != null && isAllowedMediaCdnHost(uri.host);
  final token = MediaTokenAccessor.currentToken;
  if (isCdn && token != null && token.isNotEmpty) {
    return Media(url, httpHeaders: {'Cookie': 'vihi_media_token=$token'});
  }
  return Media(url);
}

/// App-wide cache manager for all media (images, thumbnails, downloaded files).
///
/// Uses [AuthenticatedFileService] to transparently inject CDN auth cookies.
/// Callers never need to handle tokens -- just pass the raw URL.
///
/// Cleared on logout; optionally clearable from settings.
final class AppMediaCacheManager extends CacheManager {
  AppMediaCacheManager._()
    : super(
        Config(
          AppMediaCacheConfig.cacheKey,
          stalePeriod: AppMediaCacheConfig.stalePeriod,
          maxNrOfCacheObjects: AppMediaCacheConfig.maxNrOfCacheObjects,
          fileService: AuthenticatedFileService(),
        ),
      );

  static final AppMediaCacheManager instance = AppMediaCacheManager._();
}
