import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/content_presentation_override.dart';

/// Local presentation overrides keyed by content ID for metadata edits that
/// should reflect immediately on playback surfaces.
class ContentPresentationOverridesNotifier
    extends Notifier<Map<String, ContentPresentationOverride>> {
  @override
  Map<String, ContentPresentationOverride> build() => {};

  void setOverride(String contentId, ContentPresentationOverride override) {
    final key = contentId.trim();
    if (key.isEmpty) return;
    final previous = state[key];
    state = {
      ...state,
      key: previous == null ? override : previous.merge(override),
    };
  }

  void clearOverride(String contentId) {
    final key = contentId.trim();
    if (key.isEmpty || !state.containsKey(key)) return;
    final next = {...state};
    next.remove(key);
    state = next;
  }

  void clearAll() {
    if (state.isEmpty) return;
    state = {};
  }
}

final contentPresentationOverridesProvider =
    NotifierProvider<
      ContentPresentationOverridesNotifier,
      Map<String, ContentPresentationOverride>
    >(ContentPresentationOverridesNotifier.new);
