class CameraRouteCompletion {
  bool _completed = false;

  bool get isCompleted => _completed;

  bool markCompleted() {
    if (_completed) {
      return false;
    }
    _completed = true;
    return true;
  }
}
