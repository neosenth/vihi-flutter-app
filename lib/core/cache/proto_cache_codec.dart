import 'dart:convert';

import 'package:protobuf/protobuf.dart';

String encodeProtoMessageForCache(GeneratedMessage message) {
  return base64Encode(message.writeToBuffer());
}

T? decodeProtoMessageFromCache<T extends GeneratedMessage>(
  String? encoded,
  T Function() create,
) {
  final raw = encoded?.trim() ?? '';
  if (raw.isEmpty) {
    return null;
  }
  try {
    final message = create();
    message.mergeFromBuffer(base64Decode(raw));
    return message;
  } catch (_) {
    return null;
  }
}

List<String> encodeProtoMessageListForCache(
  Iterable<GeneratedMessage> messages,
) {
  return messages.map(encodeProtoMessageForCache).toList(growable: false);
}

List<T> decodeProtoMessageListFromCache<T extends GeneratedMessage>(
  Iterable<dynamic> payload,
  T Function() create,
) {
  return payload
      .whereType<String>()
      .map((entry) => decodeProtoMessageFromCache(entry, create))
      .whereType<T>()
      .toList(growable: false);
}
