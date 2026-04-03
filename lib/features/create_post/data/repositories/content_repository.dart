import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/content/v1/content.connect.client.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;

import '../../../../core/network/api_client.dart';

class ContentResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ContentResult.success(this.data) : error = null, isSuccess = true;

  ContentResult.failure(this.error) : data = null, isSuccess = false;
}

class ContentRepository {
  final connect.Transport _transport;

  ContentRepository(this._transport);

  ContentServiceClient get _client => ContentServiceClient(_transport);

  Future<ContentResult<contentv1.CreateContentDraftResponse>> createDraft({
    required contentv1.ContentType contentType,
    required String caption,
    List<String>? hashtags,
    List<String>? mentions,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
  }) async {
    try {
      final request = contentv1.CreateContentDraftRequest(
        contentType: contentType,
        visibility: contentv1.ContentVisibility.CONTENT_VISIBILITY_PUBLIC,
        caption: caption,
        hashtags: hashtags ?? const [],
        mentions: mentions ?? const [],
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
      final response = await _client.createContentDraft(request);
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
  }) async {
    try {
      final request = contentv1.UpdateContentRequest(
        contentId: contentId,
        caption: caption,
        hashtags: hashtags ?? const [],
        mentions: mentions ?? const [],
      );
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
      final response = await _client.publishContent(
        contentv1.PublishContentRequest(contentId: contentId),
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
        contentv1.GetContentRequest(contentId: contentId),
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
  return ContentRepository(transport);
});
