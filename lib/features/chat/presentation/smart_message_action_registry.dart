import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../job/data/repositories/job_repository.dart';
import '../../job/presentation/providers/job_providers.dart';
import '../domain/entities/chat_message.dart';
import 'providers/chat_job_ribbon_provider.dart';
import '../../../shared/models/smart_message_payload.dart';

class SmartMessageActionContext {
  const SmartMessageActionContext({
    required this.context,
    required this.ref,
    required this.message,
    required this.payload,
    required this.peerDisplayName,
    required this.conversationId,
    required this.showHireDialog,
    required this.showRatingDialog,
    required this.showHappyCodeDialog,
    this.reloadMessagesCallback,
  });

  final BuildContext context;
  final WidgetRef ref;
  final ChatMessage message;
  final SmartMessagePayloadV1 payload;
  final String peerDisplayName;
  final String? conversationId;
  final Future<void> Function(String? bidId) showHireDialog;
  final Future<void> Function(String? jobId) showRatingDialog;
  final Future<void> Function(String jobId) showHappyCodeDialog;
  final Future<void> Function()? reloadMessagesCallback;

  String? hook(String key) {
    final value =
        payload.dataHooks[key] ?? payload.raw[key] ?? message.data?[key];
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  Future<void> reloadMessages() async {
    await reloadMessagesCallback?.call();
  }

  void invalidateJobViews(String jobId) {
    if (conversationId != null) {
      ref.invalidate(chatJobRibbonProvider(conversationId));
    }
    ref.invalidate(jobDetailProvider(jobId));
    ref.invalidate(jobBidsProvider(jobId));
    ref.invalidate(myBidsProvider);
    ref.invalidate(bidQuotaProvider);
  }
}

typedef SmartActionHandler =
    Future<void> Function(SmartMessageActionContext context);

class SmartMessageActionRegistry {
  static final Map<String, SmartActionHandler> _handlers =
      <String, SmartActionHandler>{
        'OPEN_JOB': _openJob,
        'OPEN_RATING_SHEET': _openRatingSheet,
        'OPEN_COMPLETE_JOB_WITH_CODE_SHEET': _openCompleteWithCodeSheet,
        'OPEN_RATING_DETAIL': _openRatingDetail,
        'ACKNOWLEDGE_HIRE': _acknowledgeHire,
        'ISSUE_HAPPY_CODE': _issueHappyCode,
        'FETCH_HAPPY_CODE_FOR_POSTER': _fetchHappyCodeForPoster,
        'REGENERATE_HAPPY_CODE': _regenerateHappyCode,
        'RESEND_HAPPY_CODE_PUSH': _resendHappyCode,
        'ACCEPT_BID': _acceptBid,
        'DENY_BID': _rejectBid,
        'REJECT_BID': _rejectBid,
        'HIRE_BIDDER': _hireBidder,
        'HIRE': _hireBidder,
      };

  static bool isAllowed(String actionId) =>
      _handlers.containsKey(actionId.trim().toUpperCase());

  static Future<bool> dispatch(
    String actionId,
    SmartMessageActionContext context,
  ) async {
    final normalized = actionId.trim().toUpperCase();
    final handler = _handlers[normalized];
    if (handler == null) return false;
    await handler(context);
    return true;
  }

  static Future<void> _openJob(SmartMessageActionContext context) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    context.context.push(AppRoutes.jobDetailWith(jobId));
  }

  static Future<void> _openRatingSheet(
    SmartMessageActionContext context,
  ) async {
    await context.showRatingDialog(context.hook('job_id'));
  }

  static Future<void> _openCompleteWithCodeSheet(
    SmartMessageActionContext context,
  ) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    await context.showHappyCodeDialog(jobId);
  }

  static Future<void> _acknowledgeHire(
    SmartMessageActionContext context,
  ) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .acknowledgeHire(jobId);
    if (!context.context.mounted) return;
    if (result.isSuccess) {
      context.invalidateJobViews(jobId);
      await context.reloadMessages();
      if (!context.context.mounted) return;
      AppSnackbar.show(context.context, message: 'Hire acknowledged');
      return;
    }
    AppSnackbar.show(
      context.context,
      message: result.error ?? 'Failed to acknowledge hire',
    );
  }

  static Future<void> _issueHappyCode(SmartMessageActionContext context) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .issueHappyCode(jobId);
    if (!context.context.mounted) return;
    if (result.isSuccess) {
      context.invalidateJobViews(jobId);
      await context.reloadMessages();
      if (!context.context.mounted) return;
      final code = result.data?.happyCode ?? '';
      AppSnackbar.show(
        context.context,
        message: code.isEmpty ? 'Happy code issued' : 'Happy code: $code',
      );
      return;
    }
    AppSnackbar.show(
      context.context,
      message: result.error ?? 'Failed to issue happy code',
    );
  }

  static Future<void> _fetchHappyCodeForPoster(
    SmartMessageActionContext context,
  ) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .getHappyCodeForPoster(jobId);
    if (!context.context.mounted) return;
    if (!result.isSuccess || (result.data?.happyCode ?? '').isEmpty) {
      AppSnackbar.show(
        context.context,
        message: result.error ?? 'Happy code not available',
      );
      return;
    }
    final code = result.data!.happyCode;
    await showDialog<void>(
      context: context.context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Happy Code'),
        content: Text(
          code,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
      ),
    );
  }

  static Future<void> _regenerateHappyCode(
    SmartMessageActionContext context,
  ) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .regenerateHappyCode(jobId);
    if (!context.context.mounted) return;
    if (result.isSuccess) {
      context.invalidateJobViews(jobId);
      await context.reloadMessages();
      if (!context.context.mounted) return;
      AppSnackbar.show(context.context, message: 'Happy code regenerated');
      return;
    }
    AppSnackbar.show(
      context.context,
      message: result.error ?? 'Failed to regenerate happy code',
    );
  }

  static Future<void> _resendHappyCode(
    SmartMessageActionContext context,
  ) async {
    final jobId = context.hook('job_id');
    if (jobId == null || jobId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .resendHappyCode(jobId);
    if (!context.context.mounted) return;
    if (result.isSuccess) {
      context.invalidateJobViews(jobId);
      await context.reloadMessages();
      if (!context.context.mounted) return;
      AppSnackbar.show(context.context, message: 'Prompt resent');
      return;
    }
    AppSnackbar.show(
      context.context,
      message: result.error ?? 'Failed to resend prompt',
    );
  }

  static Future<void> _acceptBid(SmartMessageActionContext context) async {
    final bidId = context.hook('bid_id');
    if (bidId == null || bidId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .acceptBid(bidId: bidId);
    if (!context.context.mounted) return;
    if (result.isSuccess) {
      final jobId = context.hook('job_id');
      if (jobId != null && jobId.isNotEmpty) {
        context.invalidateJobViews(jobId);
      }
      await context.reloadMessages();
      if (!context.context.mounted) return;
      AppSnackbar.show(context.context, message: 'Bid accepted');
      return;
    }
    AppSnackbar.show(
      context.context,
      message: result.error ?? 'Failed to accept bid',
    );
  }

  static Future<void> _rejectBid(SmartMessageActionContext context) async {
    final bidId = context.hook('bid_id');
    if (bidId == null || bidId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .rejectBid(bidId: bidId);
    if (!context.context.mounted) return;
    if (result.isSuccess) {
      final jobId = context.hook('job_id');
      if (jobId != null && jobId.isNotEmpty) {
        context.invalidateJobViews(jobId);
      }
      await context.reloadMessages();
      if (!context.context.mounted) return;
      AppSnackbar.show(context.context, message: 'Bid rejected');
      return;
    }
    AppSnackbar.show(
      context.context,
      message: result.error ?? 'Failed to reject bid',
    );
  }

  static Future<void> _hireBidder(SmartMessageActionContext context) async {
    await context.showHireDialog(context.hook('bid_id'));
  }

  static Future<void> _openRatingDetail(
    SmartMessageActionContext context,
  ) async {
    final ratingId = context.hook('rating_id');
    if (ratingId == null || ratingId.isEmpty) return;
    final result = await context.ref
        .read(jobRepositoryProvider)
        .getRatingById(ratingId);
    if (!context.context.mounted) return;
    if (!result.isSuccess || result.data?.rating == null) {
      AppSnackbar.show(
        context.context,
        message: result.error ?? 'Could not load rating',
      );
      return;
    }

    final rating = result.data!.rating;
    await showDialog<void>(
      context: context.context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rating'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Score: ${rating.score} / 5'),
            if (rating.reviewText.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(rating.reviewText),
            ],
          ],
        ),
      ),
    );
  }
}
