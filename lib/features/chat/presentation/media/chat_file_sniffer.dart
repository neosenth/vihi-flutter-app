import 'dart:io';
import 'dart:typed_data';

import 'package:mime/mime.dart';

import '../../domain/entities/chat_message.dart';

enum SniffedFileKind { image, video, file, archive, unknown }

class SniffedFileType {
  final SniffedFileKind kind;
  final MessageType messageType;
  final String contentType;

  const SniffedFileType({
    required this.kind,
    required this.messageType,
    required this.contentType,
  });
}

class ChatFileSniffer {
  static const int _kHeaderBytes = 512;

  // Explicit allowlist (must match backend policy).
  static const Set<String> allowedContentTypes = {
    // Images (explicitly disallow svg).
    'image/jpeg',
    'image/png',
    'image/gif',
    'image/webp',
    'image/heic',

    // Videos.
    'video/mp4',
    'video/quicktime',
    'video/webm',

    // Documents.
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'text/plain',
    'text/csv',

    // Zip.
    'application/zip',
    'application/x-zip-compressed',
  };

  static Future<SniffedFileType> sniff({
    required String filePath,
    String? filename,
    MessageType? forceMessageType,
  }) async {
    final name = (filename ?? filePath).toLowerCase();
    final header = await _readHeader(filePath, _kHeaderBytes);

    final magic = _sniffByMagic(header, name);
    final mime = magic ?? lookupMimeType(name, headerBytes: header);

    // Explicitly block SVG.
    if (mime == 'image/svg+xml' || name.endsWith('.svg')) {
      return const SniffedFileType(
        kind: SniffedFileKind.unknown,
        messageType: MessageType.file,
        contentType: 'blocked/svg',
      );
    }

    final canonical = _canonicalize(mime, name);

    // Reject unknown/unsafe.
    if (canonical == null || !allowedContentTypes.contains(canonical)) {
      return const SniffedFileType(
        kind: SniffedFileKind.unknown,
        messageType: MessageType.file,
        contentType: 'application/octet-stream',
      );
    }

    // Derive kind/messageType.
    final kind = _kindForContentType(canonical);
    final derivedMessageType = switch (kind) {
      SniffedFileKind.image => MessageType.image,
      SniffedFileKind.video => MessageType.video,
      _ => MessageType.file,
    };

    // Allow caller to force messageType (e.g. file picker should always send as file).
    final msgType = forceMessageType ?? derivedMessageType;

    return SniffedFileType(
      kind: kind,
      messageType: msgType,
      contentType: canonical,
    );
  }

  static Future<Uint8List> _readHeader(String path, int maxBytes) async {
    try {
      final f = File(path);
      if (!f.existsSync()) return Uint8List(0);
      final raf = await f.open();
      try {
        final bytes = await raf.read(maxBytes);
        return Uint8List.fromList(bytes);
      } finally {
        await raf.close();
      }
    } catch (_) {
      return Uint8List(0);
    }
  }

  static String? _sniffByMagic(Uint8List header, String nameLower) {
    if (header.length >= 3 &&
        header[0] == 0xFF &&
        header[1] == 0xD8 &&
        header[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (header.length >= 8 &&
        header[0] == 0x89 &&
        header[1] == 0x50 &&
        header[2] == 0x4E &&
        header[3] == 0x47 &&
        header[4] == 0x0D &&
        header[5] == 0x0A &&
        header[6] == 0x1A &&
        header[7] == 0x0A) {
      return 'image/png';
    }
    if (header.length >= 4 &&
        header[0] == 0x47 &&
        header[1] == 0x49 &&
        header[2] == 0x46 &&
        header[3] == 0x38) {
      return 'image/gif';
    }
    // WEBP: "RIFF" .... "WEBP"
    if (header.length >= 12 &&
        header[0] == 0x52 &&
        header[1] == 0x49 &&
        header[2] == 0x46 &&
        header[3] == 0x46 &&
        header[8] == 0x57 &&
        header[9] == 0x45 &&
        header[10] == 0x42 &&
        header[11] == 0x50) {
      return 'image/webp';
    }
    // PDF: "%PDF-"
    if (header.length >= 5 &&
        header[0] == 0x25 &&
        header[1] == 0x50 &&
        header[2] == 0x44 &&
        header[3] == 0x46 &&
        header[4] == 0x2D) {
      return 'application/pdf';
    }
    // ZIP: "PK\003\004" (and friends)
    if (header.length >= 4 && header[0] == 0x50 && header[1] == 0x4B) {
      return 'application/zip';
    }
    // WebM (EBML): 1A 45 DF A3
    if (header.length >= 4 &&
        header[0] == 0x1A &&
        header[1] == 0x45 &&
        header[2] == 0xDF &&
        header[3] == 0xA3) {
      return 'video/webm';
    }
    // MP4/MOV/HEIC: look for "ftyp" in first 64 bytes
    final ftyp = _indexOfAscii(header, 'ftyp', maxSearch: 64);
    if (ftyp != -1) {
      // HEIC/HEIF: check brand at ftyp+4
      if (ftyp + 8 <= header.length) {
        final brand = String.fromCharCodes(header.sublist(ftyp + 4, ftyp + 8));
        if (brand == 'heic' || brand == 'heix' || brand == 'mif1') {
          return 'image/heic';
        }
      }
      if (nameLower.endsWith('.mov')) {
        return 'video/quicktime';
      }
      return 'video/mp4';
    }
    return null;
  }

  static int _indexOfAscii(
    Uint8List data,
    String needle, {
    int maxSearch = 64,
  }) {
    final n = needle.codeUnits;
    final limit = data.length < maxSearch ? data.length : maxSearch;
    for (int i = 0; i + n.length <= limit; i++) {
      var ok = true;
      for (int j = 0; j < n.length; j++) {
        if (data[i + j] != n[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return i;
    }
    return -1;
  }

  static String? _canonicalize(String? mime, String nameLower) {
    if (mime == null || mime.isEmpty) return null;
    final m = mime.split(';').first.trim().toLowerCase();

    // Treat zip variants as zip.
    if (m == 'application/x-zip-compressed') {
      return 'application/x-zip-compressed';
    }
    if (m == 'application/zip') return 'application/zip';

    // Common image aliases.
    if (m == 'image/jpg') return 'image/jpeg';

    // Some platforms return generic "application/octet-stream" despite known extension.
    if (m == 'application/octet-stream') {
      if (nameLower.endsWith('.pdf')) return 'application/pdf';
      if (nameLower.endsWith('.doc')) return 'application/msword';
      if (nameLower.endsWith('.docx')) {
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      }
      if (nameLower.endsWith('.xls')) return 'application/vnd.ms-excel';
      if (nameLower.endsWith('.xlsx')) {
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      }
      if (nameLower.endsWith('.ppt')) return 'application/vnd.ms-powerpoint';
      if (nameLower.endsWith('.pptx')) {
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      }
      if (nameLower.endsWith('.txt')) return 'text/plain';
      if (nameLower.endsWith('.csv')) return 'text/csv';
      if (nameLower.endsWith('.zip')) return 'application/zip';
      if (nameLower.endsWith('.mp4')) return 'video/mp4';
      if (nameLower.endsWith('.mov')) return 'video/quicktime';
      if (nameLower.endsWith('.webm')) return 'video/webm';
      if (nameLower.endsWith('.heic') || nameLower.endsWith('.heif')) {
        return 'image/heic';
      }
    }

    return m;
  }

  static SniffedFileKind _kindForContentType(String contentType) {
    if (contentType.startsWith('image/')) return SniffedFileKind.image;
    if (contentType.startsWith('video/')) return SniffedFileKind.video;
    if (contentType == 'application/zip' ||
        contentType == 'application/x-zip-compressed') {
      return SniffedFileKind.archive;
    }
    return SniffedFileKind.file;
  }
}
