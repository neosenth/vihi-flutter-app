import 'package:drift/drift.dart';

@DataClassName('OfflineAction')
class OfflineActions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get subjectId => text().named('subject_id')();
  TextColumn get actionType => text()(); // 'like', 'unlike', 'comment'
  TextColumn get payload => text().nullable()(); // JSON for comment etc
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
