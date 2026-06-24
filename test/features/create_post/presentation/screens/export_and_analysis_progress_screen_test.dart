import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import 'package:vihi/features/create_post/domain/entities/create_post_flow.dart';
import 'package:vihi/features/create_post/presentation/providers/video_export_provider.dart';
import 'package:vihi/features/create_post/presentation/screens/export_and_analysis_progress_screen.dart';

void main() {
  test('analysis layout uses compact metrics on small screens', () {
    final compact = aiAnalysisLayoutMetricsFor(const Size(360, 720));
    final regular = aiAnalysisLayoutMetricsFor(const Size(430, 930));

    expect(compact.compact, isTrue);
    expect(compact.horizontalPadding, lessThan(regular.horizontalPadding));
    expect(compact.titleFontSize, lessThan(regular.titleFontSize));
    expect(compact.mediaGlowSize, lessThan(regular.mediaGlowSize));
    expect(compact.mediaMinHeight, lessThan(regular.mediaMinHeight));
  });

  test('analysis layout uses tighter metrics on very small screens', () {
    final tight = aiAnalysisLayoutMetricsFor(const Size(340, 660));
    final compact = aiAnalysisLayoutMetricsFor(const Size(360, 720));

    expect(tight.tight, isTrue);
    expect(tight.toolbarHeight, lessThan(compact.toolbarHeight));
    expect(tight.titleFontSize, lessThan(compact.titleFontSize));
    expect(
      tight.noticeVerticalPadding,
      lessThan(compact.noticeVerticalPadding),
    );
    expect(tight.tipVerticalPadding, lessThan(compact.tipVerticalPadding));
  });

  test('analysis screen copy adapts for normal posts', () {
    final copy = aiAnalysisScreenCopyFor(
      PostFlowKind.normal,
      export: const VideoExportState(aiPreviewExporting: true),
      ai: const AiPostAnalysisState(phase: AiAnalysisPhase.uploading),
      hasError: false,
    );

    expect(copy.title, 'Getting your post ready');
    expect(copy.subtitle, contains('smart suggestions'));
    expect(copy.overlayMessages, contains('Finding caption ideas...'));
    expect(copy.overlayIcons, contains(Icons.edit_note_rounded));
    expect(copy.overlayIconAt(0), Icons.visibility_rounded);
    expect(copy.tipBody, contains('caption ideas'));
  });

  test('analysis screen copy adapts for gig posts', () {
    final copy = aiAnalysisScreenCopyFor(
      PostFlowKind.normal,
      export: const VideoExportState(),
      ai: const AiPostAnalysisState(phase: AiAnalysisPhase.polling),
      hasError: false,
    );

    expect(copy.title, 'Understanding your task');
    expect(copy.subtitle, contains('gig'));
    expect(copy.overlayMessages, contains('Spotting service details...'));
    expect(copy.overlayIcons, contains(Icons.construction_rounded));
    expect(copy.overlayIconAt(1), Icons.construction_rounded);
    expect(copy.tipBody, contains('service info'));
  });

  test('retry copy stays calm and non-technical', () {
    final copy = aiAnalysisScreenCopyFor(
      PostFlowKind.normal,
      export: const VideoExportState(),
      ai: const AiPostAnalysisState(phase: AiAnalysisPhase.retrying),
      hasError: false,
    );

    expect(copy.title, 'Finding a clear moment');
    expect(copy.subtitle, "We'll keep going automatically.");
    expect(copy.overlayMessages, contains('Almost back on track...'));
    expect(copy.overlayIconAt(2), Icons.restart_alt_rounded);
    expect(_allCopyText(copy), isNot(contains('resource exhausted')));
  });

  test('analysis screen overlay icons line up with rotating messages', () {
    final copies = [
      aiAnalysisScreenCopyFor(
        PostFlowKind.normal,
        export: const VideoExportState(),
        ai: const AiPostAnalysisState(phase: AiAnalysisPhase.polling),
        hasError: false,
      ),
      aiAnalysisScreenCopyFor(
        PostFlowKind.normal,
        export: const VideoExportState(),
        ai: const AiPostAnalysisState(phase: AiAnalysisPhase.polling),
        hasError: false,
      ),
      aiAnalysisScreenCopyFor(
        PostFlowKind.normal,
        export: const VideoExportState(),
        ai: const AiPostAnalysisState(phase: AiAnalysisPhase.retrying),
        hasError: false,
      ),
    ];

    for (final copy in copies) {
      expect(copy.overlayIcons, hasLength(copy.overlayMessages.length));
      expect(copy.overlayIcons.toSet(), hasLength(copy.overlayIcons.length));
    }
  });

  test(
    'analysis screen copy contains no progress or technical stage wording',
    () {
      final copies = [
        aiAnalysisScreenCopyFor(
          PostFlowKind.normal,
          export: const VideoExportState(aiPreviewExporting: true),
          ai: const AiPostAnalysisState(phase: AiAnalysisPhase.uploading),
          hasError: false,
        ),
        aiAnalysisScreenCopyFor(
          PostFlowKind.normal,
          export: const VideoExportState(),
          ai: const AiPostAnalysisState(phase: AiAnalysisPhase.polling),
          hasError: false,
        ),
        aiAnalysisScreenCopyFor(
          PostFlowKind.normal,
          export: const VideoExportState(),
          ai: const AiPostAnalysisState(phase: AiAnalysisPhase.retrying),
          hasError: false,
        ),
      ];

      for (final copy in copies) {
        final text = _allCopyText(copy);
        expect(text, isNot(contains('%')));
        expect(text, isNot(contains('Phase')));
        expect(text, isNot(contains('AI preview')));
        expect(text, isNot(contains('Polling')));
        expect(text, isNot(contains('Submitting')));
        expect(text, isNot(contains('Uploading')));
        expect(text, isNot(contains('resource exhausted')));
      }
    },
  );
}

String _allCopyText(AiAnalysisScreenCopy copy) {
  return [
    copy.title,
    copy.subtitle,
    ...copy.overlayMessages,
    copy.overlaySubtitle,
    copy.tipTitle,
    copy.tipBody,
  ].join('\n');
}
