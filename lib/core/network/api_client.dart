import 'dart:io' as io;

import 'package:connectrpc/connect.dart';
import 'package:connectrpc/io.dart';
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/auth_storage.dart';
import 'auth_interceptor.dart';

/// Provider for the ConnectRPC transport
final transportProvider = Provider<Transport>((ref) {
  final config = ref.watch(appConfigProvider);
  final storage = ref.watch(authStorageProvider);

  // Create HTTP client
  final httpClient = createHttpClient(io.HttpClient());

  // Create interceptors
  final interceptors = <Interceptor>[
    createAuthInterceptor(storage),
  ];

  if (config.enableLogging) {
    interceptors.add(createLoggingInterceptor());
  }

  // Create transport with Connect protocol
  return protocol.Transport(
    baseUrl: config.apiBaseUrl,
    codec: const ProtoCodec(), // Required codec for protobuf
    httpClient: httpClient,
    interceptors: interceptors,
  );
});

/// Provider for creating a typed service client
/// Usage: final userService = UserServiceClient(ref.watch(transportProvider));
