import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/theme/vihi_colors.dart';

class VihiEmptyState extends StatelessWidget {
  const VihiEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Iconsax.note_2_copy,
    this.action,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 32),
    this.titleStyle,
    this.messageStyle,
    this.iconColor,
    this.iconBackgroundColor,
    this.iconSize = 48,
    this.iconPadding = const EdgeInsets.all(24),
    this.spacingAfterIcon = 20,
    this.spacingAfterTitle = 8,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;
  final EdgeInsetsGeometry contentPadding;
  final TextStyle? titleStyle;
  final TextStyle? messageStyle;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final double iconSize;
  final EdgeInsetsGeometry iconPadding;
  final double spacingAfterIcon;
  final double spacingAfterTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trimmedMessage = message?.trim();

    return Padding(
      padding: contentPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: iconPadding,
            decoration: BoxDecoration(
              color: iconBackgroundColor ?? colors.surface2,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: iconSize,
              color: iconColor ?? colors.iconSecondary,
            ),
          ),
          SizedBox(height: spacingAfterIcon),
          Text(
            title,
            textAlign: TextAlign.center,
            style:
                titleStyle ??
                TextStyle(
                  color: colors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
          ),
          if (trimmedMessage != null && trimmedMessage.isNotEmpty) ...[
            SizedBox(height: spacingAfterTitle),
            Text(
              trimmedMessage,
              textAlign: TextAlign.center,
              style:
                  messageStyle ??
                  TextStyle(
                    color: colors.muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class VihiScrollableEmptyState extends StatelessWidget {
  const VihiScrollableEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Iconsax.note_2_copy,
    this.action,
    this.padding = EdgeInsets.zero,
    this.heightFactor = 0.55,
    this.physics = const AlwaysScrollableScrollPhysics(),
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 32),
    this.titleStyle,
    this.messageStyle,
    this.iconColor,
    this.iconBackgroundColor,
    this.iconSize = 48,
    this.iconPadding = const EdgeInsets.all(24),
    this.spacingAfterIcon = 20,
    this.spacingAfterTitle = 8,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;
  final EdgeInsetsGeometry padding;
  final double heightFactor;
  final ScrollPhysics physics;
  final EdgeInsetsGeometry contentPadding;
  final TextStyle? titleStyle;
  final TextStyle? messageStyle;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final double iconSize;
  final EdgeInsetsGeometry iconPadding;
  final double spacingAfterIcon;
  final double spacingAfterTitle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: physics,
      padding: padding,
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * heightFactor,
          child: Center(
            child: VihiEmptyState(
              title: title,
              message: message,
              icon: icon,
              action: action,
              contentPadding: contentPadding,
              titleStyle: titleStyle,
              messageStyle: messageStyle,
              iconColor: iconColor,
              iconBackgroundColor: iconBackgroundColor,
              iconSize: iconSize,
              iconPadding: iconPadding,
              spacingAfterIcon: spacingAfterIcon,
              spacingAfterTitle: spacingAfterTitle,
            ),
          ),
        ),
      ],
    );
  }
}
