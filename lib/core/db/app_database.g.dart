// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ApiCacheEntriesTable extends ApiCacheEntries
    with TableInfo<$ApiCacheEntriesTable, ApiCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApiCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namespaceMeta = const VerificationMeta(
    'namespace',
  );
  @override
  late final GeneratedColumn<String> namespace = GeneratedColumn<String>(
    'namespace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userScopeMeta = const VerificationMeta(
    'userScope',
  );
  @override
  late final GeneratedColumn<String> userScope = GeneratedColumn<String>(
    'user_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMsMeta = const VerificationMeta(
    'savedAtMs',
  );
  @override
  late final GeneratedColumn<int> savedAtMs = GeneratedColumn<int>(
    'saved_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ttlMsMeta = const VerificationMeta('ttlMs');
  @override
  late final GeneratedColumn<int> ttlMs = GeneratedColumn<int>(
    'ttl_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAccessedMsMeta = const VerificationMeta(
    'lastAccessedMs',
  );
  @override
  late final GeneratedColumn<int> lastAccessedMs = GeneratedColumn<int>(
    'last_accessed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    namespace,
    userScope,
    payload,
    savedAtMs,
    ttlMs,
    version,
    sizeBytes,
    lastAccessedMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'api_cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ApiCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('namespace')) {
      context.handle(
        _namespaceMeta,
        namespace.isAcceptableOrUnknown(data['namespace']!, _namespaceMeta),
      );
    } else if (isInserting) {
      context.missing(_namespaceMeta);
    }
    if (data.containsKey('user_scope')) {
      context.handle(
        _userScopeMeta,
        userScope.isAcceptableOrUnknown(data['user_scope']!, _userScopeMeta),
      );
    } else if (isInserting) {
      context.missing(_userScopeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('saved_at_ms')) {
      context.handle(
        _savedAtMsMeta,
        savedAtMs.isAcceptableOrUnknown(data['saved_at_ms']!, _savedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMsMeta);
    }
    if (data.containsKey('ttl_ms')) {
      context.handle(
        _ttlMsMeta,
        ttlMs.isAcceptableOrUnknown(data['ttl_ms']!, _ttlMsMeta),
      );
    } else if (isInserting) {
      context.missing(_ttlMsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('last_accessed_ms')) {
      context.handle(
        _lastAccessedMsMeta,
        lastAccessedMs.isAcceptableOrUnknown(
          data['last_accessed_ms']!,
          _lastAccessedMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAccessedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  ApiCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApiCacheEntry(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      namespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}namespace'],
      )!,
      userScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_scope'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      savedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at_ms'],
      )!,
      ttlMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ttl_ms'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      lastAccessedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_accessed_ms'],
      )!,
    );
  }

  @override
  $ApiCacheEntriesTable createAlias(String alias) {
    return $ApiCacheEntriesTable(attachedDatabase, alias);
  }
}

class ApiCacheEntry extends DataClass implements Insertable<ApiCacheEntry> {
  final String cacheKey;
  final String namespace;
  final String userScope;
  final String payload;
  final int savedAtMs;
  final int ttlMs;
  final int version;
  final int sizeBytes;
  final int lastAccessedMs;
  const ApiCacheEntry({
    required this.cacheKey,
    required this.namespace,
    required this.userScope,
    required this.payload,
    required this.savedAtMs,
    required this.ttlMs,
    required this.version,
    required this.sizeBytes,
    required this.lastAccessedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['namespace'] = Variable<String>(namespace);
    map['user_scope'] = Variable<String>(userScope);
    map['payload'] = Variable<String>(payload);
    map['saved_at_ms'] = Variable<int>(savedAtMs);
    map['ttl_ms'] = Variable<int>(ttlMs);
    map['version'] = Variable<int>(version);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['last_accessed_ms'] = Variable<int>(lastAccessedMs);
    return map;
  }

  ApiCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return ApiCacheEntriesCompanion(
      cacheKey: Value(cacheKey),
      namespace: Value(namespace),
      userScope: Value(userScope),
      payload: Value(payload),
      savedAtMs: Value(savedAtMs),
      ttlMs: Value(ttlMs),
      version: Value(version),
      sizeBytes: Value(sizeBytes),
      lastAccessedMs: Value(lastAccessedMs),
    );
  }

  factory ApiCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApiCacheEntry(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      namespace: serializer.fromJson<String>(json['namespace']),
      userScope: serializer.fromJson<String>(json['userScope']),
      payload: serializer.fromJson<String>(json['payload']),
      savedAtMs: serializer.fromJson<int>(json['savedAtMs']),
      ttlMs: serializer.fromJson<int>(json['ttlMs']),
      version: serializer.fromJson<int>(json['version']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      lastAccessedMs: serializer.fromJson<int>(json['lastAccessedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'namespace': serializer.toJson<String>(namespace),
      'userScope': serializer.toJson<String>(userScope),
      'payload': serializer.toJson<String>(payload),
      'savedAtMs': serializer.toJson<int>(savedAtMs),
      'ttlMs': serializer.toJson<int>(ttlMs),
      'version': serializer.toJson<int>(version),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'lastAccessedMs': serializer.toJson<int>(lastAccessedMs),
    };
  }

  ApiCacheEntry copyWith({
    String? cacheKey,
    String? namespace,
    String? userScope,
    String? payload,
    int? savedAtMs,
    int? ttlMs,
    int? version,
    int? sizeBytes,
    int? lastAccessedMs,
  }) => ApiCacheEntry(
    cacheKey: cacheKey ?? this.cacheKey,
    namespace: namespace ?? this.namespace,
    userScope: userScope ?? this.userScope,
    payload: payload ?? this.payload,
    savedAtMs: savedAtMs ?? this.savedAtMs,
    ttlMs: ttlMs ?? this.ttlMs,
    version: version ?? this.version,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    lastAccessedMs: lastAccessedMs ?? this.lastAccessedMs,
  );
  ApiCacheEntry copyWithCompanion(ApiCacheEntriesCompanion data) {
    return ApiCacheEntry(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      namespace: data.namespace.present ? data.namespace.value : this.namespace,
      userScope: data.userScope.present ? data.userScope.value : this.userScope,
      payload: data.payload.present ? data.payload.value : this.payload,
      savedAtMs: data.savedAtMs.present ? data.savedAtMs.value : this.savedAtMs,
      ttlMs: data.ttlMs.present ? data.ttlMs.value : this.ttlMs,
      version: data.version.present ? data.version.value : this.version,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      lastAccessedMs: data.lastAccessedMs.present
          ? data.lastAccessedMs.value
          : this.lastAccessedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApiCacheEntry(')
          ..write('cacheKey: $cacheKey, ')
          ..write('namespace: $namespace, ')
          ..write('userScope: $userScope, ')
          ..write('payload: $payload, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('ttlMs: $ttlMs, ')
          ..write('version: $version, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('lastAccessedMs: $lastAccessedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cacheKey,
    namespace,
    userScope,
    payload,
    savedAtMs,
    ttlMs,
    version,
    sizeBytes,
    lastAccessedMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApiCacheEntry &&
          other.cacheKey == this.cacheKey &&
          other.namespace == this.namespace &&
          other.userScope == this.userScope &&
          other.payload == this.payload &&
          other.savedAtMs == this.savedAtMs &&
          other.ttlMs == this.ttlMs &&
          other.version == this.version &&
          other.sizeBytes == this.sizeBytes &&
          other.lastAccessedMs == this.lastAccessedMs);
}

class ApiCacheEntriesCompanion extends UpdateCompanion<ApiCacheEntry> {
  final Value<String> cacheKey;
  final Value<String> namespace;
  final Value<String> userScope;
  final Value<String> payload;
  final Value<int> savedAtMs;
  final Value<int> ttlMs;
  final Value<int> version;
  final Value<int> sizeBytes;
  final Value<int> lastAccessedMs;
  final Value<int> rowid;
  const ApiCacheEntriesCompanion({
    this.cacheKey = const Value.absent(),
    this.namespace = const Value.absent(),
    this.userScope = const Value.absent(),
    this.payload = const Value.absent(),
    this.savedAtMs = const Value.absent(),
    this.ttlMs = const Value.absent(),
    this.version = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.lastAccessedMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ApiCacheEntriesCompanion.insert({
    required String cacheKey,
    required String namespace,
    required String userScope,
    required String payload,
    required int savedAtMs,
    required int ttlMs,
    required int version,
    required int sizeBytes,
    required int lastAccessedMs,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       namespace = Value(namespace),
       userScope = Value(userScope),
       payload = Value(payload),
       savedAtMs = Value(savedAtMs),
       ttlMs = Value(ttlMs),
       version = Value(version),
       sizeBytes = Value(sizeBytes),
       lastAccessedMs = Value(lastAccessedMs);
  static Insertable<ApiCacheEntry> custom({
    Expression<String>? cacheKey,
    Expression<String>? namespace,
    Expression<String>? userScope,
    Expression<String>? payload,
    Expression<int>? savedAtMs,
    Expression<int>? ttlMs,
    Expression<int>? version,
    Expression<int>? sizeBytes,
    Expression<int>? lastAccessedMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (namespace != null) 'namespace': namespace,
      if (userScope != null) 'user_scope': userScope,
      if (payload != null) 'payload': payload,
      if (savedAtMs != null) 'saved_at_ms': savedAtMs,
      if (ttlMs != null) 'ttl_ms': ttlMs,
      if (version != null) 'version': version,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (lastAccessedMs != null) 'last_accessed_ms': lastAccessedMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ApiCacheEntriesCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? namespace,
    Value<String>? userScope,
    Value<String>? payload,
    Value<int>? savedAtMs,
    Value<int>? ttlMs,
    Value<int>? version,
    Value<int>? sizeBytes,
    Value<int>? lastAccessedMs,
    Value<int>? rowid,
  }) {
    return ApiCacheEntriesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      namespace: namespace ?? this.namespace,
      userScope: userScope ?? this.userScope,
      payload: payload ?? this.payload,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      ttlMs: ttlMs ?? this.ttlMs,
      version: version ?? this.version,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      lastAccessedMs: lastAccessedMs ?? this.lastAccessedMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (namespace.present) {
      map['namespace'] = Variable<String>(namespace.value);
    }
    if (userScope.present) {
      map['user_scope'] = Variable<String>(userScope.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (savedAtMs.present) {
      map['saved_at_ms'] = Variable<int>(savedAtMs.value);
    }
    if (ttlMs.present) {
      map['ttl_ms'] = Variable<int>(ttlMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (lastAccessedMs.present) {
      map['last_accessed_ms'] = Variable<int>(lastAccessedMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApiCacheEntriesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('namespace: $namespace, ')
          ..write('userScope: $userScope, ')
          ..write('payload: $payload, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('ttlMs: $ttlMs, ')
          ..write('version: $version, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('lastAccessedMs: $lastAccessedMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatOutboxEntriesTable extends ChatOutboxEntries
    with TableInfo<$ChatOutboxEntriesTable, ChatOutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatOutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localMessageIdMeta = const VerificationMeta(
    'localMessageId',
  );
  @override
  late final GeneratedColumn<String> localMessageId = GeneratedColumn<String>(
    'local_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _otherUserIdMeta = const VerificationMeta(
    'otherUserId',
  );
  @override
  late final GeneratedColumn<String> otherUserId = GeneratedColumn<String>(
    'other_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageTypeMeta = const VerificationMeta(
    'messageType',
  );
  @override
  late final GeneratedColumn<String> messageType = GeneratedColumn<String>(
    'message_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaMetadataJsonMeta = const VerificationMeta(
    'mediaMetadataJson',
  );
  @override
  late final GeneratedColumn<String> mediaMetadataJson =
      GeneratedColumn<String>(
        'media_metadata_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localThumbnailPathMeta =
      const VerificationMeta('localThumbnailPath');
  @override
  late final GeneratedColumn<String> localThumbnailPath =
      GeneratedColumn<String>(
        'local_thumbnail_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _uploadFilenameMeta = const VerificationMeta(
    'uploadFilename',
  );
  @override
  late final GeneratedColumn<String> uploadFilename = GeneratedColumn<String>(
    'upload_filename',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadContentTypeMeta = const VerificationMeta(
    'uploadContentType',
  );
  @override
  late final GeneratedColumn<String> uploadContentType =
      GeneratedColumn<String>(
        'upload_content_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remoteMediaUrlMeta = const VerificationMeta(
    'remoteMediaUrl',
  );
  @override
  late final GeneratedColumn<String> remoteMediaUrl = GeneratedColumn<String>(
    'remote_media_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteThumbnailUrlMeta =
      const VerificationMeta('remoteThumbnailUrl');
  @override
  late final GeneratedColumn<String> remoteThumbnailUrl =
      GeneratedColumn<String>(
        'remote_thumbnail_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _processingStageMeta = const VerificationMeta(
    'processingStage',
  );
  @override
  late final GeneratedColumn<String> processingStage = GeneratedColumn<String>(
    'processing_stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('send'),
  );
  static const VerificationMeta _lastFailureStageMeta = const VerificationMeta(
    'lastFailureStage',
  );
  @override
  late final GeneratedColumn<String> lastFailureStage = GeneratedColumn<String>(
    'last_failure_stage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _nextRetryAtMeta = const VerificationMeta(
    'nextRetryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
    'next_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    localMessageId,
    conversationId,
    otherUserId,
    messageType,
    content,
    payloadJson,
    mediaMetadataJson,
    localFilePath,
    localThumbnailPath,
    uploadFilename,
    uploadContentType,
    remoteMediaUrl,
    remoteThumbnailUrl,
    status,
    processingStage,
    lastFailureStage,
    attemptCount,
    progress,
    nextRetryAt,
    lastError,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatOutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('local_message_id')) {
      context.handle(
        _localMessageIdMeta,
        localMessageId.isAcceptableOrUnknown(
          data['local_message_id']!,
          _localMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localMessageIdMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    }
    if (data.containsKey('other_user_id')) {
      context.handle(
        _otherUserIdMeta,
        otherUserId.isAcceptableOrUnknown(
          data['other_user_id']!,
          _otherUserIdMeta,
        ),
      );
    }
    if (data.containsKey('message_type')) {
      context.handle(
        _messageTypeMeta,
        messageType.isAcceptableOrUnknown(
          data['message_type']!,
          _messageTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_messageTypeMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('media_metadata_json')) {
      context.handle(
        _mediaMetadataJsonMeta,
        mediaMetadataJson.isAcceptableOrUnknown(
          data['media_metadata_json']!,
          _mediaMetadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    }
    if (data.containsKey('local_thumbnail_path')) {
      context.handle(
        _localThumbnailPathMeta,
        localThumbnailPath.isAcceptableOrUnknown(
          data['local_thumbnail_path']!,
          _localThumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('upload_filename')) {
      context.handle(
        _uploadFilenameMeta,
        uploadFilename.isAcceptableOrUnknown(
          data['upload_filename']!,
          _uploadFilenameMeta,
        ),
      );
    }
    if (data.containsKey('upload_content_type')) {
      context.handle(
        _uploadContentTypeMeta,
        uploadContentType.isAcceptableOrUnknown(
          data['upload_content_type']!,
          _uploadContentTypeMeta,
        ),
      );
    }
    if (data.containsKey('remote_media_url')) {
      context.handle(
        _remoteMediaUrlMeta,
        remoteMediaUrl.isAcceptableOrUnknown(
          data['remote_media_url']!,
          _remoteMediaUrlMeta,
        ),
      );
    }
    if (data.containsKey('remote_thumbnail_url')) {
      context.handle(
        _remoteThumbnailUrlMeta,
        remoteThumbnailUrl.isAcceptableOrUnknown(
          data['remote_thumbnail_url']!,
          _remoteThumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('processing_stage')) {
      context.handle(
        _processingStageMeta,
        processingStage.isAcceptableOrUnknown(
          data['processing_stage']!,
          _processingStageMeta,
        ),
      );
    }
    if (data.containsKey('last_failure_stage')) {
      context.handle(
        _lastFailureStageMeta,
        lastFailureStage.isAcceptableOrUnknown(
          data['last_failure_stage']!,
          _lastFailureStageMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
        _nextRetryAtMeta,
        nextRetryAt.isAcceptableOrUnknown(
          data['next_retry_at']!,
          _nextRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerUserId, localMessageId},
  ];
  @override
  ChatOutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatOutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      localMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_message_id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      ),
      otherUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}other_user_id'],
      ),
      messageType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_type'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      ),
      mediaMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_metadata_json'],
      ),
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      ),
      localThumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_thumbnail_path'],
      ),
      uploadFilename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_filename'],
      ),
      uploadContentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_content_type'],
      ),
      remoteMediaUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_media_url'],
      ),
      remoteThumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_thumbnail_url'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      processingStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processing_stage'],
      )!,
      lastFailureStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_failure_stage'],
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      nextRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_retry_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChatOutboxEntriesTable createAlias(String alias) {
    return $ChatOutboxEntriesTable(attachedDatabase, alias);
  }
}

class ChatOutboxEntry extends DataClass implements Insertable<ChatOutboxEntry> {
  final int id;
  final String ownerUserId;
  final String localMessageId;
  final String? conversationId;
  final String? otherUserId;
  final String messageType;
  final String content;
  final String? payloadJson;
  final String? mediaMetadataJson;
  final String? localFilePath;
  final String? localThumbnailPath;
  final String? uploadFilename;
  final String? uploadContentType;
  final String? remoteMediaUrl;
  final String? remoteThumbnailUrl;
  final String status;
  final String processingStage;
  final String? lastFailureStage;
  final int attemptCount;
  final double progress;
  final DateTime? nextRetryAt;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ChatOutboxEntry({
    required this.id,
    required this.ownerUserId,
    required this.localMessageId,
    this.conversationId,
    this.otherUserId,
    required this.messageType,
    required this.content,
    this.payloadJson,
    this.mediaMetadataJson,
    this.localFilePath,
    this.localThumbnailPath,
    this.uploadFilename,
    this.uploadContentType,
    this.remoteMediaUrl,
    this.remoteThumbnailUrl,
    required this.status,
    required this.processingStage,
    this.lastFailureStage,
    required this.attemptCount,
    required this.progress,
    this.nextRetryAt,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['local_message_id'] = Variable<String>(localMessageId);
    if (!nullToAbsent || conversationId != null) {
      map['conversation_id'] = Variable<String>(conversationId);
    }
    if (!nullToAbsent || otherUserId != null) {
      map['other_user_id'] = Variable<String>(otherUserId);
    }
    map['message_type'] = Variable<String>(messageType);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || payloadJson != null) {
      map['payload_json'] = Variable<String>(payloadJson);
    }
    if (!nullToAbsent || mediaMetadataJson != null) {
      map['media_metadata_json'] = Variable<String>(mediaMetadataJson);
    }
    if (!nullToAbsent || localFilePath != null) {
      map['local_file_path'] = Variable<String>(localFilePath);
    }
    if (!nullToAbsent || localThumbnailPath != null) {
      map['local_thumbnail_path'] = Variable<String>(localThumbnailPath);
    }
    if (!nullToAbsent || uploadFilename != null) {
      map['upload_filename'] = Variable<String>(uploadFilename);
    }
    if (!nullToAbsent || uploadContentType != null) {
      map['upload_content_type'] = Variable<String>(uploadContentType);
    }
    if (!nullToAbsent || remoteMediaUrl != null) {
      map['remote_media_url'] = Variable<String>(remoteMediaUrl);
    }
    if (!nullToAbsent || remoteThumbnailUrl != null) {
      map['remote_thumbnail_url'] = Variable<String>(remoteThumbnailUrl);
    }
    map['status'] = Variable<String>(status);
    map['processing_stage'] = Variable<String>(processingStage);
    if (!nullToAbsent || lastFailureStage != null) {
      map['last_failure_stage'] = Variable<String>(lastFailureStage);
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChatOutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return ChatOutboxEntriesCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      localMessageId: Value(localMessageId),
      conversationId: conversationId == null && nullToAbsent
          ? const Value.absent()
          : Value(conversationId),
      otherUserId: otherUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(otherUserId),
      messageType: Value(messageType),
      content: Value(content),
      payloadJson: payloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadJson),
      mediaMetadataJson: mediaMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaMetadataJson),
      localFilePath: localFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localFilePath),
      localThumbnailPath: localThumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localThumbnailPath),
      uploadFilename: uploadFilename == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadFilename),
      uploadContentType: uploadContentType == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadContentType),
      remoteMediaUrl: remoteMediaUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteMediaUrl),
      remoteThumbnailUrl: remoteThumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteThumbnailUrl),
      status: Value(status),
      processingStage: Value(processingStage),
      lastFailureStage: lastFailureStage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFailureStage),
      attemptCount: Value(attemptCount),
      progress: Value(progress),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChatOutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatOutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      localMessageId: serializer.fromJson<String>(json['localMessageId']),
      conversationId: serializer.fromJson<String?>(json['conversationId']),
      otherUserId: serializer.fromJson<String?>(json['otherUserId']),
      messageType: serializer.fromJson<String>(json['messageType']),
      content: serializer.fromJson<String>(json['content']),
      payloadJson: serializer.fromJson<String?>(json['payloadJson']),
      mediaMetadataJson: serializer.fromJson<String?>(
        json['mediaMetadataJson'],
      ),
      localFilePath: serializer.fromJson<String?>(json['localFilePath']),
      localThumbnailPath: serializer.fromJson<String?>(
        json['localThumbnailPath'],
      ),
      uploadFilename: serializer.fromJson<String?>(json['uploadFilename']),
      uploadContentType: serializer.fromJson<String?>(
        json['uploadContentType'],
      ),
      remoteMediaUrl: serializer.fromJson<String?>(json['remoteMediaUrl']),
      remoteThumbnailUrl: serializer.fromJson<String?>(
        json['remoteThumbnailUrl'],
      ),
      status: serializer.fromJson<String>(json['status']),
      processingStage: serializer.fromJson<String>(json['processingStage']),
      lastFailureStage: serializer.fromJson<String?>(json['lastFailureStage']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      progress: serializer.fromJson<double>(json['progress']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'localMessageId': serializer.toJson<String>(localMessageId),
      'conversationId': serializer.toJson<String?>(conversationId),
      'otherUserId': serializer.toJson<String?>(otherUserId),
      'messageType': serializer.toJson<String>(messageType),
      'content': serializer.toJson<String>(content),
      'payloadJson': serializer.toJson<String?>(payloadJson),
      'mediaMetadataJson': serializer.toJson<String?>(mediaMetadataJson),
      'localFilePath': serializer.toJson<String?>(localFilePath),
      'localThumbnailPath': serializer.toJson<String?>(localThumbnailPath),
      'uploadFilename': serializer.toJson<String?>(uploadFilename),
      'uploadContentType': serializer.toJson<String?>(uploadContentType),
      'remoteMediaUrl': serializer.toJson<String?>(remoteMediaUrl),
      'remoteThumbnailUrl': serializer.toJson<String?>(remoteThumbnailUrl),
      'status': serializer.toJson<String>(status),
      'processingStage': serializer.toJson<String>(processingStage),
      'lastFailureStage': serializer.toJson<String?>(lastFailureStage),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'progress': serializer.toJson<double>(progress),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChatOutboxEntry copyWith({
    int? id,
    String? ownerUserId,
    String? localMessageId,
    Value<String?> conversationId = const Value.absent(),
    Value<String?> otherUserId = const Value.absent(),
    String? messageType,
    String? content,
    Value<String?> payloadJson = const Value.absent(),
    Value<String?> mediaMetadataJson = const Value.absent(),
    Value<String?> localFilePath = const Value.absent(),
    Value<String?> localThumbnailPath = const Value.absent(),
    Value<String?> uploadFilename = const Value.absent(),
    Value<String?> uploadContentType = const Value.absent(),
    Value<String?> remoteMediaUrl = const Value.absent(),
    Value<String?> remoteThumbnailUrl = const Value.absent(),
    String? status,
    String? processingStage,
    Value<String?> lastFailureStage = const Value.absent(),
    int? attemptCount,
    double? progress,
    Value<DateTime?> nextRetryAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ChatOutboxEntry(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    localMessageId: localMessageId ?? this.localMessageId,
    conversationId: conversationId.present
        ? conversationId.value
        : this.conversationId,
    otherUserId: otherUserId.present ? otherUserId.value : this.otherUserId,
    messageType: messageType ?? this.messageType,
    content: content ?? this.content,
    payloadJson: payloadJson.present ? payloadJson.value : this.payloadJson,
    mediaMetadataJson: mediaMetadataJson.present
        ? mediaMetadataJson.value
        : this.mediaMetadataJson,
    localFilePath: localFilePath.present
        ? localFilePath.value
        : this.localFilePath,
    localThumbnailPath: localThumbnailPath.present
        ? localThumbnailPath.value
        : this.localThumbnailPath,
    uploadFilename: uploadFilename.present
        ? uploadFilename.value
        : this.uploadFilename,
    uploadContentType: uploadContentType.present
        ? uploadContentType.value
        : this.uploadContentType,
    remoteMediaUrl: remoteMediaUrl.present
        ? remoteMediaUrl.value
        : this.remoteMediaUrl,
    remoteThumbnailUrl: remoteThumbnailUrl.present
        ? remoteThumbnailUrl.value
        : this.remoteThumbnailUrl,
    status: status ?? this.status,
    processingStage: processingStage ?? this.processingStage,
    lastFailureStage: lastFailureStage.present
        ? lastFailureStage.value
        : this.lastFailureStage,
    attemptCount: attemptCount ?? this.attemptCount,
    progress: progress ?? this.progress,
    nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChatOutboxEntry copyWithCompanion(ChatOutboxEntriesCompanion data) {
    return ChatOutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      localMessageId: data.localMessageId.present
          ? data.localMessageId.value
          : this.localMessageId,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      otherUserId: data.otherUserId.present
          ? data.otherUserId.value
          : this.otherUserId,
      messageType: data.messageType.present
          ? data.messageType.value
          : this.messageType,
      content: data.content.present ? data.content.value : this.content,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      mediaMetadataJson: data.mediaMetadataJson.present
          ? data.mediaMetadataJson.value
          : this.mediaMetadataJson,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      localThumbnailPath: data.localThumbnailPath.present
          ? data.localThumbnailPath.value
          : this.localThumbnailPath,
      uploadFilename: data.uploadFilename.present
          ? data.uploadFilename.value
          : this.uploadFilename,
      uploadContentType: data.uploadContentType.present
          ? data.uploadContentType.value
          : this.uploadContentType,
      remoteMediaUrl: data.remoteMediaUrl.present
          ? data.remoteMediaUrl.value
          : this.remoteMediaUrl,
      remoteThumbnailUrl: data.remoteThumbnailUrl.present
          ? data.remoteThumbnailUrl.value
          : this.remoteThumbnailUrl,
      status: data.status.present ? data.status.value : this.status,
      processingStage: data.processingStage.present
          ? data.processingStage.value
          : this.processingStage,
      lastFailureStage: data.lastFailureStage.present
          ? data.lastFailureStage.value
          : this.lastFailureStage,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      progress: data.progress.present ? data.progress.value : this.progress,
      nextRetryAt: data.nextRetryAt.present
          ? data.nextRetryAt.value
          : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatOutboxEntry(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('localMessageId: $localMessageId, ')
          ..write('conversationId: $conversationId, ')
          ..write('otherUserId: $otherUserId, ')
          ..write('messageType: $messageType, ')
          ..write('content: $content, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('mediaMetadataJson: $mediaMetadataJson, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('localThumbnailPath: $localThumbnailPath, ')
          ..write('uploadFilename: $uploadFilename, ')
          ..write('uploadContentType: $uploadContentType, ')
          ..write('remoteMediaUrl: $remoteMediaUrl, ')
          ..write('remoteThumbnailUrl: $remoteThumbnailUrl, ')
          ..write('status: $status, ')
          ..write('processingStage: $processingStage, ')
          ..write('lastFailureStage: $lastFailureStage, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('progress: $progress, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerUserId,
    localMessageId,
    conversationId,
    otherUserId,
    messageType,
    content,
    payloadJson,
    mediaMetadataJson,
    localFilePath,
    localThumbnailPath,
    uploadFilename,
    uploadContentType,
    remoteMediaUrl,
    remoteThumbnailUrl,
    status,
    processingStage,
    lastFailureStage,
    attemptCount,
    progress,
    nextRetryAt,
    lastError,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatOutboxEntry &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.localMessageId == this.localMessageId &&
          other.conversationId == this.conversationId &&
          other.otherUserId == this.otherUserId &&
          other.messageType == this.messageType &&
          other.content == this.content &&
          other.payloadJson == this.payloadJson &&
          other.mediaMetadataJson == this.mediaMetadataJson &&
          other.localFilePath == this.localFilePath &&
          other.localThumbnailPath == this.localThumbnailPath &&
          other.uploadFilename == this.uploadFilename &&
          other.uploadContentType == this.uploadContentType &&
          other.remoteMediaUrl == this.remoteMediaUrl &&
          other.remoteThumbnailUrl == this.remoteThumbnailUrl &&
          other.status == this.status &&
          other.processingStage == this.processingStage &&
          other.lastFailureStage == this.lastFailureStage &&
          other.attemptCount == this.attemptCount &&
          other.progress == this.progress &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ChatOutboxEntriesCompanion extends UpdateCompanion<ChatOutboxEntry> {
  final Value<int> id;
  final Value<String> ownerUserId;
  final Value<String> localMessageId;
  final Value<String?> conversationId;
  final Value<String?> otherUserId;
  final Value<String> messageType;
  final Value<String> content;
  final Value<String?> payloadJson;
  final Value<String?> mediaMetadataJson;
  final Value<String?> localFilePath;
  final Value<String?> localThumbnailPath;
  final Value<String?> uploadFilename;
  final Value<String?> uploadContentType;
  final Value<String?> remoteMediaUrl;
  final Value<String?> remoteThumbnailUrl;
  final Value<String> status;
  final Value<String> processingStage;
  final Value<String?> lastFailureStage;
  final Value<int> attemptCount;
  final Value<double> progress;
  final Value<DateTime?> nextRetryAt;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ChatOutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.localMessageId = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.otherUserId = const Value.absent(),
    this.messageType = const Value.absent(),
    this.content = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.mediaMetadataJson = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.localThumbnailPath = const Value.absent(),
    this.uploadFilename = const Value.absent(),
    this.uploadContentType = const Value.absent(),
    this.remoteMediaUrl = const Value.absent(),
    this.remoteThumbnailUrl = const Value.absent(),
    this.status = const Value.absent(),
    this.processingStage = const Value.absent(),
    this.lastFailureStage = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.progress = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ChatOutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String ownerUserId,
    required String localMessageId,
    this.conversationId = const Value.absent(),
    this.otherUserId = const Value.absent(),
    required String messageType,
    this.content = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.mediaMetadataJson = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.localThumbnailPath = const Value.absent(),
    this.uploadFilename = const Value.absent(),
    this.uploadContentType = const Value.absent(),
    this.remoteMediaUrl = const Value.absent(),
    this.remoteThumbnailUrl = const Value.absent(),
    this.status = const Value.absent(),
    this.processingStage = const Value.absent(),
    this.lastFailureStage = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.progress = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       localMessageId = Value(localMessageId),
       messageType = Value(messageType);
  static Insertable<ChatOutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? ownerUserId,
    Expression<String>? localMessageId,
    Expression<String>? conversationId,
    Expression<String>? otherUserId,
    Expression<String>? messageType,
    Expression<String>? content,
    Expression<String>? payloadJson,
    Expression<String>? mediaMetadataJson,
    Expression<String>? localFilePath,
    Expression<String>? localThumbnailPath,
    Expression<String>? uploadFilename,
    Expression<String>? uploadContentType,
    Expression<String>? remoteMediaUrl,
    Expression<String>? remoteThumbnailUrl,
    Expression<String>? status,
    Expression<String>? processingStage,
    Expression<String>? lastFailureStage,
    Expression<int>? attemptCount,
    Expression<double>? progress,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (localMessageId != null) 'local_message_id': localMessageId,
      if (conversationId != null) 'conversation_id': conversationId,
      if (otherUserId != null) 'other_user_id': otherUserId,
      if (messageType != null) 'message_type': messageType,
      if (content != null) 'content': content,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (mediaMetadataJson != null) 'media_metadata_json': mediaMetadataJson,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (localThumbnailPath != null)
        'local_thumbnail_path': localThumbnailPath,
      if (uploadFilename != null) 'upload_filename': uploadFilename,
      if (uploadContentType != null) 'upload_content_type': uploadContentType,
      if (remoteMediaUrl != null) 'remote_media_url': remoteMediaUrl,
      if (remoteThumbnailUrl != null)
        'remote_thumbnail_url': remoteThumbnailUrl,
      if (status != null) 'status': status,
      if (processingStage != null) 'processing_stage': processingStage,
      if (lastFailureStage != null) 'last_failure_stage': lastFailureStage,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (progress != null) 'progress': progress,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ChatOutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerUserId,
    Value<String>? localMessageId,
    Value<String?>? conversationId,
    Value<String?>? otherUserId,
    Value<String>? messageType,
    Value<String>? content,
    Value<String?>? payloadJson,
    Value<String?>? mediaMetadataJson,
    Value<String?>? localFilePath,
    Value<String?>? localThumbnailPath,
    Value<String?>? uploadFilename,
    Value<String?>? uploadContentType,
    Value<String?>? remoteMediaUrl,
    Value<String?>? remoteThumbnailUrl,
    Value<String>? status,
    Value<String>? processingStage,
    Value<String?>? lastFailureStage,
    Value<int>? attemptCount,
    Value<double>? progress,
    Value<DateTime?>? nextRetryAt,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ChatOutboxEntriesCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      localMessageId: localMessageId ?? this.localMessageId,
      conversationId: conversationId ?? this.conversationId,
      otherUserId: otherUserId ?? this.otherUserId,
      messageType: messageType ?? this.messageType,
      content: content ?? this.content,
      payloadJson: payloadJson ?? this.payloadJson,
      mediaMetadataJson: mediaMetadataJson ?? this.mediaMetadataJson,
      localFilePath: localFilePath ?? this.localFilePath,
      localThumbnailPath: localThumbnailPath ?? this.localThumbnailPath,
      uploadFilename: uploadFilename ?? this.uploadFilename,
      uploadContentType: uploadContentType ?? this.uploadContentType,
      remoteMediaUrl: remoteMediaUrl ?? this.remoteMediaUrl,
      remoteThumbnailUrl: remoteThumbnailUrl ?? this.remoteThumbnailUrl,
      status: status ?? this.status,
      processingStage: processingStage ?? this.processingStage,
      lastFailureStage: lastFailureStage ?? this.lastFailureStage,
      attemptCount: attemptCount ?? this.attemptCount,
      progress: progress ?? this.progress,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (localMessageId.present) {
      map['local_message_id'] = Variable<String>(localMessageId.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (otherUserId.present) {
      map['other_user_id'] = Variable<String>(otherUserId.value);
    }
    if (messageType.present) {
      map['message_type'] = Variable<String>(messageType.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (mediaMetadataJson.present) {
      map['media_metadata_json'] = Variable<String>(mediaMetadataJson.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (localThumbnailPath.present) {
      map['local_thumbnail_path'] = Variable<String>(localThumbnailPath.value);
    }
    if (uploadFilename.present) {
      map['upload_filename'] = Variable<String>(uploadFilename.value);
    }
    if (uploadContentType.present) {
      map['upload_content_type'] = Variable<String>(uploadContentType.value);
    }
    if (remoteMediaUrl.present) {
      map['remote_media_url'] = Variable<String>(remoteMediaUrl.value);
    }
    if (remoteThumbnailUrl.present) {
      map['remote_thumbnail_url'] = Variable<String>(remoteThumbnailUrl.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (processingStage.present) {
      map['processing_stage'] = Variable<String>(processingStage.value);
    }
    if (lastFailureStage.present) {
      map['last_failure_stage'] = Variable<String>(lastFailureStage.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatOutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('localMessageId: $localMessageId, ')
          ..write('conversationId: $conversationId, ')
          ..write('otherUserId: $otherUserId, ')
          ..write('messageType: $messageType, ')
          ..write('content: $content, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('mediaMetadataJson: $mediaMetadataJson, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('localThumbnailPath: $localThumbnailPath, ')
          ..write('uploadFilename: $uploadFilename, ')
          ..write('uploadContentType: $uploadContentType, ')
          ..write('remoteMediaUrl: $remoteMediaUrl, ')
          ..write('remoteThumbnailUrl: $remoteThumbnailUrl, ')
          ..write('status: $status, ')
          ..write('processingStage: $processingStage, ')
          ..write('lastFailureStage: $lastFailureStage, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('progress: $progress, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FeatureCacheEntriesTable extends FeatureCacheEntries
    with TableInfo<$FeatureCacheEntriesTable, FeatureCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeatureCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _namespaceMeta = const VerificationMeta(
    'namespace',
  );
  @override
  late final GeneratedColumn<String> namespace = GeneratedColumn<String>(
    'namespace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryKeyMeta = const VerificationMeta(
    'entryKey',
  );
  @override
  late final GeneratedColumn<String> entryKey = GeneratedColumn<String>(
    'entry_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMsMeta = const VerificationMeta(
    'savedAtMs',
  );
  @override
  late final GeneratedColumn<int> savedAtMs = GeneratedColumn<int>(
    'saved_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ttlMsMeta = const VerificationMeta('ttlMs');
  @override
  late final GeneratedColumn<int> ttlMs = GeneratedColumn<int>(
    'ttl_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAccessedMsMeta = const VerificationMeta(
    'lastAccessedMs',
  );
  @override
  late final GeneratedColumn<int> lastAccessedMs = GeneratedColumn<int>(
    'last_accessed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    namespace,
    entryKey,
    payload,
    savedAtMs,
    ttlMs,
    lastAccessedMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feature_cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeatureCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('namespace')) {
      context.handle(
        _namespaceMeta,
        namespace.isAcceptableOrUnknown(data['namespace']!, _namespaceMeta),
      );
    } else if (isInserting) {
      context.missing(_namespaceMeta);
    }
    if (data.containsKey('entry_key')) {
      context.handle(
        _entryKeyMeta,
        entryKey.isAcceptableOrUnknown(data['entry_key']!, _entryKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_entryKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('saved_at_ms')) {
      context.handle(
        _savedAtMsMeta,
        savedAtMs.isAcceptableOrUnknown(data['saved_at_ms']!, _savedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMsMeta);
    }
    if (data.containsKey('ttl_ms')) {
      context.handle(
        _ttlMsMeta,
        ttlMs.isAcceptableOrUnknown(data['ttl_ms']!, _ttlMsMeta),
      );
    }
    if (data.containsKey('last_accessed_ms')) {
      context.handle(
        _lastAccessedMsMeta,
        lastAccessedMs.isAcceptableOrUnknown(
          data['last_accessed_ms']!,
          _lastAccessedMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAccessedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {namespace, entryKey};
  @override
  FeatureCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeatureCacheEntry(
      namespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}namespace'],
      )!,
      entryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      savedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at_ms'],
      )!,
      ttlMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ttl_ms'],
      ),
      lastAccessedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_accessed_ms'],
      )!,
    );
  }

  @override
  $FeatureCacheEntriesTable createAlias(String alias) {
    return $FeatureCacheEntriesTable(attachedDatabase, alias);
  }
}

class FeatureCacheEntry extends DataClass
    implements Insertable<FeatureCacheEntry> {
  final String namespace;
  final String entryKey;
  final String payload;
  final int savedAtMs;
  final int? ttlMs;
  final int lastAccessedMs;
  const FeatureCacheEntry({
    required this.namespace,
    required this.entryKey,
    required this.payload,
    required this.savedAtMs,
    this.ttlMs,
    required this.lastAccessedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['namespace'] = Variable<String>(namespace);
    map['entry_key'] = Variable<String>(entryKey);
    map['payload'] = Variable<String>(payload);
    map['saved_at_ms'] = Variable<int>(savedAtMs);
    if (!nullToAbsent || ttlMs != null) {
      map['ttl_ms'] = Variable<int>(ttlMs);
    }
    map['last_accessed_ms'] = Variable<int>(lastAccessedMs);
    return map;
  }

  FeatureCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return FeatureCacheEntriesCompanion(
      namespace: Value(namespace),
      entryKey: Value(entryKey),
      payload: Value(payload),
      savedAtMs: Value(savedAtMs),
      ttlMs: ttlMs == null && nullToAbsent
          ? const Value.absent()
          : Value(ttlMs),
      lastAccessedMs: Value(lastAccessedMs),
    );
  }

  factory FeatureCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeatureCacheEntry(
      namespace: serializer.fromJson<String>(json['namespace']),
      entryKey: serializer.fromJson<String>(json['entryKey']),
      payload: serializer.fromJson<String>(json['payload']),
      savedAtMs: serializer.fromJson<int>(json['savedAtMs']),
      ttlMs: serializer.fromJson<int?>(json['ttlMs']),
      lastAccessedMs: serializer.fromJson<int>(json['lastAccessedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'namespace': serializer.toJson<String>(namespace),
      'entryKey': serializer.toJson<String>(entryKey),
      'payload': serializer.toJson<String>(payload),
      'savedAtMs': serializer.toJson<int>(savedAtMs),
      'ttlMs': serializer.toJson<int?>(ttlMs),
      'lastAccessedMs': serializer.toJson<int>(lastAccessedMs),
    };
  }

  FeatureCacheEntry copyWith({
    String? namespace,
    String? entryKey,
    String? payload,
    int? savedAtMs,
    Value<int?> ttlMs = const Value.absent(),
    int? lastAccessedMs,
  }) => FeatureCacheEntry(
    namespace: namespace ?? this.namespace,
    entryKey: entryKey ?? this.entryKey,
    payload: payload ?? this.payload,
    savedAtMs: savedAtMs ?? this.savedAtMs,
    ttlMs: ttlMs.present ? ttlMs.value : this.ttlMs,
    lastAccessedMs: lastAccessedMs ?? this.lastAccessedMs,
  );
  FeatureCacheEntry copyWithCompanion(FeatureCacheEntriesCompanion data) {
    return FeatureCacheEntry(
      namespace: data.namespace.present ? data.namespace.value : this.namespace,
      entryKey: data.entryKey.present ? data.entryKey.value : this.entryKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      savedAtMs: data.savedAtMs.present ? data.savedAtMs.value : this.savedAtMs,
      ttlMs: data.ttlMs.present ? data.ttlMs.value : this.ttlMs,
      lastAccessedMs: data.lastAccessedMs.present
          ? data.lastAccessedMs.value
          : this.lastAccessedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeatureCacheEntry(')
          ..write('namespace: $namespace, ')
          ..write('entryKey: $entryKey, ')
          ..write('payload: $payload, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('ttlMs: $ttlMs, ')
          ..write('lastAccessedMs: $lastAccessedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    namespace,
    entryKey,
    payload,
    savedAtMs,
    ttlMs,
    lastAccessedMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeatureCacheEntry &&
          other.namespace == this.namespace &&
          other.entryKey == this.entryKey &&
          other.payload == this.payload &&
          other.savedAtMs == this.savedAtMs &&
          other.ttlMs == this.ttlMs &&
          other.lastAccessedMs == this.lastAccessedMs);
}

class FeatureCacheEntriesCompanion extends UpdateCompanion<FeatureCacheEntry> {
  final Value<String> namespace;
  final Value<String> entryKey;
  final Value<String> payload;
  final Value<int> savedAtMs;
  final Value<int?> ttlMs;
  final Value<int> lastAccessedMs;
  final Value<int> rowid;
  const FeatureCacheEntriesCompanion({
    this.namespace = const Value.absent(),
    this.entryKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.savedAtMs = const Value.absent(),
    this.ttlMs = const Value.absent(),
    this.lastAccessedMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeatureCacheEntriesCompanion.insert({
    required String namespace,
    required String entryKey,
    required String payload,
    required int savedAtMs,
    this.ttlMs = const Value.absent(),
    required int lastAccessedMs,
    this.rowid = const Value.absent(),
  }) : namespace = Value(namespace),
       entryKey = Value(entryKey),
       payload = Value(payload),
       savedAtMs = Value(savedAtMs),
       lastAccessedMs = Value(lastAccessedMs);
  static Insertable<FeatureCacheEntry> custom({
    Expression<String>? namespace,
    Expression<String>? entryKey,
    Expression<String>? payload,
    Expression<int>? savedAtMs,
    Expression<int>? ttlMs,
    Expression<int>? lastAccessedMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (namespace != null) 'namespace': namespace,
      if (entryKey != null) 'entry_key': entryKey,
      if (payload != null) 'payload': payload,
      if (savedAtMs != null) 'saved_at_ms': savedAtMs,
      if (ttlMs != null) 'ttl_ms': ttlMs,
      if (lastAccessedMs != null) 'last_accessed_ms': lastAccessedMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeatureCacheEntriesCompanion copyWith({
    Value<String>? namespace,
    Value<String>? entryKey,
    Value<String>? payload,
    Value<int>? savedAtMs,
    Value<int?>? ttlMs,
    Value<int>? lastAccessedMs,
    Value<int>? rowid,
  }) {
    return FeatureCacheEntriesCompanion(
      namespace: namespace ?? this.namespace,
      entryKey: entryKey ?? this.entryKey,
      payload: payload ?? this.payload,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      ttlMs: ttlMs ?? this.ttlMs,
      lastAccessedMs: lastAccessedMs ?? this.lastAccessedMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (namespace.present) {
      map['namespace'] = Variable<String>(namespace.value);
    }
    if (entryKey.present) {
      map['entry_key'] = Variable<String>(entryKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (savedAtMs.present) {
      map['saved_at_ms'] = Variable<int>(savedAtMs.value);
    }
    if (ttlMs.present) {
      map['ttl_ms'] = Variable<int>(ttlMs.value);
    }
    if (lastAccessedMs.present) {
      map['last_accessed_ms'] = Variable<int>(lastAccessedMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeatureCacheEntriesCompanion(')
          ..write('namespace: $namespace, ')
          ..write('entryKey: $entryKey, ')
          ..write('payload: $payload, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('ttlMs: $ttlMs, ')
          ..write('lastAccessedMs: $lastAccessedMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferenceEntriesTable extends PreferenceEntries
    with TableInfo<$PreferenceEntriesTable, PreferenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferenceEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _prefKeyMeta = const VerificationMeta(
    'prefKey',
  );
  @override
  late final GeneratedColumn<String> prefKey = GeneratedColumn<String>(
    'pref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stringValueMeta = const VerificationMeta(
    'stringValue',
  );
  @override
  late final GeneratedColumn<String> stringValue = GeneratedColumn<String>(
    'string_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intValueMeta = const VerificationMeta(
    'intValue',
  );
  @override
  late final GeneratedColumn<int> intValue = GeneratedColumn<int>(
    'int_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _boolValueMeta = const VerificationMeta(
    'boolValue',
  );
  @override
  late final GeneratedColumn<int> boolValue = GeneratedColumn<int>(
    'bool_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedAtMsMeta = const VerificationMeta(
    'savedAtMs',
  );
  @override
  late final GeneratedColumn<int> savedAtMs = GeneratedColumn<int>(
    'saved_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    prefKey,
    stringValue,
    intValue,
    boolValue,
    savedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preference_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferenceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pref_key')) {
      context.handle(
        _prefKeyMeta,
        prefKey.isAcceptableOrUnknown(data['pref_key']!, _prefKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_prefKeyMeta);
    }
    if (data.containsKey('string_value')) {
      context.handle(
        _stringValueMeta,
        stringValue.isAcceptableOrUnknown(
          data['string_value']!,
          _stringValueMeta,
        ),
      );
    }
    if (data.containsKey('int_value')) {
      context.handle(
        _intValueMeta,
        intValue.isAcceptableOrUnknown(data['int_value']!, _intValueMeta),
      );
    }
    if (data.containsKey('bool_value')) {
      context.handle(
        _boolValueMeta,
        boolValue.isAcceptableOrUnknown(data['bool_value']!, _boolValueMeta),
      );
    }
    if (data.containsKey('saved_at_ms')) {
      context.handle(
        _savedAtMsMeta,
        savedAtMs.isAcceptableOrUnknown(data['saved_at_ms']!, _savedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {prefKey};
  @override
  PreferenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferenceEntry(
      prefKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pref_key'],
      )!,
      stringValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}string_value'],
      ),
      intValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}int_value'],
      ),
      boolValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bool_value'],
      ),
      savedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at_ms'],
      )!,
    );
  }

  @override
  $PreferenceEntriesTable createAlias(String alias) {
    return $PreferenceEntriesTable(attachedDatabase, alias);
  }
}

class PreferenceEntry extends DataClass implements Insertable<PreferenceEntry> {
  final String prefKey;
  final String? stringValue;
  final int? intValue;
  final int? boolValue;
  final int savedAtMs;
  const PreferenceEntry({
    required this.prefKey,
    this.stringValue,
    this.intValue,
    this.boolValue,
    required this.savedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pref_key'] = Variable<String>(prefKey);
    if (!nullToAbsent || stringValue != null) {
      map['string_value'] = Variable<String>(stringValue);
    }
    if (!nullToAbsent || intValue != null) {
      map['int_value'] = Variable<int>(intValue);
    }
    if (!nullToAbsent || boolValue != null) {
      map['bool_value'] = Variable<int>(boolValue);
    }
    map['saved_at_ms'] = Variable<int>(savedAtMs);
    return map;
  }

  PreferenceEntriesCompanion toCompanion(bool nullToAbsent) {
    return PreferenceEntriesCompanion(
      prefKey: Value(prefKey),
      stringValue: stringValue == null && nullToAbsent
          ? const Value.absent()
          : Value(stringValue),
      intValue: intValue == null && nullToAbsent
          ? const Value.absent()
          : Value(intValue),
      boolValue: boolValue == null && nullToAbsent
          ? const Value.absent()
          : Value(boolValue),
      savedAtMs: Value(savedAtMs),
    );
  }

  factory PreferenceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferenceEntry(
      prefKey: serializer.fromJson<String>(json['prefKey']),
      stringValue: serializer.fromJson<String?>(json['stringValue']),
      intValue: serializer.fromJson<int?>(json['intValue']),
      boolValue: serializer.fromJson<int?>(json['boolValue']),
      savedAtMs: serializer.fromJson<int>(json['savedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'prefKey': serializer.toJson<String>(prefKey),
      'stringValue': serializer.toJson<String?>(stringValue),
      'intValue': serializer.toJson<int?>(intValue),
      'boolValue': serializer.toJson<int?>(boolValue),
      'savedAtMs': serializer.toJson<int>(savedAtMs),
    };
  }

  PreferenceEntry copyWith({
    String? prefKey,
    Value<String?> stringValue = const Value.absent(),
    Value<int?> intValue = const Value.absent(),
    Value<int?> boolValue = const Value.absent(),
    int? savedAtMs,
  }) => PreferenceEntry(
    prefKey: prefKey ?? this.prefKey,
    stringValue: stringValue.present ? stringValue.value : this.stringValue,
    intValue: intValue.present ? intValue.value : this.intValue,
    boolValue: boolValue.present ? boolValue.value : this.boolValue,
    savedAtMs: savedAtMs ?? this.savedAtMs,
  );
  PreferenceEntry copyWithCompanion(PreferenceEntriesCompanion data) {
    return PreferenceEntry(
      prefKey: data.prefKey.present ? data.prefKey.value : this.prefKey,
      stringValue: data.stringValue.present
          ? data.stringValue.value
          : this.stringValue,
      intValue: data.intValue.present ? data.intValue.value : this.intValue,
      boolValue: data.boolValue.present ? data.boolValue.value : this.boolValue,
      savedAtMs: data.savedAtMs.present ? data.savedAtMs.value : this.savedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferenceEntry(')
          ..write('prefKey: $prefKey, ')
          ..write('stringValue: $stringValue, ')
          ..write('intValue: $intValue, ')
          ..write('boolValue: $boolValue, ')
          ..write('savedAtMs: $savedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(prefKey, stringValue, intValue, boolValue, savedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferenceEntry &&
          other.prefKey == this.prefKey &&
          other.stringValue == this.stringValue &&
          other.intValue == this.intValue &&
          other.boolValue == this.boolValue &&
          other.savedAtMs == this.savedAtMs);
}

class PreferenceEntriesCompanion extends UpdateCompanion<PreferenceEntry> {
  final Value<String> prefKey;
  final Value<String?> stringValue;
  final Value<int?> intValue;
  final Value<int?> boolValue;
  final Value<int> savedAtMs;
  final Value<int> rowid;
  const PreferenceEntriesCompanion({
    this.prefKey = const Value.absent(),
    this.stringValue = const Value.absent(),
    this.intValue = const Value.absent(),
    this.boolValue = const Value.absent(),
    this.savedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferenceEntriesCompanion.insert({
    required String prefKey,
    this.stringValue = const Value.absent(),
    this.intValue = const Value.absent(),
    this.boolValue = const Value.absent(),
    required int savedAtMs,
    this.rowid = const Value.absent(),
  }) : prefKey = Value(prefKey),
       savedAtMs = Value(savedAtMs);
  static Insertable<PreferenceEntry> custom({
    Expression<String>? prefKey,
    Expression<String>? stringValue,
    Expression<int>? intValue,
    Expression<int>? boolValue,
    Expression<int>? savedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (prefKey != null) 'pref_key': prefKey,
      if (stringValue != null) 'string_value': stringValue,
      if (intValue != null) 'int_value': intValue,
      if (boolValue != null) 'bool_value': boolValue,
      if (savedAtMs != null) 'saved_at_ms': savedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferenceEntriesCompanion copyWith({
    Value<String>? prefKey,
    Value<String?>? stringValue,
    Value<int?>? intValue,
    Value<int?>? boolValue,
    Value<int>? savedAtMs,
    Value<int>? rowid,
  }) {
    return PreferenceEntriesCompanion(
      prefKey: prefKey ?? this.prefKey,
      stringValue: stringValue ?? this.stringValue,
      intValue: intValue ?? this.intValue,
      boolValue: boolValue ?? this.boolValue,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (prefKey.present) {
      map['pref_key'] = Variable<String>(prefKey.value);
    }
    if (stringValue.present) {
      map['string_value'] = Variable<String>(stringValue.value);
    }
    if (intValue.present) {
      map['int_value'] = Variable<int>(intValue.value);
    }
    if (boolValue.present) {
      map['bool_value'] = Variable<int>(boolValue.value);
    }
    if (savedAtMs.present) {
      map['saved_at_ms'] = Variable<int>(savedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferenceEntriesCompanion(')
          ..write('prefKey: $prefKey, ')
          ..write('stringValue: $stringValue, ')
          ..write('intValue: $intValue, ')
          ..write('boolValue: $boolValue, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineActionsTable extends OfflineActions
    with TableInfo<$OfflineActionsTable, OfflineAction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionTypeMeta = const VerificationMeta(
    'actionType',
  );
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
    'action_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectId,
    actionType,
    payload,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_actions';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineAction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
        _actionTypeMeta,
        actionType.isAcceptableOrUnknown(data['action_type']!, _actionTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineAction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineAction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      actionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OfflineActionsTable createAlias(String alias) {
    return $OfflineActionsTable(attachedDatabase, alias);
  }
}

class OfflineAction extends DataClass implements Insertable<OfflineAction> {
  final int id;
  final String subjectId;
  final String actionType;
  final String? payload;
  final DateTime createdAt;
  const OfflineAction({
    required this.id,
    required this.subjectId,
    required this.actionType,
    this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['subject_id'] = Variable<String>(subjectId);
    map['action_type'] = Variable<String>(actionType);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OfflineActionsCompanion toCompanion(bool nullToAbsent) {
    return OfflineActionsCompanion(
      id: Value(id),
      subjectId: Value(subjectId),
      actionType: Value(actionType),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory OfflineAction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineAction(
      id: serializer.fromJson<int>(json['id']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      actionType: serializer.fromJson<String>(json['actionType']),
      payload: serializer.fromJson<String?>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'subjectId': serializer.toJson<String>(subjectId),
      'actionType': serializer.toJson<String>(actionType),
      'payload': serializer.toJson<String?>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OfflineAction copyWith({
    int? id,
    String? subjectId,
    String? actionType,
    Value<String?> payload = const Value.absent(),
    DateTime? createdAt,
  }) => OfflineAction(
    id: id ?? this.id,
    subjectId: subjectId ?? this.subjectId,
    actionType: actionType ?? this.actionType,
    payload: payload.present ? payload.value : this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  OfflineAction copyWithCompanion(OfflineActionsCompanion data) {
    return OfflineAction(
      id: data.id.present ? data.id.value : this.id,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      actionType: data.actionType.present
          ? data.actionType.value
          : this.actionType,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineAction(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('actionType: $actionType, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, subjectId, actionType, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineAction &&
          other.id == this.id &&
          other.subjectId == this.subjectId &&
          other.actionType == this.actionType &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class OfflineActionsCompanion extends UpdateCompanion<OfflineAction> {
  final Value<int> id;
  final Value<String> subjectId;
  final Value<String> actionType;
  final Value<String?> payload;
  final Value<DateTime> createdAt;
  const OfflineActionsCompanion({
    this.id = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.actionType = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OfflineActionsCompanion.insert({
    this.id = const Value.absent(),
    required String subjectId,
    required String actionType,
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : subjectId = Value(subjectId),
       actionType = Value(actionType);
  static Insertable<OfflineAction> custom({
    Expression<int>? id,
    Expression<String>? subjectId,
    Expression<String>? actionType,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectId != null) 'subject_id': subjectId,
      if (actionType != null) 'action_type': actionType,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OfflineActionsCompanion copyWith({
    Value<int>? id,
    Value<String>? subjectId,
    Value<String>? actionType,
    Value<String?>? payload,
    Value<DateTime>? createdAt,
  }) {
    return OfflineActionsCompanion(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      actionType: actionType ?? this.actionType,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineActionsCompanion(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('actionType: $actionType, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ApiCacheEntriesTable apiCacheEntries = $ApiCacheEntriesTable(
    this,
  );
  late final $ChatOutboxEntriesTable chatOutboxEntries =
      $ChatOutboxEntriesTable(this);
  late final $FeatureCacheEntriesTable featureCacheEntries =
      $FeatureCacheEntriesTable(this);
  late final $PreferenceEntriesTable preferenceEntries =
      $PreferenceEntriesTable(this);
  late final $OfflineActionsTable offlineActions = $OfflineActionsTable(this);
  late final ApiCacheDao apiCacheDao = ApiCacheDao(this as AppDatabase);
  late final ChatOutboxDao chatOutboxDao = ChatOutboxDao(this as AppDatabase);
  late final FeatureCacheDao featureCacheDao = FeatureCacheDao(
    this as AppDatabase,
  );
  late final PreferencesDao preferencesDao = PreferencesDao(
    this as AppDatabase,
  );
  late final OfflineActionsDao offlineActionsDao = OfflineActionsDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    apiCacheEntries,
    chatOutboxEntries,
    featureCacheEntries,
    preferenceEntries,
    offlineActions,
  ];
}

typedef $$ApiCacheEntriesTableCreateCompanionBuilder =
    ApiCacheEntriesCompanion Function({
      required String cacheKey,
      required String namespace,
      required String userScope,
      required String payload,
      required int savedAtMs,
      required int ttlMs,
      required int version,
      required int sizeBytes,
      required int lastAccessedMs,
      Value<int> rowid,
    });
typedef $$ApiCacheEntriesTableUpdateCompanionBuilder =
    ApiCacheEntriesCompanion Function({
      Value<String> cacheKey,
      Value<String> namespace,
      Value<String> userScope,
      Value<String> payload,
      Value<int> savedAtMs,
      Value<int> ttlMs,
      Value<int> version,
      Value<int> sizeBytes,
      Value<int> lastAccessedMs,
      Value<int> rowid,
    });

class $$ApiCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ApiCacheEntriesTable> {
  $$ApiCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userScope => $composableBuilder(
    column: $table.userScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ttlMs => $composableBuilder(
    column: $table.ttlMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAccessedMs => $composableBuilder(
    column: $table.lastAccessedMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ApiCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ApiCacheEntriesTable> {
  $$ApiCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userScope => $composableBuilder(
    column: $table.userScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ttlMs => $composableBuilder(
    column: $table.ttlMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAccessedMs => $composableBuilder(
    column: $table.lastAccessedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ApiCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ApiCacheEntriesTable> {
  $$ApiCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get namespace =>
      $composableBuilder(column: $table.namespace, builder: (column) => column);

  GeneratedColumn<String> get userScope =>
      $composableBuilder(column: $table.userScope, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get savedAtMs =>
      $composableBuilder(column: $table.savedAtMs, builder: (column) => column);

  GeneratedColumn<int> get ttlMs =>
      $composableBuilder(column: $table.ttlMs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get lastAccessedMs => $composableBuilder(
    column: $table.lastAccessedMs,
    builder: (column) => column,
  );
}

class $$ApiCacheEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ApiCacheEntriesTable,
          ApiCacheEntry,
          $$ApiCacheEntriesTableFilterComposer,
          $$ApiCacheEntriesTableOrderingComposer,
          $$ApiCacheEntriesTableAnnotationComposer,
          $$ApiCacheEntriesTableCreateCompanionBuilder,
          $$ApiCacheEntriesTableUpdateCompanionBuilder,
          (
            ApiCacheEntry,
            BaseReferences<_$AppDatabase, $ApiCacheEntriesTable, ApiCacheEntry>,
          ),
          ApiCacheEntry,
          PrefetchHooks Function()
        > {
  $$ApiCacheEntriesTableTableManager(
    _$AppDatabase db,
    $ApiCacheEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApiCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApiCacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApiCacheEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> namespace = const Value.absent(),
                Value<String> userScope = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> savedAtMs = const Value.absent(),
                Value<int> ttlMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> lastAccessedMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ApiCacheEntriesCompanion(
                cacheKey: cacheKey,
                namespace: namespace,
                userScope: userScope,
                payload: payload,
                savedAtMs: savedAtMs,
                ttlMs: ttlMs,
                version: version,
                sizeBytes: sizeBytes,
                lastAccessedMs: lastAccessedMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String namespace,
                required String userScope,
                required String payload,
                required int savedAtMs,
                required int ttlMs,
                required int version,
                required int sizeBytes,
                required int lastAccessedMs,
                Value<int> rowid = const Value.absent(),
              }) => ApiCacheEntriesCompanion.insert(
                cacheKey: cacheKey,
                namespace: namespace,
                userScope: userScope,
                payload: payload,
                savedAtMs: savedAtMs,
                ttlMs: ttlMs,
                version: version,
                sizeBytes: sizeBytes,
                lastAccessedMs: lastAccessedMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ApiCacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ApiCacheEntriesTable,
      ApiCacheEntry,
      $$ApiCacheEntriesTableFilterComposer,
      $$ApiCacheEntriesTableOrderingComposer,
      $$ApiCacheEntriesTableAnnotationComposer,
      $$ApiCacheEntriesTableCreateCompanionBuilder,
      $$ApiCacheEntriesTableUpdateCompanionBuilder,
      (
        ApiCacheEntry,
        BaseReferences<_$AppDatabase, $ApiCacheEntriesTable, ApiCacheEntry>,
      ),
      ApiCacheEntry,
      PrefetchHooks Function()
    >;
typedef $$ChatOutboxEntriesTableCreateCompanionBuilder =
    ChatOutboxEntriesCompanion Function({
      Value<int> id,
      required String ownerUserId,
      required String localMessageId,
      Value<String?> conversationId,
      Value<String?> otherUserId,
      required String messageType,
      Value<String> content,
      Value<String?> payloadJson,
      Value<String?> mediaMetadataJson,
      Value<String?> localFilePath,
      Value<String?> localThumbnailPath,
      Value<String?> uploadFilename,
      Value<String?> uploadContentType,
      Value<String?> remoteMediaUrl,
      Value<String?> remoteThumbnailUrl,
      Value<String> status,
      Value<String> processingStage,
      Value<String?> lastFailureStage,
      Value<int> attemptCount,
      Value<double> progress,
      Value<DateTime?> nextRetryAt,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$ChatOutboxEntriesTableUpdateCompanionBuilder =
    ChatOutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> ownerUserId,
      Value<String> localMessageId,
      Value<String?> conversationId,
      Value<String?> otherUserId,
      Value<String> messageType,
      Value<String> content,
      Value<String?> payloadJson,
      Value<String?> mediaMetadataJson,
      Value<String?> localFilePath,
      Value<String?> localThumbnailPath,
      Value<String?> uploadFilename,
      Value<String?> uploadContentType,
      Value<String?> remoteMediaUrl,
      Value<String?> remoteThumbnailUrl,
      Value<String> status,
      Value<String> processingStage,
      Value<String?> lastFailureStage,
      Value<int> attemptCount,
      Value<double> progress,
      Value<DateTime?> nextRetryAt,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$ChatOutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatOutboxEntriesTable> {
  $$ChatOutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localMessageId => $composableBuilder(
    column: $table.localMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get otherUserId => $composableBuilder(
    column: $table.otherUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaMetadataJson => $composableBuilder(
    column: $table.mediaMetadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localThumbnailPath => $composableBuilder(
    column: $table.localThumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadFilename => $composableBuilder(
    column: $table.uploadFilename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadContentType => $composableBuilder(
    column: $table.uploadContentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteMediaUrl => $composableBuilder(
    column: $table.remoteMediaUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteThumbnailUrl => $composableBuilder(
    column: $table.remoteThumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processingStage => $composableBuilder(
    column: $table.processingStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastFailureStage => $composableBuilder(
    column: $table.lastFailureStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatOutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatOutboxEntriesTable> {
  $$ChatOutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localMessageId => $composableBuilder(
    column: $table.localMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get otherUserId => $composableBuilder(
    column: $table.otherUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaMetadataJson => $composableBuilder(
    column: $table.mediaMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localThumbnailPath => $composableBuilder(
    column: $table.localThumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadFilename => $composableBuilder(
    column: $table.uploadFilename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadContentType => $composableBuilder(
    column: $table.uploadContentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteMediaUrl => $composableBuilder(
    column: $table.remoteMediaUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteThumbnailUrl => $composableBuilder(
    column: $table.remoteThumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingStage => $composableBuilder(
    column: $table.processingStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastFailureStage => $composableBuilder(
    column: $table.lastFailureStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatOutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatOutboxEntriesTable> {
  $$ChatOutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localMessageId => $composableBuilder(
    column: $table.localMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get otherUserId => $composableBuilder(
    column: $table.otherUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaMetadataJson => $composableBuilder(
    column: $table.mediaMetadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localThumbnailPath => $composableBuilder(
    column: $table.localThumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadFilename => $composableBuilder(
    column: $table.uploadFilename,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadContentType => $composableBuilder(
    column: $table.uploadContentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteMediaUrl => $composableBuilder(
    column: $table.remoteMediaUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteThumbnailUrl => $composableBuilder(
    column: $table.remoteThumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get processingStage => $composableBuilder(
    column: $table.processingStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastFailureStage => $composableBuilder(
    column: $table.lastFailureStage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ChatOutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatOutboxEntriesTable,
          ChatOutboxEntry,
          $$ChatOutboxEntriesTableFilterComposer,
          $$ChatOutboxEntriesTableOrderingComposer,
          $$ChatOutboxEntriesTableAnnotationComposer,
          $$ChatOutboxEntriesTableCreateCompanionBuilder,
          $$ChatOutboxEntriesTableUpdateCompanionBuilder,
          (
            ChatOutboxEntry,
            BaseReferences<
              _$AppDatabase,
              $ChatOutboxEntriesTable,
              ChatOutboxEntry
            >,
          ),
          ChatOutboxEntry,
          PrefetchHooks Function()
        > {
  $$ChatOutboxEntriesTableTableManager(
    _$AppDatabase db,
    $ChatOutboxEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatOutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatOutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatOutboxEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> localMessageId = const Value.absent(),
                Value<String?> conversationId = const Value.absent(),
                Value<String?> otherUserId = const Value.absent(),
                Value<String> messageType = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> payloadJson = const Value.absent(),
                Value<String?> mediaMetadataJson = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> localThumbnailPath = const Value.absent(),
                Value<String?> uploadFilename = const Value.absent(),
                Value<String?> uploadContentType = const Value.absent(),
                Value<String?> remoteMediaUrl = const Value.absent(),
                Value<String?> remoteThumbnailUrl = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> processingStage = const Value.absent(),
                Value<String?> lastFailureStage = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ChatOutboxEntriesCompanion(
                id: id,
                ownerUserId: ownerUserId,
                localMessageId: localMessageId,
                conversationId: conversationId,
                otherUserId: otherUserId,
                messageType: messageType,
                content: content,
                payloadJson: payloadJson,
                mediaMetadataJson: mediaMetadataJson,
                localFilePath: localFilePath,
                localThumbnailPath: localThumbnailPath,
                uploadFilename: uploadFilename,
                uploadContentType: uploadContentType,
                remoteMediaUrl: remoteMediaUrl,
                remoteThumbnailUrl: remoteThumbnailUrl,
                status: status,
                processingStage: processingStage,
                lastFailureStage: lastFailureStage,
                attemptCount: attemptCount,
                progress: progress,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ownerUserId,
                required String localMessageId,
                Value<String?> conversationId = const Value.absent(),
                Value<String?> otherUserId = const Value.absent(),
                required String messageType,
                Value<String> content = const Value.absent(),
                Value<String?> payloadJson = const Value.absent(),
                Value<String?> mediaMetadataJson = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> localThumbnailPath = const Value.absent(),
                Value<String?> uploadFilename = const Value.absent(),
                Value<String?> uploadContentType = const Value.absent(),
                Value<String?> remoteMediaUrl = const Value.absent(),
                Value<String?> remoteThumbnailUrl = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> processingStage = const Value.absent(),
                Value<String?> lastFailureStage = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ChatOutboxEntriesCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                localMessageId: localMessageId,
                conversationId: conversationId,
                otherUserId: otherUserId,
                messageType: messageType,
                content: content,
                payloadJson: payloadJson,
                mediaMetadataJson: mediaMetadataJson,
                localFilePath: localFilePath,
                localThumbnailPath: localThumbnailPath,
                uploadFilename: uploadFilename,
                uploadContentType: uploadContentType,
                remoteMediaUrl: remoteMediaUrl,
                remoteThumbnailUrl: remoteThumbnailUrl,
                status: status,
                processingStage: processingStage,
                lastFailureStage: lastFailureStage,
                attemptCount: attemptCount,
                progress: progress,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatOutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatOutboxEntriesTable,
      ChatOutboxEntry,
      $$ChatOutboxEntriesTableFilterComposer,
      $$ChatOutboxEntriesTableOrderingComposer,
      $$ChatOutboxEntriesTableAnnotationComposer,
      $$ChatOutboxEntriesTableCreateCompanionBuilder,
      $$ChatOutboxEntriesTableUpdateCompanionBuilder,
      (
        ChatOutboxEntry,
        BaseReferences<_$AppDatabase, $ChatOutboxEntriesTable, ChatOutboxEntry>,
      ),
      ChatOutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$FeatureCacheEntriesTableCreateCompanionBuilder =
    FeatureCacheEntriesCompanion Function({
      required String namespace,
      required String entryKey,
      required String payload,
      required int savedAtMs,
      Value<int?> ttlMs,
      required int lastAccessedMs,
      Value<int> rowid,
    });
typedef $$FeatureCacheEntriesTableUpdateCompanionBuilder =
    FeatureCacheEntriesCompanion Function({
      Value<String> namespace,
      Value<String> entryKey,
      Value<String> payload,
      Value<int> savedAtMs,
      Value<int?> ttlMs,
      Value<int> lastAccessedMs,
      Value<int> rowid,
    });

class $$FeatureCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FeatureCacheEntriesTable> {
  $$FeatureCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryKey => $composableBuilder(
    column: $table.entryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ttlMs => $composableBuilder(
    column: $table.ttlMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAccessedMs => $composableBuilder(
    column: $table.lastAccessedMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeatureCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FeatureCacheEntriesTable> {
  $$FeatureCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryKey => $composableBuilder(
    column: $table.entryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ttlMs => $composableBuilder(
    column: $table.ttlMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAccessedMs => $composableBuilder(
    column: $table.lastAccessedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeatureCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeatureCacheEntriesTable> {
  $$FeatureCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get namespace =>
      $composableBuilder(column: $table.namespace, builder: (column) => column);

  GeneratedColumn<String> get entryKey =>
      $composableBuilder(column: $table.entryKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get savedAtMs =>
      $composableBuilder(column: $table.savedAtMs, builder: (column) => column);

  GeneratedColumn<int> get ttlMs =>
      $composableBuilder(column: $table.ttlMs, builder: (column) => column);

  GeneratedColumn<int> get lastAccessedMs => $composableBuilder(
    column: $table.lastAccessedMs,
    builder: (column) => column,
  );
}

class $$FeatureCacheEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeatureCacheEntriesTable,
          FeatureCacheEntry,
          $$FeatureCacheEntriesTableFilterComposer,
          $$FeatureCacheEntriesTableOrderingComposer,
          $$FeatureCacheEntriesTableAnnotationComposer,
          $$FeatureCacheEntriesTableCreateCompanionBuilder,
          $$FeatureCacheEntriesTableUpdateCompanionBuilder,
          (
            FeatureCacheEntry,
            BaseReferences<
              _$AppDatabase,
              $FeatureCacheEntriesTable,
              FeatureCacheEntry
            >,
          ),
          FeatureCacheEntry,
          PrefetchHooks Function()
        > {
  $$FeatureCacheEntriesTableTableManager(
    _$AppDatabase db,
    $FeatureCacheEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeatureCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeatureCacheEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FeatureCacheEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> namespace = const Value.absent(),
                Value<String> entryKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> savedAtMs = const Value.absent(),
                Value<int?> ttlMs = const Value.absent(),
                Value<int> lastAccessedMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeatureCacheEntriesCompanion(
                namespace: namespace,
                entryKey: entryKey,
                payload: payload,
                savedAtMs: savedAtMs,
                ttlMs: ttlMs,
                lastAccessedMs: lastAccessedMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String namespace,
                required String entryKey,
                required String payload,
                required int savedAtMs,
                Value<int?> ttlMs = const Value.absent(),
                required int lastAccessedMs,
                Value<int> rowid = const Value.absent(),
              }) => FeatureCacheEntriesCompanion.insert(
                namespace: namespace,
                entryKey: entryKey,
                payload: payload,
                savedAtMs: savedAtMs,
                ttlMs: ttlMs,
                lastAccessedMs: lastAccessedMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeatureCacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeatureCacheEntriesTable,
      FeatureCacheEntry,
      $$FeatureCacheEntriesTableFilterComposer,
      $$FeatureCacheEntriesTableOrderingComposer,
      $$FeatureCacheEntriesTableAnnotationComposer,
      $$FeatureCacheEntriesTableCreateCompanionBuilder,
      $$FeatureCacheEntriesTableUpdateCompanionBuilder,
      (
        FeatureCacheEntry,
        BaseReferences<
          _$AppDatabase,
          $FeatureCacheEntriesTable,
          FeatureCacheEntry
        >,
      ),
      FeatureCacheEntry,
      PrefetchHooks Function()
    >;
typedef $$PreferenceEntriesTableCreateCompanionBuilder =
    PreferenceEntriesCompanion Function({
      required String prefKey,
      Value<String?> stringValue,
      Value<int?> intValue,
      Value<int?> boolValue,
      required int savedAtMs,
      Value<int> rowid,
    });
typedef $$PreferenceEntriesTableUpdateCompanionBuilder =
    PreferenceEntriesCompanion Function({
      Value<String> prefKey,
      Value<String?> stringValue,
      Value<int?> intValue,
      Value<int?> boolValue,
      Value<int> savedAtMs,
      Value<int> rowid,
    });

class $$PreferenceEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferenceEntriesTable> {
  $$PreferenceEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get prefKey => $composableBuilder(
    column: $table.prefKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stringValue => $composableBuilder(
    column: $table.stringValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intValue => $composableBuilder(
    column: $table.intValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get boolValue => $composableBuilder(
    column: $table.boolValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferenceEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferenceEntriesTable> {
  $$PreferenceEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get prefKey => $composableBuilder(
    column: $table.prefKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stringValue => $composableBuilder(
    column: $table.stringValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intValue => $composableBuilder(
    column: $table.intValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get boolValue => $composableBuilder(
    column: $table.boolValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferenceEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferenceEntriesTable> {
  $$PreferenceEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get prefKey =>
      $composableBuilder(column: $table.prefKey, builder: (column) => column);

  GeneratedColumn<String> get stringValue => $composableBuilder(
    column: $table.stringValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intValue =>
      $composableBuilder(column: $table.intValue, builder: (column) => column);

  GeneratedColumn<int> get boolValue =>
      $composableBuilder(column: $table.boolValue, builder: (column) => column);

  GeneratedColumn<int> get savedAtMs =>
      $composableBuilder(column: $table.savedAtMs, builder: (column) => column);
}

class $$PreferenceEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferenceEntriesTable,
          PreferenceEntry,
          $$PreferenceEntriesTableFilterComposer,
          $$PreferenceEntriesTableOrderingComposer,
          $$PreferenceEntriesTableAnnotationComposer,
          $$PreferenceEntriesTableCreateCompanionBuilder,
          $$PreferenceEntriesTableUpdateCompanionBuilder,
          (
            PreferenceEntry,
            BaseReferences<
              _$AppDatabase,
              $PreferenceEntriesTable,
              PreferenceEntry
            >,
          ),
          PreferenceEntry,
          PrefetchHooks Function()
        > {
  $$PreferenceEntriesTableTableManager(
    _$AppDatabase db,
    $PreferenceEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferenceEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferenceEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferenceEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> prefKey = const Value.absent(),
                Value<String?> stringValue = const Value.absent(),
                Value<int?> intValue = const Value.absent(),
                Value<int?> boolValue = const Value.absent(),
                Value<int> savedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferenceEntriesCompanion(
                prefKey: prefKey,
                stringValue: stringValue,
                intValue: intValue,
                boolValue: boolValue,
                savedAtMs: savedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String prefKey,
                Value<String?> stringValue = const Value.absent(),
                Value<int?> intValue = const Value.absent(),
                Value<int?> boolValue = const Value.absent(),
                required int savedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => PreferenceEntriesCompanion.insert(
                prefKey: prefKey,
                stringValue: stringValue,
                intValue: intValue,
                boolValue: boolValue,
                savedAtMs: savedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferenceEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferenceEntriesTable,
      PreferenceEntry,
      $$PreferenceEntriesTableFilterComposer,
      $$PreferenceEntriesTableOrderingComposer,
      $$PreferenceEntriesTableAnnotationComposer,
      $$PreferenceEntriesTableCreateCompanionBuilder,
      $$PreferenceEntriesTableUpdateCompanionBuilder,
      (
        PreferenceEntry,
        BaseReferences<_$AppDatabase, $PreferenceEntriesTable, PreferenceEntry>,
      ),
      PreferenceEntry,
      PrefetchHooks Function()
    >;
typedef $$OfflineActionsTableCreateCompanionBuilder =
    OfflineActionsCompanion Function({
      Value<int> id,
      required String subjectId,
      required String actionType,
      Value<String?> payload,
      Value<DateTime> createdAt,
    });
typedef $$OfflineActionsTableUpdateCompanionBuilder =
    OfflineActionsCompanion Function({
      Value<int> id,
      Value<String> subjectId,
      Value<String> actionType,
      Value<String?> payload,
      Value<DateTime> createdAt,
    });

class $$OfflineActionsTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineActionsTable> {
  $$OfflineActionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineActionsTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineActionsTable> {
  $$OfflineActionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineActionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineActionsTable> {
  $$OfflineActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OfflineActionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineActionsTable,
          OfflineAction,
          $$OfflineActionsTableFilterComposer,
          $$OfflineActionsTableOrderingComposer,
          $$OfflineActionsTableAnnotationComposer,
          $$OfflineActionsTableCreateCompanionBuilder,
          $$OfflineActionsTableUpdateCompanionBuilder,
          (
            OfflineAction,
            BaseReferences<_$AppDatabase, $OfflineActionsTable, OfflineAction>,
          ),
          OfflineAction,
          PrefetchHooks Function()
        > {
  $$OfflineActionsTableTableManager(
    _$AppDatabase db,
    $OfflineActionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> actionType = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OfflineActionsCompanion(
                id: id,
                subjectId: subjectId,
                actionType: actionType,
                payload: payload,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String subjectId,
                required String actionType,
                Value<String?> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OfflineActionsCompanion.insert(
                id: id,
                subjectId: subjectId,
                actionType: actionType,
                payload: payload,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineActionsTable,
      OfflineAction,
      $$OfflineActionsTableFilterComposer,
      $$OfflineActionsTableOrderingComposer,
      $$OfflineActionsTableAnnotationComposer,
      $$OfflineActionsTableCreateCompanionBuilder,
      $$OfflineActionsTableUpdateCompanionBuilder,
      (
        OfflineAction,
        BaseReferences<_$AppDatabase, $OfflineActionsTable, OfflineAction>,
      ),
      OfflineAction,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ApiCacheEntriesTableTableManager get apiCacheEntries =>
      $$ApiCacheEntriesTableTableManager(_db, _db.apiCacheEntries);
  $$ChatOutboxEntriesTableTableManager get chatOutboxEntries =>
      $$ChatOutboxEntriesTableTableManager(_db, _db.chatOutboxEntries);
  $$FeatureCacheEntriesTableTableManager get featureCacheEntries =>
      $$FeatureCacheEntriesTableTableManager(_db, _db.featureCacheEntries);
  $$PreferenceEntriesTableTableManager get preferenceEntries =>
      $$PreferenceEntriesTableTableManager(_db, _db.preferenceEntries);
  $$OfflineActionsTableTableManager get offlineActions =>
      $$OfflineActionsTableTableManager(_db, _db.offlineActions);
}
