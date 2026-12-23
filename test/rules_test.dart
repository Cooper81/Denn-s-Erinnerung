import 'dart:convert';

import 'package:denns_erinnerung/app.dart';
import 'package:denns_erinnerung/data/agenda.dart';
import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/providers.dart';
import 'package:denns_erinnerung/data/recurrence.dart';
import 'package:denns_erinnerung/data/reminder_platform.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Regel anlegen, anzeigen und an Android übergeben', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 915);
    tester.view.devicePixelRatio = 1;
    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const DennsErinnerungApp(language: 'de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kalender-Regeln'));
    await tester.tap(find.text('Kalender-Regeln'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neue Regel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Urlaub');
    await tester.scrollUntilVisible(
      find.text('Speichern'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('Wenn „Urlaub“ im Kalender steht'), findsOneWidget);
    expect(find.text('Alle Erinnerungen pausieren'), findsOneWidget);

    final rules = await database.select(database.calendarRules).get();
    final plan = jsonDecode(buildPlan(const [], const [], rules)) as Map;
    final rule = (plan['calendar'] as List).single as Map;
    expect(rule['word'], 'Urlaub');
    expect(rule['pause'], isTrue);
    expect(rule['targets'], isEmpty);
    expect(rule.containsKey('calendarId'), isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await database.close();
  });

  test('pausierte Ereignisse stehen nicht unter Heute', () {
    const event = Event(
      id: 1,
      name: 'Tabletten',
      note: '',
      day: 20261223,
      minute: 480,
      repeat: Repeat.daily,
      weekdays: 0,
      enabled: true,
      nagMinutes: 5,
    );
    final items = todayItems(
      [event],
      const [],
      DateTime(2026, 12, 23, 12),
      const [Pause(20261223, {}, 'Urlaub')],
    );
    expect(items, isEmpty);

    // Ein einmaliges bleibt unter Demnächst sichtbar.
    final later = upcomingItems(
      [event.copyWith(repeat: Repeat.once)],
      const [],
      DateTime(2026, 12, 23, 12),
      const [Pause(20261223, {}, 'Urlaub')],
    );
    expect(later.single.pausedBy, 'Urlaub');
    expect(
      pauseReason(
        const [
          Pause(20261223, {2}, 'Urlaub'),
        ],
        1,
        20261223,
      ),
      isNull,
    );
  });
}
