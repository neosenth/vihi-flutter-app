import 'package:drift/drift.dart';

@DataClassName('OfflineAction')
class OfflineActions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get videoId => text()();
  TextColumn get actionType => text()(); // 'like', 'unlike', 'comment'
  TextColumn get payload => text().nullable()(); // JSON for comment etc
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
