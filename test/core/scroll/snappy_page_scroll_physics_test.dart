import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/scroll/snappy_page_scroll_physics.dart';

void main() {
  test('small positive release velocity advances to the next page', () {
    expect(
      computeSnappyTargetPage(
        page: 0.12,
        velocity: 30,
        baseVelocityThreshold: 50,
      ),
      1.0,
    );
  });

  test('small negative release velocity returns to the previous page', () {
    expect(
      computeSnappyTargetPage(
        page: 0.88,
        velocity: -30,
        baseVelocityThreshold: 50,
      ),
      0.0,
    );
  });

  test('slow release still settles to the nearest page', () {
    expect(
      computeSnappyTargetPage(
        page: 0.2,
        velocity: 0,
        baseVelocityThreshold: 50,
      ),
      0.0,
    );
    expect(
      computeSnappyTargetPage(
        page: 0.8,
        velocity: 0,
        baseVelocityThreshold: 50,
      ),
      1.0,
    );
  });
}
