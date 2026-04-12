import 'package:connectrpc/connect.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/core/config/app_config.dart';
import 'package:vihi/features/interaction/data/repositories/interaction_repository.dart';
import 'package:vihi/features/interaction/data/repositories/share_link_repository.dart';
import 'package:vihi/features/interaction/presentation/content_interaction_overrides.dart';
import 'package:vihi/features/interaction/presentation/share/share_link_resolver.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeInteractionRepository extends InteractionRepository {
  _FakeInteractionRepository() : super(_NoopTransport());

  ShareResult nextResult = const ShareResult(success: true);

  @override
  Future<InteractionResult<ShareResult>> shareContent(
    String contentId, {
    dynamic platform,
  }) async {
    return InteractionResult.success(nextResult);
  }
}

class _FakeShareLinkRepository extends ShareLinkRepository {
  _FakeShareLinkRepository() : super(baseUrl: 'https://vihi.neosenth.com');

  CreateShortLinkResult? contentShortLink;
  CreateShortLinkResult? profileShortLink;

  @override
  Future<CreateShortLinkResult?> createShortLink(String contentId) async {
    return contentShortLink;
  }

  @override
  Future<CreateShortLinkResult?> createProfileShortLink(String userId) async {
    return profileShortLink;
  }
}

void main() {
  late ProviderContainer container;
  late ContentInteractionOverridesNotifier overrides;
  late _FakeInteractionRepository interactionRepository;
  late _FakeShareLinkRepository shareLinkRepository;

  setUp(() {
    container = ProviderContainer();
    overrides = container.read(contentInteractionOverridesProvider.notifier);
    interactionRepository = _FakeInteractionRepository();
    shareLinkRepository = _FakeShareLinkRepository();
  });

  tearDown(() {
    container.dispose();
  });

  test('content shares prefer resolved short links and update share count', () async {
    interactionRepository.nextResult = const ShareResult(
      success: true,
      shareCount: 9,
      shareUrl: 'https://vihi.neosenth.com/v/content-1',
    );
    shareLinkRepository.contentShortLink = const CreateShortLinkResult(
      shortCode: 'abc123',
      shortUrl: 'https://vihi.neosenth.com/s/abc123',
    );

    final resolver = ShareLinkResolver(
      item: const ShareableItem.content(contentId: 'content-1'),
      config: AppConfig.development,
      shareLinkRepository: shareLinkRepository,
      interactionRepository: interactionRepository,
      contentOverrides: overrides,
    );

    final resolved = await resolver.resolve();

    expect(resolved, 'https://vihi.neosenth.com/s/abc123');
    expect(
      container.read(contentInteractionOverridesProvider)['content-1']?.shareCount,
      9,
    );
  });

  test('content shares fall back to canonical share url when short link fails', () async {
    interactionRepository.nextResult = const ShareResult(
      success: true,
      shareUrl: 'https://vihi.neosenth.com/v/content-2?from=share',
    );

    final resolver = ShareLinkResolver(
      item: const ShareableItem.content(contentId: 'content-2'),
      config: AppConfig.development,
      shareLinkRepository: shareLinkRepository,
      interactionRepository: interactionRepository,
      contentOverrides: overrides,
    );

    final resolved = await resolver.resolve();

    expect(resolved, 'https://vihi.neosenth.com/v/content-2?from=share');
  });

  test('profile shares fall back to username route when short link is unavailable', () async {
    final resolver = ShareLinkResolver(
      item: const ShareableItem.profile(
        userId: 'user-9',
        username: 'rahul.singh',
      ),
      config: AppConfig.development,
      shareLinkRepository: shareLinkRepository,
      interactionRepository: interactionRepository,
      contentOverrides: overrides,
    );

    final resolved = await resolver.resolve();

    expect(resolved, 'https://dev.vihi.neosenth.com/u/rahul.singh');
  });
}
