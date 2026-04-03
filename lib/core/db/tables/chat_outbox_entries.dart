import 'package:drift/drift.dart';

@DataClassName('ChatOutboxEntry')
class ChatOutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get ownerUserId => text().named('owner_user_id')();

  TextColumn get localMessageId => text().named('local_message_id')();

  TextColumn get conversationId => text().named('conversation_id').nullable()();

  TextColumn get otherUserId => text().named('other_user_id').nullable()();

  TextColumn get messageType => text().named('message_type')();

  TextColumn get content => text().withDefault(const Constant(''))();

  TextColumn get payloadJson => text().named('payload_json').nullable()();

  TextColumn get mediaMetadataJson =>
      text().named('media_metadata_json').nullable()();

  TextColumn get localFilePath => text().named('local_file_path').nullable()();

  TextColumn get localThumbnailPath =>
      text().named('local_thumbnail_path').nullable()();

  TextColumn get uploadFilename => text().named('upload_filename').nullable()();

  TextColumn get uploadContentType =>
      text().named('upload_content_type').nullable()();

  TextColumn get remoteMediaUrl =>
      text().named('remote_media_url').nullable()();

  TextColumn get remoteThumbnailUrl =>
      text().named('remote_thumbnail_url').nullable()();

  TextColumn get status => text().withDefault(const Constant('queued'))();

  TextColumn get processingStage =>
      text().named('processing_stage').withDefault(const Constant('send'))();

  TextColumn get lastFailureStage =>
      text().named('last_failure_stage').nullable()();

  IntColumn get attemptCount =>
      integer().named('attempt_count').withDefault(const Constant(0))();

  RealColumn get progress =>
      real().withDefault(const Constant(0.0)).named('progress')();

  DateTimeColumn get nextRetryAt =>
      dateTime().named('next_retry_at').nullable()();

  TextColumn get lastError => text().named('last_error').nullable()();

  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    {ownerUserId, localMessageId},
  ];
}
