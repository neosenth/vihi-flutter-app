import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/ai_post_analysis_repository.dart';
import '../../domain/entities/ai_post_analysis.dart';

enum AiAnalysisPhase {
  idle,
  waitingForExport,
  uploading,
  submitting,
  polling,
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
  final String? gigId;
  final AiPostAnalysisData? data;
  final bool started;

  const AiPostAnalysisState({
    this.phase = AiAnalysisPhase.idle,
    this.uploadProgress = 0,
    this.stageMessage = '',
    this.error,
    this.warning,
    this.gigId,
    this.data,
    this.started = false,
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
    Object? gigId = _unset,
    AiPostAnalysisData? data,
    bool? started,
  }) {
    return AiPostAnalysisState(
      phase: phase ?? this.phase,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      stageMessage: stageMessage ?? this.stageMessage,
      error: error == _unset ? this.error : error as String?,
      warning: warning == _unset ? this.warning : warning as String?,
      gigId: gigId == _unset ? this.gigId : gigId as String?,
      data: data ?? this.data,
      started: started ?? this.started,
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
    if (state.started || state.isTerminal) return;
    state = state.copyWith(
      phase: AiAnalysisPhase.waitingForExport,
      stageMessage: 'Preparing AI export',
    );
  }

  Future<void> startAnalysis({
    required File file,
    double? latitude,
    double? longitude,
  }) async {
    if (state.started) return;
    final int token = ++_runToken;

    state = state.copyWith(
      started: true,
      phase: AiAnalysisPhase.uploading,
      uploadProgress: 0,
      stageMessage: 'Uploading AI video',
      error: null,
      warning: null,
      gigId: null,
      data: null,
    );

    final repo = ref.read(aiPostAnalysisRepositoryProvider);
    final result = await repo.analyzeVideo(
      file: file,
      latitude: latitude,
      longitude: longitude,
      clientRequestId: const Uuid().v4(),
      forceRerun: false,
      onUploadProgress: (progress, stage) {
        if (token != _runToken) return;
        state = state.copyWith(
          phase: AiAnalysisPhase.uploading,
          uploadProgress: progress,
          stageMessage: stage,
        );
      },
      onStageChanged: (stage) {
        if (token != _runToken) return;
        if (stage.contains('Submitting')) {
          setSubmitting();
          return;
        }
        setPolling();
      },
    );

    if (token != _runToken) return;

    if (result.isSuccess && result.data != null) {
      state = state.copyWith(
        phase: AiAnalysisPhase.succeeded,
        stageMessage: 'AI analysis complete',
        gigId: result.data!.gigId,
        data: result.data!.analysis,
      );
    } else {
      state = state.copyWith(
        phase: AiAnalysisPhase.failed,
        error: result.error ?? 'AI analysis failed.',
        warning:
            'AI analysis did not complete. You can retry or continue with manual details.',
      );
    }
  }

  void setSubmitting() {
    if (!state.started || state.isTerminal) return;
    state = state.copyWith(
      phase: AiAnalysisPhase.submitting,
      stageMessage: 'Submitting AI analysis gig',
    );
  }

  void setPolling() {
    if (!state.started || state.isTerminal) return;
    state = state.copyWith(
      phase: AiAnalysisPhase.polling,
      stageMessage: 'Analyzing your video',
    );
  }

  void cancel() {
    _runToken++;
    state = state.copyWith(
      phase: AiAnalysisPhase.cancelled,
      warning: 'AI analysis cancelled. Continue with manual details.',
    );
  }

  void reset() {
    _runToken++;
    state = const AiPostAnalysisState();
  }

  Future<void> retry({
    required File file,
    double? latitude,
    double? longitude,
  }) async {
    _runToken++;
    state = const AiPostAnalysisState();
    await startAnalysis(file: file, latitude: latitude, longitude: longitude);
  }
}

final aiPostAnalysisProvider =
    NotifierProvider<AiPostAnalysisNotifier, AiPostAnalysisState>(
      AiPostAnalysisNotifier.new,
    );
