// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_cache_dao.dart';

// ignore_for_file: type=lint
mixin _$FeatureCacheDaoMixin on DatabaseAccessor<AppDatabase> {
  $FeatureCacheEntriesTable get featureCacheEntries =>
      attachedDatabase.featureCacheEntries;
  FeatureCacheDaoManager get managers => FeatureCacheDaoManager(this);
}

class FeatureCacheDaoManager {
  final _$FeatureCacheDaoMixin _db;
  FeatureCacheDaoManager(this._db);
  $$FeatureCacheEntriesTableTableManager get featureCacheEntries =>
      $$FeatureCacheEntriesTableTableManager(
        _db.attachedDatabase,
        _db.featureCacheEntries,
      );
}
