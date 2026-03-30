import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VideoCaptionsState {
  final bool isEnabled;
  final String selectedLanguage;

  VideoCaptionsState({
    this.isEnabled = true,
    this.selectedLanguage = 'English (Default)',
  });

  VideoCaptionsState copyWith({bool? isEnabled, String? selectedLanguage}) {
    return VideoCaptionsState(
      isEnabled: isEnabled ?? this.isEnabled,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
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

  void setLanguage(String language) {
    state = state.copyWith(selectedLanguage: language);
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
