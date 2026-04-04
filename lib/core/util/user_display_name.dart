String userFullNameOrUsername({
  String displayName = '',
  String firstName = '',
  String lastName = '',
  String username = '',
  String userId = '',
  String fallback = 'User',
}) {
  final display = displayName.trim();
  if (display.isNotEmpty) {
    return display;
  }

  final fullName = [
    firstName.trim(),
    lastName.trim(),
  ].where((s) => s.isNotEmpty).join(' ').trim();
  if (fullName.isNotEmpty) {
    return fullName;
  }

  final handle = _normalizedUsername(username);
  if (handle.isNotEmpty) {
    return handle;
  }

  final uid = _shortUserId(userId);
  if (uid.isNotEmpty) {
    return uid;
  }

  return fallback;
}

String userFirstNameOrUsername({
  String displayName = '',
  String firstName = '',
  String lastName = '',
  String username = '',
  String userId = '',
  String fallback = 'User',
}) {
  final display = _firstToken(displayName);
  if (display.isNotEmpty) {
    return display;
  }

  final explicitFirst = firstName.trim();
  if (explicitFirst.isNotEmpty) {
    return explicitFirst;
  }

  final combined = _firstToken(
    [firstName, lastName].where((s) => s.trim().isNotEmpty).join(' '),
  );
  if (combined.isNotEmpty) {
    return combined;
  }

  final handle = _normalizedUsername(username);
  if (handle.isNotEmpty) {
    return handle;
  }

  final uid = _shortUserId(userId);
  if (uid.isNotEmpty) {
    return uid;
  }

  return fallback;
}

String userUsernameLabel({
  String username = '',
  String displayName = '',
  String firstName = '',
  String lastName = '',
  String userId = '',
  String fallback = 'User',
}) {
  final handle = username.trim();
  if (handle.isNotEmpty) {
    return handle.startsWith('@') ? handle : '@$handle';
  }

  return userFullNameOrUsername(
    displayName: displayName,
    firstName: firstName,
    lastName: lastName,
    username: username,
    userId: userId,
    fallback: fallback,
  );
}

String _firstToken(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '';
  }

  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.isEmpty) {
    return '';
  }

  return parts.first.trim();
}

String _normalizedUsername(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  return trimmed.startsWith('@') ? trimmed.substring(1) : trimmed;
}

String _shortUserId(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  return trimmed.length > 12 ? '${trimmed.substring(0, 8)}…' : trimmed;
}
