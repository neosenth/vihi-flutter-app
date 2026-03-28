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
  late final $FeatureCacheEntriesTable featureCacheEntries =
      $FeatureCacheEntriesTable(this);
  late final $PreferenceEntriesTable preferenceEntries =
      $PreferenceEntriesTable(this);
  late final $OfflineActionsTable offlineActions = $OfflineActionsTable(this);
  late final ApiCacheDao apiCacheDao = ApiCacheDao(this as AppDatabase);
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
  $$FeatureCacheEntriesTableTableManager get featureCacheEntries =>
      $$FeatureCacheEntriesTableTableManager(_db, _db.featureCacheEntries);
  $$PreferenceEntriesTableTableManager get preferenceEntries =>
      $$PreferenceEntriesTableTableManager(_db, _db.preferenceEntries);
  $$OfflineActionsTableTableManager get offlineActions =>
      $$OfflineActionsTableTableManager(_db, _db.offlineActions);
}
