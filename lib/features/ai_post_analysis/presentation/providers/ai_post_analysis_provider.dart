import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/ai_post_analysis_repository.dart';
import '../../domain/entities/ai_post_analysis.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';

enum AiAnalysisPhase {
  idle,
  waitingForExport,
  uploading,
  submitting,
  polling,
  retrying,
  succeeded,
  failed,
  cancelled,
}

class AiPostAnalysisState {
  static const _unset = Object();

  final AiAnalysisPhase phase;
  final double uploadProgress;
  final String stageMessage;
  final String? error;
  final String? warning;
  final String? analysisJobId;
  final AiPostAnalysisData? data;
  final bool started;
  final int retryAttempt;

  const AiPostAnalysisState({
    this.phase = AiAnalysisPhase.idle,
    this.uploadProgress = 0,
    this.stageMessage = '',
    this.error,
    this.warning,
    this.analysisJobId,
    this.data,
    this.started = false,
    this.retryAttempt = 0,
  });

  bool get isTerminal =>
      phase == AiAnalysisPhase.succeeded ||
      phase == AiAnalysisPhase.failed ||
      phase == AiAnalysisPhase.cancelled;

  AiPostAnalysisState copyWith({
    AiAnalysisPhase? phase,
    double? uploadProgress,
    String? stageMessage,
    Object? error = _unset,
    Object? warning = _unset,
    Object? analysisJobId = _unset,
    AiPostAnalysisData? data,
    bool? started,
    int? retryAttempt,
  }) {
    return AiPostAnalysisState(
      phase: phase ?? this.phase,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      stageMessage: stageMessage ?? this.stageMessage,
      error: error == _unset ? this.error : error as String?,
      warning: warning == _unset ? this.warning : warning as String?,
      analysisJobId: analysisJobId == _unset
          ? this.analysisJobId
          : analysisJobId as String?,
      data: data ?? this.data,
      started: started ?? this.started,
      retryAttempt: retryAttempt ?? this.retryAttempt,
    );
  }
}

class AiPostAnalysisNotifier extends Notifier<AiPostAnalysisState> {
  int _runToken = 0;

  @override
  AiPostAnalysisState build() {
    ref.onDispose(() {
      _runToken++;
    });
    return const AiPostAnalysisState();
  }

  void markWaitingForExport() {
    if (state.started && !state.isTerminal) return;
    final base = state.isTerminal ? const AiPostAnalysisState() : state;
    state = base.copyWith(
      phase: AiAnalysisPhase.waitingForExport,
      stageMessage: 'Preparing your video',
      retryAttempt: 0,
    );
  }

  Future<void> startAnalysis({
    required File file,
    required PostFlowKind flowKind,
    double? latitude,
    double? longitude,
  }) async {
    if (state.started) return;
    final int token = ++_runToken;

    state = state.copyWith(
      started: true,
      phase: AiAnalysisPhase.uploading,
      uploadProgress: 0,
      stageMessage: 'Preparing your video',
      error: null,
      warning: null,
      analysisJobId: null,
      data: null,
      retryAttempt: 0,
    );

    final repo = ref.read(aiPostAnalysisRepositoryProvider);
    final result = await repo.analyzeVideo(
      file: file,
      flowKind: flowKind,
      latitude: latitude,
      longitude: longitude,
      clientRequestId: const Uuid().v4(),
      forceRerun: false,
      onUploadProgress: (progress, stage) {
        if (token != _runToken) return;
        state = state.copyWith(
          phase: AiAnalysisPhase.uploading,
          uploadProgress: progress,
          stageMessage: _friendlyUploadStage(stage),
        );
      },
      onStageChanged: (stage) {
        if (token != _runToken) return;
        setPolling();
      },
      onRetryScheduled: (delay, attempt) {
        if (token != _runToken) return;
        setRetrying(attempt: attempt);
      },
    );

    if (token != _runToken) return;

    if (result.isSuccess && result.data != null) {
      state = state.copyWith(
        phase: AiAnalysisPhase.succeeded,
        stageMessage: 'Ready for the next step',
        analysisJobId: result.data!.jobId,
        data: result.data!.analysis,
        retryAttempt: 0,
      );
    } else {
      state = state.copyWith(
        phase: AiAnalysisPhase.failed,
        error: result.error ?? 'AI analysis failed.',
        warning:
            'We need to finish preparing this video before posting. Please retry or go back to edit.',
      );
    }
  }

  void setSubmitting() {
    if (!state.started || state.isTerminal) return;
    state = state.copyWith(
      phase: AiAnalysisPhase.submitting,
      stageMessage: 'Sending your video',
    );
  }

  void setPolling() {
    if (!state.started || state.isTerminal) return;
    state = state.copyWith(
      phase: AiAnalysisPhase.polling,
      stageMessage: 'Looking through the details',
      retryAttempt: 0,
    );
  }

  void setRetrying({required int attempt}) {
    if (!state.started || state.isTerminal) return;
    state = state.copyWith(
      phase: AiAnalysisPhase.retrying,
      stageMessage: 'Finding a clear moment',
      retryAttempt: attempt,
    );
  }

  void cancel() {
    _runToken++;
    state = state.copyWith(
      phase: AiAnalysisPhase.cancelled,
      warning: 'Video preparation was cancelled. Run it again before posting.',
    );
  }

  void reset() {
    _runToken++;
    state = const AiPostAnalysisState();
  }

  Future<void> retry({
    required File file,
    required PostFlowKind flowKind,
    double? latitude,
    double? longitude,
  }) async {
    _runToken++;
    state = const AiPostAnalysisState();
    await startAnalysis(
      file: file,
      flowKind: flowKind,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

final aiPostAnalysisProvider =
    NotifierProvider<AiPostAnalysisNotifier, AiPostAnalysisState>(
      AiPostAnalysisNotifier.new,
    );

String _friendlyUploadStage(String stage) {
  final lower = stage.toLowerCase();
  if (lower.contains('preparing')) return 'Preparing your video';
  if (lower.contains('upload')) return 'Sending your video';
  if (lower.contains('analyz')) return 'Looking through the details';
  return 'Getting your video ready';
}
