import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../app.dart';
import '../../../../../core/constants/app_colors.dart';

class VerificationDialog extends StatefulWidget {
  final VoidCallback onVerificationComplete;

  const VerificationDialog({super.key, required this.onVerificationComplete});

  @override
  State<VerificationDialog> createState() => _VerificationDialogState();
}

class _VerificationDialogState extends State<VerificationDialog>
    with SingleTickerProviderStateMixin {
  bool isVerifiedLocal = false;
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Icon(
                isVerifiedLocal
                    ? Iconsax.tick_circle_copy
                    : Iconsax.shield_tick_copy,
                key: ValueKey(isVerifiedLocal),
                color: isVerifiedLocal
                    ? const Color(0xFF4CAF50)
                    : AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isVerifiedLocal ? 'Verified' : 'Verify arrival',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isVerifiedLocal
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 18),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isVerifiedLocal
                    ? const Color(0xFFE8F5E9)
                    : const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isVerifiedLocal
                      ? const Color(0xFFA5D6A7)
                      : const Color(0xFFE0E7FF),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    if (!isVerifiedLocal) ...[
                      _buildCorner(
                        top: 12,
                        left: 12,
                        isTop: true,
                        isLeft: true,
                      ),
                      _buildCorner(
                        top: 12,
                        right: 12,
                        isTop: true,
                        isLeft: false,
                      ),
                      _buildCorner(
                        bottom: 12,
                        left: 12,
                        isTop: false,
                        isLeft: true,
                      ),
                      _buildCorner(
                        bottom: 12,
                        right: 12,
                        isTop: false,
                        isLeft: false,
                      ),
                      // Scanning Line Animation
                      AnimatedBuilder(
                        animation: _scanController,
                        builder: (context, child) {
                          return Positioned(
                            top: 160 * _scanController.value,
                            left: 20,
                            right: 20,
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0),
                                    AppColors.primary,
                                    AppColors.primary.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    Center(
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 500),
                        scale: isVerifiedLocal ? 1.0 : 0.9,
                        child: isVerifiedLocal
                            ? const Icon(
                                Iconsax.tick_circle_copy,
                                size: 100,
                                color: Color(0xFF4CAF50),
                              )
                            : Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    Iconsax.user_copy,
                                    size: 80,
                                    color: Colors.blue.shade200,
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: -8,
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE8F5E9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Iconsax.tick_circle_copy,
                                        color: Color(0xFF4CAF50),
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              isVerifiedLocal
                  ? 'Arrival verified successfully. Starting the gig now.'
                  : 'Please verify the person before starting the gig. This helps ensure safety and confirms the right person is present.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isVerifiedLocal
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFF4B5563),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            if (!isVerifiedLocal)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    setState(() {
                      isVerifiedLocal = true;
                    });

                    await Future.delayed(const Duration(milliseconds: 1500));

                    if (context.mounted) {
                      Navigator.pop(context);
                      widget.onVerificationComplete();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(64, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Iconsax.camera_copy, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        context.l10n.openCamera,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required bool isTop,
    required bool isLeft,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 15,
        height: 15,
        decoration: BoxDecoration(
          border: Border(
            top: isTop
                ? const BorderSide(color: Color(0xFFC7D2FE), width: 2)
                : BorderSide.none,
            bottom: !isTop
                ? const BorderSide(color: Color(0xFFC7D2FE), width: 2)
                : BorderSide.none,
            left: isLeft
                ? const BorderSide(color: Color(0xFFC7D2FE), width: 2)
                : BorderSide.none,
            right: !isLeft
                ? const BorderSide(color: Color(0xFFC7D2FE), width: 2)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
