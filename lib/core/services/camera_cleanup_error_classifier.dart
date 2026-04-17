bool isExpectedCameraXPreviewSurfaceDisposeError(Object error) {
  final message = error.toString();
  return message.contains('releaseFlutterSurfaceTexture() cannot be called') &&
      message.contains('flutterSurfaceProducer') &&
      message.contains('camera preview') &&
      message.contains('not yet been initialized');
}
