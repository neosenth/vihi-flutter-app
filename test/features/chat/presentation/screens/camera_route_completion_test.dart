import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/screens/camera_route_completion.dart';

void main() {
  test('CameraRouteCompletion only marks completed once', () {
    final completion = CameraRouteCompletion();

    expect(completion.isCompleted, isFalse);
    expect(completion.markCompleted(), isTrue);
    expect(completion.isCompleted, isTrue);
    expect(completion.markCompleted(), isFalse);
  });
}
