import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class VideoEditMetadata {
  final AssetEntity asset;
  final double trimStart;
  final double trimEnd;
  final String? filterName;
  final String? overlayText;
  final Offset? overlayPosition;
  final File? processedFile;
  final File? thumbnailFile;
  final List<TextTrackData> textTracks;

  VideoEditMetadata({
    required this.asset,
    this.trimStart = 0.0,
    this.trimEnd = 1.0,
    this.filterName,
    this.overlayText,
    this.overlayPosition,
    this.processedFile,
    this.thumbnailFile,
    this.textTracks = const [],
  });
}

class TextTrackData {
  final String id;
  double startTime;
  double endTime;
  String text;
  Color color;

  TextTrackData({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.text,
    this.color = const Color(0xFF93C5FD), // Default blue
  });
}

class RoyaltyFreeMusic {
  final String title;
  final String artist;
  final String url;
  final String duration;

  const RoyaltyFreeMusic({
    required this.title,
    required this.artist,
    required this.url,
    required this.duration,
  });
}
