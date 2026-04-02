import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/config/app_config.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../../../shared/providers/auth_state_provider.dart';

/// Result of creating a short link.
class CreateShortLinkResult {
  const CreateShortLinkResult({
    required this.shortCode,
    required this.shortUrl,
  });

  final String shortCode;
  final String shortUrl;
}

/// Calls share-link-service POST /api/short-links to get a short URL for sharing.
/// Optional: use shortUrl in share sheet instead of canonical URL.
class ShareLinkRepository {
  ShareLinkRepository({
    required String baseUrl,
    String? createdByUserId,
    Future<String?> Function()? getAccessToken,
  }) : _baseUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
       _createdByUserId = createdByUserId,
       _getAccessToken = getAccessToken;

  final String _baseUrl;
  final String? _createdByUserId;
  final Future<String?> Function()? _getAccessToken;

  /// Creates a short link for a shareable post identity.
  Future<CreateShortLinkResult?> createShortLink(String contentId) async {
    return _createTypedShortLink(
      targetType: 'content',
      targetId: contentId,
      legacyContentId: contentId,
    );
  }

  Future<CreateShortLinkResult?> createProfileShortLink(String userId) async {
    return _createTypedShortLink(targetType: 'profile', targetId: userId);
  }

  Future<CreateShortLinkResult?> _createTypedShortLink({
    required String targetType,
    required String targetId,
    String? legacyContentId,
  }) async {
    final uri = Uri.parse('${_baseUrl}api/short-links');
    final body = <String, dynamic>{
      'target_type': targetType,
      'target_id': targetId,
    };
    if (legacyContentId != null && legacyContentId.isNotEmpty) {
      body['content_id'] = legacyContentId;
    }
    if (_createdByUserId != null && _createdByUserId.isNotEmpty) {
      body['created_by_user_id'] = _createdByUserId;
    }
    try {
      final accessToken = await _getAccessToken?.call();
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (accessToken != null && accessToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $accessToken';
      }
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 201) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>?;
      if (data == null) return null;
      final shortUrl = data['short_url'] as String?;
      final shortCode = data['short_code'] as String?;
      if (shortUrl == null || shortUrl.isEmpty) return null;
      return CreateShortLinkResult(
        shortCode: shortCode ?? '',
        shortUrl: shortUrl,
      );
    } catch (_) {
      return null;
    }
  }
}

final shareLinkRepositoryProvider = Provider<ShareLinkRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  final auth = ref.watch(authStateProvider).value;
  final authStorage = ref.watch(authStorageProvider);
  final userId = auth?.user?.id;
  return ShareLinkRepository(
    baseUrl: config.shareLinkBaseUrl,
    createdByUserId: userId?.isNotEmpty == true ? userId : null,
    getAccessToken: authStorage.getAccessToken,
  );
});
