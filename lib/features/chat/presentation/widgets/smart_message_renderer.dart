import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/models/action_metadata.dart';
import '../../../../shared/models/smart_message_payload.dart';
import '../../domain/entities/chat_message.dart';

class SmartMessageRenderer extends StatelessWidget {
  const SmartMessageRenderer({
    super.key,
    required this.message,
    this.onActionPressed,
  });

  final ChatMessage message;
  final ValueChanged<String>? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final payload = SmartMessagePayloadV1.fromJsonString(
      message.data?['smart_message_payload'] as String? ?? '',
    );
    if (payload.uiTemplateId.isEmpty &&
        payload.title.isEmpty &&
        payload.body.isEmpty &&
        payload.clientActions.isEmpty &&
        payload.attributes.isEmpty) {
      return const SizedBox.shrink();
    }

    final metadata = ActionMetadata.fromMap(payload.raw);
    final palette = _paletteFor(payload.uiTemplateId);
    final title = payload.title.isNotEmpty
        ? payload.title
        : _fallbackTitle(payload.uiTemplateId);
    final body = payload.body;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (payload.attributes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            ...payload.attributes.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      item.value,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (metadata.clientActions.isNotEmpty &&
              metadata.state == ActionUiState.pending) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: metadata.clientActions
                  .map(
                    (action) => _SmartActionButton(
                      action: action,
                      onPressed: onActionPressed == null
                          ? null
                          : () => onActionPressed!(action.key),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (metadata.state == ActionUiState.completed &&
              metadata.clientActions.isEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Completed',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (metadata.state == ActionUiState.denied) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Unavailable',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFFB02A37),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmartActionButton extends StatelessWidget {
  const _SmartActionButton({required this.action, this.onPressed});

  final SmartClientAction action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = action.style == 'primary';
    final bool isDestructive = action.style == 'destructive';
    final Color foreground = isDestructive
        ? const Color(0xFFB42318)
        : (isPrimary ? Colors.white : AppColors.textPrimary);
    final Color background = isDestructive
        ? const Color(0xFFFEE4E2)
        : (isPrimary ? AppColors.primary : Colors.white);
    final Color border = isDestructive
        ? const Color(0xFFFECACA)
        : (isPrimary
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.2));

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Text(
          action.label,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _SmartPalette {
  const _SmartPalette({required this.background, required this.border});

  final Color background;
  final Color border;
}

_SmartPalette _paletteFor(String templateId) {
  switch (templateId) {
    case 'job_completed_v1':
      return _SmartPalette(
        background: AppColors.success.withValues(alpha: 0.1),
        border: AppColors.success.withValues(alpha: 0.3),
      );
    case 'job_cancelled_v1':
      return const _SmartPalette(
        background: Color(0xFFFFF1F2),
        border: Color(0xFFFECACA),
      );
    case 'happy_code_poster_session_v1':
    case 'happy_code_worker_prompt_v1':
      return const _SmartPalette(
        background: Color(0xFFFFF5EC),
        border: Color(0xFFFBD5A5),
      );
    case 'job_rating_request_v1':
    case 'job_rating_received_notice_v1':
      return const _SmartPalette(
        background: Color(0xFFF4F3FF),
        border: Color(0xFFD9D6FE),
      );
    default:
      return _SmartPalette(
        background: AppColors.primary.withValues(alpha: 0.08),
        border: AppColors.primary.withValues(alpha: 0.22),
      );
  }
}

String _fallbackTitle(String templateId) {
  switch (templateId) {
    case 'bid_accepted_v1':
      return 'Bid accepted';
    case 'job_card_v1':
      return 'Job card';
    case 'hire_confirmation_v1':
      return 'Hire confirmation';
    case 'job_completed_v1':
      return 'Job completed';
    case 'job_cancelled_v1':
      return 'Job cancelled';
    case 'job_rating_request_v1':
      return 'Rate this job';
    case 'job_rating_received_notice_v1':
      return 'Rating received';
    case 'happy_code_poster_session_v1':
      return 'Happy code';
    case 'happy_code_worker_prompt_v1':
      return 'Complete with code';
    default:
      return 'Smart update';
  }
}
