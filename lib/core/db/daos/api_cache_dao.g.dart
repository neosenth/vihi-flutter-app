// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_cache_dao.dart';

// ignore_for_file: type=lint
mixin _$ApiCacheDaoMixin on DatabaseAccessor<AppDatabase> {
  $ApiCacheEntriesTable get apiCacheEntries => attachedDatabase.apiCacheEntries;
  ApiCacheDaoManager get managers => ApiCacheDaoManager(this);
}

class ApiCacheDaoManager {
  final _$ApiCacheDaoMixin _db;
  ApiCacheDaoManager(this._db);
  $$ApiCacheEntriesTableTableManager get apiCacheEntries =>
      $$ApiCacheEntriesTableTableManager(
        _db.attachedDatabase,
        _db.apiCacheEntries,
      );
}
