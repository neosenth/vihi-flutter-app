import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';

/// Design colors and spacing from Figma (Location screen)
class _LocationDesign {
  // Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color appBarTitle = Color(0xFF494D4F); // RGB(73, 69, 79)
  static const Color sectionTitle = Color(0xFF6F7680); // RGB(111, 118, 128)
  static const Color accent = Color(0xFFF16D34); // RGB(241, 109, 52)
  static const Color accentBg = Color(0xFFFFE7DB); // RGB(255, 231, 219)
  static const Color cardText = Color(0xFF000000);
  static const Color cardSubtext = Color(0xFF6C757D); // RGB(108, 117, 125)
  static const Color cardShadow = Color(0x40000000); // black 0.25

  // Spacing (from Figma)
  static const double sectionToContent = 12;
  static const double sectionToSection = 24;
  static const double cardIconToText = 10;
  static const double titleToSubtitle = 4;
  static const double cardPaddingH = 16;
  static const double cardPaddingV = 14;
  static const double iconCircleSize = 40;
  static const double iconSize = 22;
  static const double cardRadius = 16;
  static const double buttonRadius = 28;
  static const double shadowBlur = 6;
  static const Offset shadowOffset = Offset(0, 2);
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  double _workRadiusKm = 25;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = media.size.height;

    return SizedBox(
      width: width,
      height: height,
      child: Scaffold(
        backgroundColor: _LocationDesign.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          shadowColor: Colors.black26,
          iconTheme: const IconThemeData(color: _LocationDesign.appBarTitle),
          titleTextStyle: const TextStyle(
            color: _LocationDesign.appBarTitle,
            fontSize: 18,
            fontWeight: FontWeight.normal,
            height: 1.5,
          ),
          leading: IconButton(
            icon: const Icon(
              Iconsax.arrow_left_2_copy,
              color: _LocationDesign.appBarTitle,
            ),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.settings);
              }
            },
          ),
          centerTitle: true,
          title: const Text('Location'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePaddingHorizontal,
              vertical: AppSpacing.pagePaddingVertical,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // CURRENT LOCATION
                const Text(
                  'CURRENT LOCATION',
                  style: TextStyle(
                    color: _LocationDesign.sectionTitle,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: _LocationDesign.sectionToContent),
                _LocationCard(
                  icon: Iconsax.location_copy,
                  title: 'Dwarka East, New Delhi',
                  subtitle: 'Default address',
                  trailing: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _LocationDesign.accent,
                      side: const BorderSide(color: _LocationDesign.accent),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          _LocationDesign.buttonRadius,
                        ),
                      ),
                    ),
                    child: const Text(
                      'Update',
                      style: TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: _LocationDesign.sectionToSection),

                // WORK RADIUS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'WORK RADIUS',
                      style: TextStyle(
                        color: _LocationDesign.sectionTitle,
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                      ),
                    ),
                    Text(
                      '${_workRadiusKm.round()} km',
                      style: const TextStyle(
                        color: _LocationDesign.accent,
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _LocationDesign.sectionToContent),
                SliderTheme(
                  data: const SliderThemeData(
                    activeTrackColor: _LocationDesign.accent,
                    inactiveTrackColor: _LocationDesign.accentBg,
                    thumbColor: _LocationDesign.accent,
                  ),
                  child: Slider(
                    value: _workRadiusKm,
                    min: 0,
                    max: 50,
                    divisions: 50,
                    onChanged: (value) => setState(() => _workRadiusKm = value),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      '0 km',
                      style: TextStyle(
                        color: _LocationDesign.cardText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    Text(
                      '50 km',
                      style: TextStyle(
                        color: _LocationDesign.cardText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: _LocationDesign.sectionToSection),

                // SAVED ADDRESSES
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SAVED ADDRESSES',
                      style: TextStyle(
                        color: _LocationDesign.sectionTitle,
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        'Add new',
                        style: TextStyle(
                          color: _LocationDesign.accent,
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _LocationDesign.sectionToContent),
                _AddressCard(
                  icon: Iconsax.home_2_copy,
                  title: 'Home',
                  subtitle: '#12, Greater Kailash, New Delhi',
                  onTap: () {},
                ),
                const SizedBox(height: _LocationDesign.sectionToContent),
                _AddressCard(
                  icon: Iconsax.briefcase_copy,
                  title: 'Work',
                  subtitle: 'Karol Bagh, New Delhi',
                  onTap: () {},
                ),
                const SizedBox(height: _LocationDesign.sectionToSection),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  const _LocationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_LocationDesign.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: _LocationDesign.cardShadow,
            offset: _LocationDesign.shadowOffset,
            blurRadius: _LocationDesign.shadowBlur,
            spreadRadius: 0,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: _LocationDesign.cardPaddingH,
        vertical: _LocationDesign.cardPaddingV,
      ),
      child: Row(
        children: [
          Container(
            width: _LocationDesign.iconCircleSize,
            height: _LocationDesign.iconCircleSize,
            decoration: const BoxDecoration(
              color: _LocationDesign.accentBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: _LocationDesign.accent,
              size: _LocationDesign.iconSize,
            ),
          ),
          const SizedBox(width: _LocationDesign.cardIconToText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _LocationDesign.cardText,
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: _LocationDesign.titleToSubtitle),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _LocationDesign.cardSubtext,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Flexible(fit: FlexFit.loose, child: trailing),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AddressCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_LocationDesign.cardRadius),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(_LocationDesign.cardRadius),
            boxShadow: const [
              BoxShadow(
                color: _LocationDesign.cardShadow,
                offset: _LocationDesign.shadowOffset,
                blurRadius: _LocationDesign.shadowBlur,
                spreadRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: _LocationDesign.cardPaddingH,
            vertical: _LocationDesign.cardPaddingV,
          ),
          child: Row(
            children: [
              Container(
                width: _LocationDesign.iconCircleSize,
                height: _LocationDesign.iconCircleSize,
                decoration: const BoxDecoration(
                  color: _LocationDesign.accentBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: _LocationDesign.accent,
                  size: _LocationDesign.iconSize,
                ),
              ),
              const SizedBox(width: _LocationDesign.cardIconToText),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _LocationDesign.cardText,
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: _LocationDesign.titleToSubtitle),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _LocationDesign.cardSubtext,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Iconsax.arrow_right_copy,
                color: _LocationDesign.cardSubtext,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
