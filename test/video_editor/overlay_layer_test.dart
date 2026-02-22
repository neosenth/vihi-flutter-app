import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/overlay_layer.dart';

void main() {
  group('TextLayer', () {
    test('copyWithPositionSize updates position and rect', () {
      const layer = TextLayer(
        id: 't1',
        position: Offset(10, 20),
        rect: Rect.fromLTWH(10, 20, 100, 40),
        text: 'Hello',
      );
      final updated = layer.copyWithPositionSize(
        const Offset(50, 60),
        const Size(200, 80),
      );
      expect(updated.position, const Offset(50, 60));
      expect(updated.rect, Rect.fromLTWH(50, 60, 200, 80));
      expect(updated.text, 'Hello');
    });
  });

  group('StickerLayer', () {
    test('copyWithPositionSize preserves imagePath', () {
      const layer = StickerLayer(
        id: 's1',
        position: Offset(0, 0),
        rect: Rect.fromLTWH(0, 0, 80, 80),
        imagePath: '/path/to/sticker.png',
      );
      final updated = layer.copyWithPositionSize(
        const Offset(5, 5),
        const Size(100, 100),
      );
      expect(updated.imagePath, '/path/to/sticker.png');
      expect(updated.rect, Rect.fromLTWH(5, 5, 100, 100));
    });
  });

  group('DrawingLayer', () {
    test('copyWithPositionSize preserves imagePath', () {
      const layer = DrawingLayer(
        id: 'd1',
        position: Offset(0, 0),
        rect: Rect.fromLTWH(0, 0, 360, 640),
        imagePath: '/temp/drawing.png',
      );
      final updated = layer.copyWithPositionSize(
        Offset.zero,
        const Size(360, 640),
      );
      expect(updated.imagePath, '/temp/drawing.png');
    });
  });
}
