import '../network/retry_interceptor_stub.dart'
    if (dart.library.io) '../network/retry_interceptor_io.dart'
    as retry;

/// Classifies transient network / connectivity failures -- DNS lookup failures,
/// dropped or reset sockets, TLS handshake failures, and image-download network
/// errors -- that should NOT be treated as fatal crashes.
///
/// Pattern mirrors [isExpectedCameraXPreviewSurfaceDisposeError]: a top-level,
/// dependency-light, pure function that is easy to unit test.
///
/// Message-substring matching is intentional and primary. `cached_network_image`
/// and `package:http` wrap the underlying `SocketException` in their own types
/// (e.g. `ClientException with SocketException: Failed host lookup ...`), so the
/// concrete runtime type is unreliable but the message text is stable. The typed
/// checks come from [retry.isRetryableError], which is platform-correct via the
/// same conditional import used by the retry interceptor.
bool isTransientNetworkError(Object error) {
  // Typed + connection-level checks (SocketException/OSError/TimeoutException/
  // ConnectException unavailable|unknown), platform-correct via conditional
  // import.
  if (retry.isRetryableError(error)) {
    return true;
  }

  final message = error.toString().toLowerCase();
  for (final needle in _transientNetworkNeedles) {
    if (message.contains(needle)) {
      return true;
    }
  }
  return false;
}

/// Lower-cased substrings that identify a transient network failure regardless
/// of the wrapping exception type.
const List<String> _transientNetworkNeedles = [
  'failed host lookup',
  'no address associated with hostname',
  'socketexception',
  'clientexception',
  'httpexception',
  'connection reset',
  'connection closed',
  'connection refused',
  'connection terminated',
  'connection attempt failed',
  'software caused connection abort',
  'network is unreachable',
  'network is down',
  'handshakeexception',
  'connection timed out',
  'os error',
];
