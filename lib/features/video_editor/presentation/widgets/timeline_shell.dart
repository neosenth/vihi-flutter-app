import 'package:flutter/material.dart';

import 'timeline_geometry.dart';

class TimelineTrackBackgrounds extends StatelessWidget {
  const TimelineTrackBackgrounds({
    super.key,
    required this.mainHeight,
    required this.secondaryHeight,
    required this.addAudioHeight,
    required this.addTextHeight,
  });

  final double mainHeight;
  final double secondaryHeight;
  final double addAudioHeight;
  final double addTextHeight;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: mainHeight - timelineTrackHeight),
          Container(
            height: timelineTrackHeight,
            color: const Color(0xFF1A1A1A),
          ),
          if (secondaryHeight > 0)
            Container(height: secondaryHeight, color: const Color(0xFF1A1A1A)),
          if (addAudioHeight > 0) ...[
            Container(height: 2, color: Colors.black),
            Container(
              height: addAudioHeight - 2,
              color: const Color(0xFF222222),
            ),
          ],
          if (addTextHeight > 0) ...[
            Container(height: 2, color: Colors.black),
            Container(
              height: addTextHeight - 2,
              color: const Color(0xFF222222),
            ),
          ],
        ],
      ),
    );
  }
}

class TimelinePlayhead extends StatelessWidget {
  const TimelinePlayhead({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: 14,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 2,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
