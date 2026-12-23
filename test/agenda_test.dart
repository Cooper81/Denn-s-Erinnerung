import 'package:denns_erinnerung/data/agenda.dart';
import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/recurrence.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> add(String name, int day, Repeat repeat, {bool on = true}) =>
      database.saveEvent(
        EventsCompanion.insert(
          name: name,
          day: day,
          minute: 8 * 60,
          repeat: repeat,
          enabled: Value(on),
        ),
      );

  Future<List<Event>> events() => database.select(database.events).get();
  Future<List<Completion>> done() =>
      database.select(database.completions).get();

  final now = DateTime(2026, 12, 23, 12);

  test('Heute, Demnächst und Bestätigen', () async {
    await add('täglich', 20261201, Repeat.daily);
    await add('verpasst', 20261220, Repeat.once);
    await add('morgen', 20261224, Repeat.once);
    await add('aus', 20261201, Repeat.daily, on: false);

    var today = todayItems(await events(), await done(), now);
    expect(today.map((i) => i.event.name), ['verpasst', 'täglich']);
    expect(today.every((i) => i.overdue), isTrue);

    for (final item in today) {
      await database.confirmOccurrence(item.event.id, dayKey(item.time), now);
    }
    today = todayItems(await events(), await done(), now);
    expect(today, isEmpty);
    final upcoming = upcomingItems(await events(), await done(), now);
    expect(upcoming.map((i) => i.event.name), ['täglich', 'morgen']);
  });

  test('Ändern behält die Zeile, Löschen nimmt Bestätigungen mit', () async {
    await add('alt', 20261223, Repeat.once);
    final event = (await events()).single;
    await database.confirmOccurrence(event.id, 20261223, now);

    await database.saveEvent(
      event.toCompanion(false).copyWith(name: const Value('neu')),
    );
    expect((await events()).single.name, 'neu');
    expect(await done(), hasLength(1));
    expect((await events()).single.nagCount, isNull);

    await database.deleteEvent(event.id);
    expect(await done(), isEmpty);
  });
}
