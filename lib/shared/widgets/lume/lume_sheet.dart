import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';

/// Presents [builder]'s content in a Lumé bottom sheet (rounded top, grab
/// handle, optional title + close). Mirrors the design's `Sheet`.
///
/// Pass scrollable content for tall sheets; the header stays pinned.
Future<T?> showLumeSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    backgroundColor: AppColors.lumeSurface,
    barrierColor: AppColors.overlay,
    clipBehavior: Clip.antiAlias,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.86,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusSheet),
      ),
    ),
    builder: (context) => LumeSheet(title: title, child: Builder(builder: builder)),
  );
}

/// The chrome of a Lumé bottom sheet: grab handle, optional title row with a
/// close button, then the content. Usually created via [showLumeSheet].
class LumeSheet extends StatelessWidget {
  const LumeSheet({super.key, required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Container(
            width: 38,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.lineStrong,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          ),
        ),
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 6, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: TextStyle(
                      fontFamily: scheme.headingFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 22,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Material(
                  color: AppColors.surface2,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Center(
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            child: child,
          ),
        ),
      ],
    );
  }
}
