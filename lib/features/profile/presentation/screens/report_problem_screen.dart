import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';

/// Design colors for Report Problem screen
class _ReportProblemColors {
  static const Color sectionLabel = Color(0xFF6F7680);
  static const Color border = Color(0xFFADB5BD);
  static const Color placeholder = Color(0xFF6C757D);
  static const Color supportingText = Color(0xFF494D4F);
  static const Color uploadCardBg = Color(0xFFFFFFFF);
  static const Color uploadIconBg = Color(0xFFFFE7DB);
  static const Color accent = Color(0xFFF16D34);
}

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Color(0xFF494D4F)),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.settings);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          context.l10n.reportProblem,
          style: const TextStyle(
            color: Color(0xFF494D4F),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.pagePaddingVertical,
                ),
                children: [
                  // ISSUE TITLE
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.reportProblemIssueTitleLabel,
                          style: const TextStyle(
                            color: Color(0xFF212529),
                            fontFamily: 'Nunito Sans',
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE9ECEF),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 15,
                    ),
                    child: TextField(
                      controller: _titleController,
                      maxLines: 1,
                      decoration: InputDecoration(
                        hintText: context.l10n.reportProblemIssueTitleHint,
                        hintStyle: const TextStyle(
                          color: Color(0xFF6C757D),
                          fontFamily: 'Nunito Sans',
                          fontSize: 16,
                          height: 1.5,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: const TextStyle(
                        color: Color(0xFF212529),
                        fontFamily: 'Nunito Sans',
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // DESCRIPTION
                  Text(
                    context.l10n.reportProblemDescriptionLabel,
                    style: const TextStyle(
                      color: _ReportProblemColors.sectionLabel,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _ReportProblemColors.border,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: TextField(
                            controller: _descriptionController,
                            maxLines: 5,
                            minLines: 4,
                            decoration: InputDecoration(
                              hintText: context.l10n.reportProblemDescriptionHint,
                              hintStyle: const TextStyle(
                                color: _ReportProblemColors.placeholder,
                                fontSize: 16,
                                height: 1.5,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Text(
                            context.l10n.reportProblemSupportingText,
                            style: const TextStyle(
                              color: _ReportProblemColors.supportingText,
                              fontSize: 12,
                              height: 1.33,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // UPLOAD PROOF
                  Text(
                    context.l10n.reportProblemUploadProofLabel,
                    style: const TextStyle(
                      color: _ReportProblemColors.sectionLabel,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: _ReportProblemColors.uploadCardBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: _ReportProblemColors.uploadIconBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Iconsax.add_copy,
                                color: _ReportProblemColors.accent,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.l10n.reportProblemUploadButtonTitle,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.reportProblemUploadButtonSubtitle,
                              style: const TextStyle(
                                color: _ReportProblemColors.sectionLabel,
                                fontSize: 14,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
            // Submit button fixed at bottom
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                16,
                AppSpacing.pagePaddingHorizontal,
                16,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                  child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ReportProblemColors.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  child: Text(
                    context.l10n.reportProblemSubmitButton,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
