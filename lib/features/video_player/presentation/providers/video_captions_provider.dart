import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/cache/app_media_cache_manager.dart';
import '../../../../core/l10n/locale_codes.dart';
import '../../../../core/network/media_cdn_config.dart';
import '../../../../core/util/safe_url.dart';
import '../../../feed/domain/feed_content.dart';

class VideoCaptionsState {
  final bool isEnabled;
  final String selectedLocale;

  VideoCaptionsState({this.isEnabled = true, String selectedLocale = ''})
    : selectedLocale = _normalizeLocaleTag(selectedLocale);

  bool get isAutoSelecting => selectedLocale.trim().isEmpty;

  String effectiveSelectedLocale(
    String appLocale,
    List<VideoCaptionTrack> tracks,
  ) {
    if (tracks.isEmpty) return '';
    final manual = selectedLocale.trim().toLowerCase();
    if (manual.isNotEmpty) {
      for (final track in tracks) {
        if (_sameLocaleTag(track.locale, manual)) {
          return track.locale;
        }
      }
      for (final track in tracks) {
        if (_sameLanguage(track.locale, manual)) {
          return track.locale;
        }
      }
    }
    final target = _normalizeLocaleTag(appLocale);
    if (target.isNotEmpty) {
      for (final track in tracks) {
        if (_sameLocaleTag(track.locale, target)) {
          return track.locale;
        }
      }
      for (final track in tracks) {
        if (_sameLanguage(track.locale, target)) {
          return track.locale;
        }
      }
    }
    for (final track in tracks) {
      if (track.isSource) {
        return track.locale;
      }
    }
    return tracks.first.locale;
  }

  VideoCaptionsState copyWith({bool? isEnabled, String? selectedLocale}) {
    return VideoCaptionsState(
      isEnabled: isEnabled ?? this.isEnabled,
      selectedLocale: selectedLocale ?? this.selectedLocale,
    );
  }
}

class VideoCaptionsNotifier extends Notifier<VideoCaptionsState> {
  @override
  VideoCaptionsState build() {
    return VideoCaptionsState();
  }

  void toggleEnabled(bool value) {
    state = state.copyWith(isEnabled: value);
  }

  void setLocale(String locale) {
    state = state.copyWith(selectedLocale: _normalizeLocaleTag(locale));
  }

  void setLanguage(String language) {
    setLocale(language);
  }

  void useAutoSelection() {
    state = state.copyWith(selectedLocale: '');
  }
}

final videoCaptionsProvider =
    NotifierProvider<VideoCaptionsNotifier, VideoCaptionsState>(
      VideoCaptionsNotifier.new,
    );

class CaptionSegment {
  final double start;
  final double end;
  final String text;

  CaptionSegment({required this.start, required this.end, required this.text});

  factory CaptionSegment.fromJson(Map<String, dynamic> json) {
    return CaptionSegment(
      start: (json['start'] as num).toDouble(),
      end: (json['end'] as num).toDouble(),
      text: json['text'] as String,
    );
  }
}

const Map<String, String> mockCaptionsData = {
  'English (Default)': '''
[
  {"start": 0.0, "end": 2.5, "text": "Five times the money? I had fun today."},
  {"start": 2.5, "end": 5.0, "text": "So here is your menu."},
  {"start": 5.0, "end": 10.0, "text": "Can I help you finding what you need?"}
]
''',
  'हिंदी': '''
[
  {"start": 0.0, "end": 2.5, "text": "पांच गुना पैसे? आज तो मेरे मजे आ गए।"},
  {"start": 2.5, "end": 5.0, "text": "तो ये रहा आपका मेन्यू"},
  {"start": 5.0, "end": 10.0, "text": "क्या मैं आपकी मदद कर सकता हूँ?"}
]
''',
  'தமிழ்': '''
[
  {"start": 0.0, "end": 2.5, "text": "ஐந்து மடங்கு பணம்? இன்று எனக்கு மகிழ்ச்சியாக உள்ளது."},
  {"start": 2.5, "end": 5.0, "text": "எனவே இங்கே உங்கள் மெனு"},
  {"start": 5.0, "end": 10.0, "text": "உங்களுக்கு என்ன தேவை?"}
]
''',
  'తెలుగు': '''
[
  {"start": 0.0, "end": 2.5, "text": "ఐదు రెట్లు డబ్బు? ఈ రోజు నాకు చాలా ఆనందంగా ఉంది."},
  {"start": 2.5, "end": 5.0, "text": "ఇదిగో మీ మెను"},
  {"start": 5.0, "end": 10.0, "text": "మీకు ఏమి కావాలి?"}
]
''',
  'বাংলা': '''
[
  {"start": 0.0, "end": 2.5, "text": "পাঁচ গুণ টাকা? আজ আমার মজা হয়ে গেল।"},
  {"start": 2.5, "end": 5.0, "text": "তাহলে এই আপনার মেনু"},
  {"start": 5.0, "end": 10.0, "text": "আপনার কী দরকার?"}
]
''',
  'मराठी': '''
[
  {"start": 0.0, "end": 2.5, "text": "पाच पट पैसे? आज तर मला मजा आली."},
  {"start": 2.5, "end": 5.0, "text": "तर हा आहे तुमचा मेनू"},
  {"start": 5.0, "end": 10.0, "text": "तुम्हाला काय पाहिजे आहे?"}
]
''',
  'Auto-translate': '''
[
  {"start": 0.0, "end": 2.5, "text": "[Auto-translation] Five times the money..."},
  {"start": 2.5, "end": 5.0, "text": "[Auto-translation] Here is your menu..."},
  {"start": 5.0, "end": 10.0, "text": "[Auto-translation] Helping you out..."}
]
''',
};

final Map<String, List<CaptionSegment>> _parsedMockSegmentsCache = {};
const int _maxCaptionTrackBytes = 2 * 1024 * 1024;

final captionTrackSegmentsProvider = FutureProvider.autoDispose
    .family<List<CaptionSegment>, String>((ref, url) async {
      final safeUrl = SafeUrl.sanitizeNetworkUrl(url);
      if (safeUrl == null) {
        return const <CaptionSegment>[];
      }
      final uri = Uri.parse(safeUrl);
      final response = await fetchCaptionTrackResponse(
        uri,
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const <CaptionSegment>[];
      }
      if (response.bodyBytes.length > _maxCaptionTrackBytes) {
        return const <CaptionSegment>[];
      }
      return parseWebVtt(utf8.decode(response.bodyBytes, allowMalformed: true));
    });

Future<http.Response> fetchCaptionTrackResponse(Uri uri) async {
  final isCdn = isAllowedMediaCdnHost(uri.host);
  var response = await http.get(uri, headers: captionTrackRequestHeaders(uri));
  if (isCdn &&
      (response.statusCode == 401 || response.statusCode == 403) &&
      MediaTokenAccessor.onTokenExpired != null) {
    await MediaTokenAccessor.onTokenExpired!();
    response = await http.get(uri, headers: captionTrackRequestHeaders(uri));
  }
  return response;
}

Map<String, String>? captionTrackRequestHeaders(Uri uri) {
  if (!isAllowedMediaCdnHost(uri.host)) {
    return null;
  }
  final token = MediaTokenAccessor.currentToken;
  if (token == null || token.isEmpty) {
    return null;
  }
  return {'Cookie': 'vihi_media_token=$token'};
}

String _normalizeLocaleTag(String locale) {
  return canonicalLocaleTagOrEmpty(locale);
}

String _languageCode(String locale) {
  final normalized = _normalizeLocaleTag(locale);
  if (normalized.isEmpty) return '';
  return normalized.split('-').first;
}

bool _sameLocaleTag(String a, String b) {
  final left = _normalizeLocaleTag(a);
  final right = _normalizeLocaleTag(b);
  return left.isNotEmpty && right.isNotEmpty && left == right;
}

bool _sameLanguage(String a, String b) {
  final left = _languageCode(a);
  final right = _languageCode(b);
  return left.isNotEmpty && right.isNotEmpty && left == right;
}

List<CaptionSegment> parseWebVtt(String input) {
  final lines = const LineSplitter().convert(input.replaceAll('\r\n', '\n'));
  final segments = <CaptionSegment>[];
  var index = 0;
  while (index < lines.length) {
    final line = lines[index].trim();
    if (line.isEmpty || line == 'WEBVTT' || line.startsWith('NOTE')) {
      index++;
      continue;
    }
    var timingLine = line;
    if (!timingLine.contains('-->') && index + 1 < lines.length) {
      index++;
      timingLine = lines[index].trim();
    }
    if (!timingLine.contains('-->')) {
      index++;
      continue;
    }
    final parts = timingLine.split('-->');
    final start = _parseVttTimestamp(parts.first.trim());
    final end = _parseVttTimestamp(
      parts.last.trim().split(RegExp(r'\s+')).first,
    );
    index++;
    final textLines = <String>[];
    while (index < lines.length && lines[index].trim().isNotEmpty) {
      textLines.add(lines[index].trim());
      index++;
    }
    if (start != null && end != null && textLines.isNotEmpty) {
      segments.add(
        CaptionSegment(
          start: start.inMilliseconds / 1000.0,
          end: end.inMilliseconds / 1000.0,
          text: textLines.join('\n'),
        ),
      );
    }
  }
  return segments;
}

Duration? _parseVttTimestamp(String value) {
  final match = RegExp(
    r'^(?:(\d{2,}):)?(\d{2}):(\d{2})[.,](\d{3})$',
  ).firstMatch(value);
  if (match == null) return null;
  final hours = int.tryParse(match.group(1) ?? '0') ?? 0;
  final minutes = int.tryParse(match.group(2) ?? '0') ?? 0;
  final seconds = int.tryParse(match.group(3) ?? '0') ?? 0;
  final milliseconds = int.tryParse(match.group(4) ?? '0') ?? 0;
  return Duration(
    hours: hours,
    minutes: minutes,
    seconds: seconds,
    milliseconds: milliseconds,
  );
}

String getCaptionForSegments(List<CaptionSegment> segments, Duration position) {
  final currentTime = position.inMilliseconds / 1000.0;
  final segment = segments.cast<CaptionSegment?>().firstWhere(
    (s) => s != null && currentTime >= s.start && currentTime <= s.end,
    orElse: () => null,
  );
  return segment?.text ?? '';
}

/// Returns a caption based on the current video position using a JSON payload.
String getBuildingCaption(
  String fullText,
  Duration position,
  Duration duration,
  String selectedLanguage,
) {
  if (!_parsedMockSegmentsCache.containsKey(selectedLanguage)) {
    // Fallback to English if language is missing mock data
    final jsonStr =
        mockCaptionsData[selectedLanguage] ??
        mockCaptionsData['English (Default)']!;
    final List<dynamic> parsed = jsonDecode(jsonStr);
    _parsedMockSegmentsCache[selectedLanguage] = parsed
        .map((e) => CaptionSegment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  final segments = _parsedMockSegmentsCache[selectedLanguage]!;
  final currentTime = position.inMilliseconds / 1000.0;

  // Find the exact JSON segment for the current timestamp
  final segment = segments.firstWhere(
    (s) => currentTime >= s.start && currentTime <= s.end,
    orElse: () => CaptionSegment(start: 0, end: 0, text: ''),
  );

  return segment.text;
}
