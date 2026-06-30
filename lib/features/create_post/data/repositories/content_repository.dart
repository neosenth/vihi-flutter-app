import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/content/v1/content.connect.client.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;

import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/transient_retry.dart';

class ContentResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ContentResult.success(this.data) : error = null, isSuccess = true;

  ContentResult.failure(this.error) : data = null, isSuccess = false;
}

class ContentRepository {
  final connect.Transport _transport;
  final String _sourceLocale;

  ContentRepository(
    this._transport, {
    String sourceLocale = defaultAppLocaleTag,
  }) : _sourceLocale = canonicalLocaleTagFromString(sourceLocale);

  ContentServiceClient get _client => ContentServiceClient(_transport);

  localizationv1.LocaleContext get _localeContext =>
      localizationv1.LocaleContext(locale: _sourceLocale);

  Future<ContentResult<contentv1.CreateContentDraftResponse>> createDraft({
    required contentv1.ContentType contentType,
    required String caption,
    List<String>? hashtags,
    List<String>? mentions,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
    String? aiAnalysisJobId,
    String? audioLocaleHint,
    double? audioLocaleConfidence,
    bool audioSpeechPresent = false,
    bool audioIsMixedLanguage = false,
    List<String>? audioLocaleAlternatives,
    String? clientRequestId,
    String? linkedPackageId,
  }) async {
    try {
      final request = contentv1.CreateContentDraftRequest(
        contentType: contentType,
        visibility: contentv1.ContentVisibility.CONTENT_VISIBILITY_PUBLIC,
        bodyText: caption,
        clientRequestId: (clientRequestId ?? '').trim(),
        linkedPackageId: (linkedPackageId ?? '').trim(),
        sourceLocale: _sourceLocale,
        hashtags: hashtags ?? const [],
        mentions: mentions ?? const [],
        aiAnalysisJobId: aiAnalysisJobId?.trim() ?? '',
        audioLocaleHint: audioLocaleHint?.trim() ?? '',
        audioLocaleConfidence: audioLocaleConfidence ?? 0,
        audioSpeechPresent: audioSpeechPresent,
        audioIsMixedLanguage: audioIsMixedLanguage,
        audioLocaleAlternatives: audioLocaleAlternatives ?? const [],
      );
      if (latitude != null ||
          longitude != null ||
          locationName != null ||
          placeId != null) {
        request.location = contentv1.ContentLocation(
          latitude: latitude ?? 0,
          longitude: longitude ?? 0,
          placeName: locationName ?? '',
          placeId: placeId ?? '',
        );
      }
      // With clientRequestId set, the server dedups so this retry is safe: a
      // dropped response no longer leaves an orphaned draft / forces a restart.
      final response = await retryTransient(
        () => _client.createContentDraft(request),
      );
      return ContentResult.success(response);
    } on connect.ConnectException catch (e) {
      return ContentResult.failure(e.message);
    } catch (e) {
      return ContentResult.failure(e.toString());
    }
  }

  Future<ContentResult<contentv1.UpdateContentResponse>> updateContent({
    required String contentId,
    required String caption,
    List<String>? hashtags,
    List<String>? mentions,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
    bool clearLocation = false,
    String? aiAnalysisJobId,
    String? audioLocaleHint,
    double? audioLocaleConfidence,
    bool? audioSpeechPresent,
    bool? audioIsMixedLanguage,
    List<String>? audioLocaleAlternatives,
  }) async {
    try {
      final request = contentv1.UpdateContentRequest(
        contentId: contentId,
        bodyText: caption,
        sourceLocale: _sourceLocale,
        hashtags: hashtags ?? const [],
        mentions: mentions ?? const [],
      );
      if (aiAnalysisJobId != null) {
        request.aiAnalysisJobId = aiAnalysisJobId.trim();
      }
      if (audioLocaleHint != null) {
        request.audioLocaleHint = audioLocaleHint.trim();
      }
      if (audioLocaleConfidence != null) {
        request.audioLocaleConfidence = audioLocaleConfidence;
      }
      if (audioSpeechPresent != null) {
        request.audioSpeechPresent = audioSpeechPresent;
      }
      if (audioIsMixedLanguage != null) {
        request.audioIsMixedLanguage = audioIsMixedLanguage;
      }
      if (audioLocaleAlternatives != null) {
        request.audioLocaleAlternatives.addAll(audioLocaleAlternatives);
      }
      request.clearLocation_7 = clearLocation;
      if (!clearLocation &&
          (latitude != null ||
              longitude != null ||
              locationName != null ||
              placeId != null)) {
        request.location = contentv1.ContentLocation(
          latitude: latitude ?? 0,
          longitude: longitude ?? 0,
          placeName: locationName ?? '',
          placeId: placeId ?? '',
        );
      }
      final response = await _client.updateContent(request);
      return ContentResult.success(response);
    } on connect.ConnectException catch (e) {
      return ContentResult.failure(e.message);
    } catch (e) {
      return ContentResult.failure(e.toString());
    }
  }

  Future<ContentResult<contentv1.PublishContentResponse>> publishContent(
    String contentId,
  ) async {
    try {
      // Publishing an already-published content is idempotent, so retry on a
      // transient connection drop rather than failing the whole post.
      final response = await retryTransient(
        () => _client.publishContent(
          contentv1.PublishContentRequest(contentId: contentId),
        ),
      );
      return ContentResult.success(response);
    } on connect.ConnectException catch (e) {
      return ContentResult.failure(e.message);
    } catch (e) {
      return ContentResult.failure(e.toString());
    }
  }

  Future<ContentResult<contentv1.GetContentResponse>> getContent(
    String contentId,
  ) async {
    try {
      final response = await _client.getContent(
        contentv1.GetContentRequest(
          contentId: contentId,
          localeContext: _localeContext,
        ),
      );
      return ContentResult.success(response);
    } on connect.ConnectException catch (e) {
      return ContentResult.failure(e.message);
    } catch (e) {
      return ContentResult.failure(e.toString());
    }
  }

  Future<ContentResult<contentv1.ArchiveContentResponse>> archiveContent(
    String contentId,
  ) async {
    try {
      final response = await _client.archiveContent(
        contentv1.ArchiveContentRequest(contentId: contentId),
      );
      return ContentResult.success(response);
    } on connect.ConnectException catch (e) {
      return ContentResult.failure(e.message);
    } catch (e) {
      return ContentResult.failure(e.toString());
    }
  }
}

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final locale = canonicalLocaleTag(ref.watch(currentLocaleProvider));
  return ContentRepository(transport, sourceLocale: locale);
});
