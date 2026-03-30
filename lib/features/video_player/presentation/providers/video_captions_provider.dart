import 'package:flutter_riverpod/flutter_riverpod.dart';

class VideoCaptionsState {
  final bool isEnabled;
  final String selectedLanguage;

  VideoCaptionsState({
    this.isEnabled = true,
    this.selectedLanguage = 'English (Default)',
  });

  VideoCaptionsState copyWith({
    bool? isEnabled,
    String? selectedLanguage,
  }) {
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

/// Returns a "building" caption based on time.
String getBuildingCaption(String fullText, double progress) {
  if (fullText.isEmpty) return '';
  
  final words = fullText.split(' ');
  if (words.isEmpty) return '';
  
  // Calculate how many words to show based on progress (0.0 to 1.0)
  int wordsToShow = (words.length * progress).floor();
  
  // Always show at least one word if progress > 0
  if (progress > 0 && wordsToShow == 0) wordsToShow = 1;
  if (wordsToShow > words.length) wordsToShow = words.length;
  
  return words.take(wordsToShow).join(' ');
}
