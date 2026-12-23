import 'dart:convert';

import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/recurrence.dart';
import 'package:denns_erinnerung/data/reminder_platform.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _Fake extends ReminderPlatform {
  List<({int eventId, int day, DateTime at})> queued = [];
  Map<String, dynamic> plan = {};

  @override
  Future<List<({int eventId, int day, DateTime at})>> drain() async {
    final result = queued;
    queued = [];
    return result;
  }

  @override
  Future<void> sync(String json) async =>
      plan = jsonDecode(json) as Map<String, dynamic>;
}

void main() {
  test('Bestätigungen aus der Benachrichtigung landen in der App', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    for (final (name, on) in [('an', true), ('aus', false)]) {
      await database.saveEvent(
        EventsCompanion.insert(
          name: name,
          day: 20261223,
          minute: 480,
          repeat: Repeat.daily,
          enabled: Value(on),
        ),
      );
    }
    final at = DateTime(2026, 12, 23, 8, 1);
    final platform = _Fake()
      ..queued = [
        (eventId: 1, day: 20261223, at: at),
        // Inzwischen gelöscht.
        (eventId: 99, day: 20261223, at: at),
      ];

    await syncReminders(database, platform);

    expect(await database.select(database.completions).get(), hasLength(1));
    final events = platform.plan['events'] as List;
    expect(events, hasLength(1));
    expect(events.single['done'], [20261223]);
    expect(events.single['nagMinutes'], 5);
    expect(events.single.containsKey('nagCount'), isFalse);
    expect((platform.plan['texts'] as Map)['later'], '30 Min. später');
  });
}
