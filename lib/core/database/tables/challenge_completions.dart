// Drift table for completed local daily and weekly challenges.

import 'package:drift/drift.dart';

@DataClassName('ChallengeCompletionRow')
class ChallengeCompletions extends Table {
  @override
  String get tableName => 'challenge_completions';

  TextColumn get id => text()();
  TextColumn get challengeId => text()();
  TextColumn get periodKey => text()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['UNIQUE(challenge_id, period_key)'];
}
