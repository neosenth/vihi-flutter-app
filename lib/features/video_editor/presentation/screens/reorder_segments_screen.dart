import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../domain/video_segment.dart';

class ReorderSegmentsScreen extends StatefulWidget {
  final List<VideoSegment> segments;

  const ReorderSegmentsScreen({super.key, required this.segments});

  @override
  State<ReorderSegmentsScreen> createState() => _ReorderSegmentsScreenState();
}

class _ReorderSegmentsScreenState extends State<ReorderSegmentsScreen> {
  late List<VideoSegment> _currentSegments;
  final Map<String, Future<Uint8List?>> _thumbnailCache = {};

  Future<Uint8List?> _getThumbnail(VideoSegment segment) {
    return _thumbnailCache.putIfAbsent(
      segment.id,
      () => VideoThumbnail.thumbnailData(
        video: segment.videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 256,
        quality: 50,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _currentSegments = List.of(widget.segments);
  }

  void _removeSegment(String id) {
    if (_currentSegments.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot remove the last clip.')),
      );
      return;
    }
    setState(() {
      _currentSegments.removeWhere((s) => s.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Dimensions
    const double itemWidth = 100.0;
    const double itemHeight = 180.0;

    // Calculate dynamic padding to perfectly center the horizontal reorderable list
    // when there are fewer items than screen width.
    final totalItemsWidth = _currentSegments.length * itemWidth;
    final horizontalPadding = max(0.0, (screenWidth - totalItemsWidth) / 2);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: itemHeight,
                    child: Theme(
                      // Hide the scroll glow effect for a cleaner UI
                      data: Theme.of(context).copyWith(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                      ),
                      child: ReorderableListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        itemCount: _currentSegments.length,
                        onReorder: (int oldIndex, int newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) {
                              newIndex -= 1;
                            }
                            final segment = _currentSegments.removeAt(oldIndex);
                            _currentSegments.insert(newIndex, segment);
                          });
                        },
                        // Proxy decorator for smooth scaling pop during drag
                        proxyDecorator:
                            (
                              Widget child,
                              int index,
                              Animation<double> animation,
                            ) {
                              return AnimatedBuilder(
                                animation: animation,
                                builder: (BuildContext context, Widget? child) {
                                  final double animValue = Curves.easeInOut
                                      .transform(animation.value);
                                  return Transform.scale(
                                    scale: 1.0 + (animValue * 0.05),
                                    child: child,
                                  );
                                },
                                child: child,
                              );
                            },
                        itemBuilder: (context, index) {
                          final segment = _currentSegments[index];
                          final durationSecs =
                              segment.duration.inMilliseconds / 1000.0;

                          return Container(
                            key: ValueKey(segment.id),
                            width: itemWidth,
                            // Setting bounds properly so drag and drop works nicely
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: itemWidth,
                              height: itemHeight,
                              child: Stack(
                                children: [
                                  // Video Thumbnail
                                  Positioned(
                                    top: 12,
                                    left: 16,
                                    right: 8,
                                    bottom: 8,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          FutureBuilder<Uint8List?>(
                                            future: _getThumbnail(segment),
                                            builder: (context, snapshot) {
                                              if (snapshot.connectionState ==
                                                  ConnectionState.waiting) {
                                                return Container(
                                                  color: Colors.grey.shade900,
                                                );
                                              }
                                              if (snapshot.hasData &&
                                                  snapshot.data != null) {
                                                return Image.memory(
                                                  snapshot.data!,
                                                  fit: BoxFit.cover,
                                                  gaplessPlayback: true,
                                                );
                                              }
                                              return Container(
                                                color: Colors.grey.shade900,
                                                child: const Icon(
                                                  Icons.video_file,
                                                  color: Colors.white54,
                                                ),
                                              );
                                            },
                                          ),
                                          // Bottom duration gradient
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            bottom: 0,
                                            child: Container(
                                              height: 48,
                                              decoration: const BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    Colors.transparent,
                                                    Colors.black87,
                                                  ],
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                ),
                                              ),
                                              alignment: Alignment.bottomCenter,
                                              padding: const EdgeInsets.only(
                                                bottom: 6,
                                              ),
                                              child: Text(
                                                '${durationSecs.toStringAsFixed(1)}s',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Remove Badge
                                  Positioned(
                                    top: 0,
                                    left: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeSegment(segment.id),
                                      behavior: HitTestBehavior.opaque,
                                      child: Container(
                                        width: 26,
                                        height: 26,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.remove,
                                          color: Colors.black,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    "Drag to reorder",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Done Button
            Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _currentSegments);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  minimumSize: const Size(140, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
