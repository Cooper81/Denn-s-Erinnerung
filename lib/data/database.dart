import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'recurrence.dart';
import 'settings.dart';

part 'database.g.dart';

@DataClassName('Event')
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Tag des ersten Termins, zum Beispiel 20261223.
  IntColumn get day => integer()();

  /// Uhrzeit in Minuten seit Mitternacht.
  IntColumn get minute => integer()();
  IntColumn get repeat => intEnum<Repeat>()();

  /// Wochentage bei wöchentlich, siehe [occurrenceOn].
  IntColumn get weekdays => integer().withDefault(const Constant(0))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// Erneutes Erinnern: Abstand in Minuten.
  IntColumn get nagMinutes => integer().withDefault(const Constant(5))();

  /// Wie oft. `null` heißt: bis zur Bestätigung, 0 heißt: aus.
  IntColumn get nagCount => integer().nullable()();
}

/// Ein bestätigter Termin eines Ereignisses.
@DataClassName('Completion')
class Completions extends Table {
  IntColumn get eventId =>
      integer().references(Events, #id, onDelete: KeyAction.cascade)();
  IntColumn get day => integer()();
  DateTimeColumn get confirmedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {eventId, day};
}

/// Wenn im Kalender [word] steht, dann pausieren oder erinnern.
@DataClassName('CalendarRule')
class CalendarRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get word => text()();

  /// `null` heißt: alle Kalender.
  IntColumn get calendarId => integer().nullable()();
  TextColumn get calendarName => text().withDefault(const Constant(''))();

  /// Sonst wird erinnert.
  BoolColumn get pause => boolean().withDefault(const Constant(true))();

  /// Nummern der Ereignisse, die pausieren, mit Komma. Leer heißt: alle.
  TextColumn get targets => text().withDefault(const Constant(''))();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get amount => integer().withDefault(const Constant(0))();

  /// 0 Minuten, 1 Stunden, 2 Tage.
  IntColumn get unit => integer().withDefault(const Constant(0))();
  BoolColumn get before => boolean().withDefault(const Constant(true))();
  BoolColumn get fromEnd => boolean().withDefault(const Constant(false))();

  /// Nur bei Tagen: Uhrzeit in Minuten seit Mitternacht.
  IntColumn get atMinute => integer().nullable()();
  IntColumn get nagMinutes => integer().withDefault(const Constant(5))();
  IntColumn get nagCount => integer().nullable()();
}

/// Die Einstellungen, in einer einzigen Zeile.
@DataClassName('SettingsRow')
class Settings extends Table {
  IntColumn get id => integer()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

extension RuleTargets on CalendarRule {
  Set<int> get targetIds => {
    for (final part in targets.split(',')) ?int.tryParse(part),
  };
}

extension EventStart on Event {
  DateTime get start => DateTime(
    day ~/ 10000,
    day ~/ 100 % 100,
    day % 100,
    minute ~/ 60,
    minute % 60,
  );
}

@DriftDatabase(tables: [Events, Completions, CalendarRules, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'erinnerung'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(calendarRules);
      if (from < 3) await migrator.createTable(settings);
      if (from < 4) await migrator.addColumn(events, events.weekdays);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Stream<List<Event>> watchEvents() => select(events).watch();

  Stream<List<CalendarRule>> watchCalendarRules() =>
      select(calendarRules).watch();

  Future<void> saveCalendarRule(CalendarRulesCompanion rule) =>
      into(calendarRules).insertOnConflictUpdate(rule);

  Future<void> deleteCalendarRule(int id) =>
      (delete(calendarRules)..where((r) => r.id.equals(id))).go();

  Stream<AppSettings> watchSettings() =>
      select(settings)
          .watchSingleOrNull()
          .map((row) => AppSettings.fromJson(row?.json));

  Future<AppSettings> loadSettings() async =>
      AppSettings.fromJson((await select(settings).getSingleOrNull())?.json);

  Future<void> saveSettings(AppSettings value) => into(settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(id: const Value(1), json: value.toJson()),
      );

  Stream<List<Completion>> watchCompletions() => (select(
    completions,
  )..orderBy([(c) => OrderingTerm.desc(c.confirmedAt)])).watch();

  /// Legt an ([id] fehlt) oder ändert ein Ereignis.
  Future<void> saveEvent(EventsCompanion event) =>
      into(events).insertOnConflictUpdate(event);

  Future<void> deleteEvent(int id) =>
      (delete(events)..where((e) => e.id.equals(id))).go();

  Future<void> confirmOccurrence(int eventId, int day, DateTime now) =>
      into(completions).insertOnConflictUpdate(
        CompletionsCompanion.insert(
          eventId: eventId,
          day: day,
          confirmedAt: now,
        ),
      );

  Future<void> undoCompletion(int eventId, int day) => (delete(
    completions,
  )..where((c) => c.eventId.equals(eventId) & c.day.equals(day))).go();
}
