import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// One cue from a WebVTT file: time range and image URL (optional sprite fragment).
class VttCue {
  VttCue({
    required this.startMs,
    required this.endMs,
    required this.imageUrl,
    this.x = 0,
    this.y = 0,
    this.w = 0,
    this.h = 0,
  });

  final int startMs;
  final int endMs;
  final String imageUrl;
  final int x, y, w, h;

  bool get hasSprite => w > 0 && h > 0;

  bool containsPosition(Duration position) {
    final ms = position.inMilliseconds;
    return ms >= startMs && ms < endMs;
  }
}

/// Allowlisted hosts for VTT thumbnail image URLs. Only these hosts are loaded in the scrubber.
const Set<String> _vttImageAllowedHosts = {'media.vihi.neosenth.com'};

/// Parses WebVTT seek-preview files and returns the thumbnail URL (and optional xywh)
/// for a given playback position. Caches the parsed VTT in memory.
/// Image URLs are restricted to [_vttImageAllowedHosts] for security.
class VttThumbnailIndex {
  VttThumbnailIndex({this.baseUrl});

  /// Base URL for resolving relative image URLs in the VTT.
  final String? baseUrl;

  List<VttCue> _cues = [];
  bool _loaded = false;

  static int _parseTimestamp(String s) {
    final parts = s.trim().split(':');
    if (parts.length < 3) return 0;
    final secParts = parts[2].split('.');
    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;
    final seconds = int.tryParse(secParts[0]) ?? 0;
    final ms = secParts.length > 1 ? int.tryParse(secParts[1]) ?? 0 : 0;
    return hours * 3600000 + minutes * 60000 + seconds * 1000 + ms;
  }

  static String _resolveUrl(String? base, String path) {
    if (base == null || base.isEmpty) return path;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final baseUri = Uri.tryParse(base);
    if (baseUri == null) return path;
    final pathUri = path.startsWith('/') ? Uri.parse(path) : Uri.parse(path);
    final resolved = baseUri.resolveUri(pathUri);
    return resolved.toString();
  }

  static bool _isAllowedImageUrl(String url) {
    final u = Uri.tryParse(url);
    if (u == null || !u.hasScheme || !u.hasAuthority) return false;
    if (u.scheme != 'http' && u.scheme != 'https') return false;
    return _vttImageAllowedHosts.contains(u.host.toLowerCase());
  }

  /// Load and parse VTT from [vttUrl]. [baseUrl] can be the same as vttUrl's origin for relative image paths.
  Future<bool> load(String vttUrl) async {
    if (_loaded) return true;
    try {
      final uri = Uri.tryParse(vttUrl);
      if (uri == null) return false;
      final response = await http
          .get(uri)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('VTT fetch timeout'),
          );
      if (response.statusCode != 200) return false;
      final base = vttUrl.contains('/')
          ? vttUrl.substring(0, vttUrl.lastIndexOf('/') + 1)
          : null;
      _cues = _parseVtt(response.body, base ?? baseUrl);
      _loaded = true;
      return true;
    } catch (e) {
      debugPrint('VttThumbnailIndex load error: $e');
      return false;
    }
  }

  List<VttCue> _parseVtt(String body, String? base) {
    final cues = <VttCue>[];
    final lines = body.split('\n');
    int i = 0;
    while (i < lines.length) {
      final line = lines[i].trim();
      i++;
      if (line.isEmpty ||
          line.startsWith('WEBVTT') ||
          line.startsWith('NOTE')) {
        continue;
      }
      // Cue timing line: "00:00:00.000 --> 00:00:05.000"
      if (line.contains('-->')) {
        final parts = line.split('-->');
        if (parts.length != 2) continue;
        final startMs = _parseTimestamp(parts[0]);
        final endMs = _parseTimestamp(parts[1]);
        // Next line(s) are the payload (image URL, optional #xywh=x,y,w,h)
        String? imageUrl;
        int x = 0, y = 0, w = 0, h = 0;
        while (i < lines.length) {
          final payload = lines[i].trim();
          i++;
          if (payload.isEmpty) break;
          imageUrl = payload;
          final xywh = payload.indexOf('#xywh=');
          if (xywh >= 0) {
            final rest = payload.substring(xywh + 6).trim();
            final nums = rest.split(',');
            if (nums.length >= 4) {
              x = int.tryParse(nums[0].trim()) ?? 0;
              y = int.tryParse(nums[1].trim()) ?? 0;
              w = int.tryParse(nums[2].trim()) ?? 0;
              h = int.tryParse(nums[3].trim()) ?? 0;
            }
            imageUrl = payload.substring(0, xywh).trim();
          }
          break;
        }
        if (imageUrl != null && imageUrl.isNotEmpty) {
          final resolved = _resolveUrl(base, imageUrl);
          if (_isAllowedImageUrl(resolved)) {
            cues.add(
              VttCue(
                startMs: startMs,
                endMs: endMs,
                imageUrl: resolved,
                x: x,
                y: y,
                w: w,
                h: h,
              ),
            );
          }
        }
      }
    }
    return cues;
  }

  /// Returns the cue that contains [position], or null.
  VttCue? getCueForPosition(Duration position) {
    final ms = position.inMilliseconds;
    for (final c in _cues) {
      if (ms >= c.startMs && ms < c.endMs) return c;
    }
    if (_cues.isNotEmpty && ms >= _cues.last.endMs) return _cues.last;
    if (_cues.isNotEmpty && ms < _cues.first.startMs) return _cues.first;
    return null;
  }

  bool get isLoaded => _loaded;
  int get cueCount => _cues.length;
}
