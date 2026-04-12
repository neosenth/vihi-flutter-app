import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

import '../../../../core/config/app_config.dart';
import '../../../interaction/data/repositories/interaction_repository.dart';
import '../../../interaction/data/repositories/share_link_repository.dart';
import '../content_interaction_overrides.dart';

enum ShareableItemKind { content, profile }

@immutable
class ShareableItem {
  const ShareableItem._({
    required this.kind,
    required this.primaryId,
    this.username,
  });

  const ShareableItem.content({required String contentId})
    : this._(kind: ShareableItemKind.content, primaryId: contentId);

  const ShareableItem.profile({
    required String userId,
    required String username,
  }) : this._(
         kind: ShareableItemKind.profile,
         primaryId: userId,
         username: username,
       );

  final ShareableItemKind kind;
  final String primaryId;
  final String? username;

  String get contentId => kind == ShareableItemKind.content ? primaryId : '';
  String get userId => kind == ShareableItemKind.profile ? primaryId : '';
}

class ShareLinkResolver {
  ShareLinkResolver({
    required this.item,
    required this.config,
    required this.shareLinkRepository,
    required this.interactionRepository,
    required this.contentOverrides,
  });

  final ShareableItem item;
  final AppConfig config;
  final ShareLinkRepository shareLinkRepository;
  final InteractionRepository interactionRepository;
  final ContentInteractionOverridesNotifier contentOverrides;

  Future<String>? _resolvedUrlFuture;

  Future<String> resolve() {
    final existing = _resolvedUrlFuture;
    if (existing != null) {
      return existing;
    }
    final future = _resolveInternal();
    _resolvedUrlFuture = future;
    return future;
  }

  Future<String> _resolveInternal() async {
    switch (item.kind) {
      case ShareableItemKind.content:
        return _resolveContentLink();
      case ShareableItemKind.profile:
        return _resolveProfileLink();
    }
  }

  String _shareBaseUrl() {
    final base = config.shareLinkBaseUrl.trim();
    if (base.endsWith('/')) {
      return base.substring(0, base.length - 1);
    }
    return base;
  }

  Future<String> _resolveContentLink() async {
    final contentId = item.contentId.trim();
    final fallbackUrl = '${_shareBaseUrl()}/v/$contentId';

    if (contentId.isEmpty) {
      return fallbackUrl;
    }

    var canonicalUrl = fallbackUrl;
    final shareResult = await interactionRepository.shareContent(
      contentId,
      platform: iv1.SharePlatform.SHARE_PLATFORM_COPY_LINK,
    );
    if (shareResult.isSuccess && shareResult.data != null) {
      final data = shareResult.data!;
      if (data.shareCount != null) {
        contentOverrides.setShareCount(contentId, data.shareCount!);
      }
      if (data.shareUrl != null && data.shareUrl!.trim().isNotEmpty) {
        canonicalUrl = data.shareUrl!.trim();
      }
    }

    final short = await shareLinkRepository.createShortLink(contentId);
    final shortUrl = short?.shortUrl.trim();
    if (shortUrl != null && shortUrl.isNotEmpty) {
      return shortUrl;
    }
    return canonicalUrl;
  }

  Future<String> _resolveProfileLink() async {
    final username = (item.username ?? '').trim();
    final fallbackUrl = '${_shareBaseUrl()}/u/${Uri.encodeComponent(username)}';
    final userId = item.userId.trim();
    if (userId.isEmpty) {
      return fallbackUrl;
    }
    final short = await shareLinkRepository.createProfileShortLink(userId);
    final shortUrl = short?.shortUrl.trim();
    if (shortUrl != null && shortUrl.isNotEmpty) {
      return shortUrl;
    }
    return fallbackUrl;
  }
}

final shareLinkResolverFactoryProvider = Provider.family<
  ShareLinkResolver,
  ShareableItem
>((ref, item) {
  return ShareLinkResolver(
    item: item,
    config: ref.read(appConfigProvider),
    shareLinkRepository: ref.read(shareLinkRepositoryProvider),
    interactionRepository: ref.read(interactionRepositoryProvider),
    contentOverrides: ref.read(contentInteractionOverridesProvider.notifier),
  );
});
