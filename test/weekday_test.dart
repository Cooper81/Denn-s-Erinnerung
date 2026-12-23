import 'package:denns_erinnerung/app.dart';
import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/providers.dart';
import 'package:denns_erinnerung/data/recurrence.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Wochentage statt Datum wählen', (tester) async {
    tester.view.physicalSize = const Size(360, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const DennsErinnerungApp(language: 'de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Ereignis'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Stempeln');

    await tester.tap(find.text('Wöchentlich'));
    await tester.pumpAndSettle();
    expect(find.text('Tage in der Woche'), findsOneWidget);
    expect(find.byIcon(Icons.event_rounded), findsNothing);

    // Heute ist vorgewählt; am Ende sollen Montag und Freitag gelten.
    final today = DateTime.now().weekday;
    const names = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    for (final day in [DateTime.monday, DateTime.friday, today]) {
      final keep = day == DateTime.monday || day == DateTime.friday;
      if ((day == today) == keep) continue;
      await tester.tap(find.text(names[day - 1]));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    final event = (await database.select(database.events).get()).single;
    expect(event.repeat, Repeat.weekly);
    expect(
      event.weekdays,
      weekdayBit(DateTime.monday) | weekdayBit(DateTime.friday),
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('Eintraege aus der alten Datenbank bleiben erhalten', () async {
    // So sah die Tabelle bis Version 1.0.0 aus.
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE events (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, note TEXT NOT NULL DEFAULT \'\', '
            'day INTEGER NOT NULL, minute INTEGER NOT NULL, '
            'repeat INTEGER NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, '
            'nag_minutes INTEGER NOT NULL DEFAULT 5, nag_count INTEGER)',
          );
          raw.execute(
            'INSERT INTO events (name, day, minute, repeat) '
            'VALUES (\'Tabletten\', 20261223, 480, 2)',
          );
          raw.userVersion = 3;
        },
      ),
    );
    final event = (await database.select(database.events).get()).single;
    expect(event.name, 'Tabletten');
    expect(event.weekdays, 0);
    await database.close();
  });
}
