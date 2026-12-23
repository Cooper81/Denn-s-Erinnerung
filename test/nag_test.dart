import 'package:denns_erinnerung/app.dart';
import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('neues Ereignis mit fester Anzahl speichern', (tester) async {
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
    await tester.tap(find.text('Neues Ereignis'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.schedule_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'x');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Feste Anzahl'));
    await tester.tap(find.text('Feste Anzahl'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.ensureVisible(find.text('Speichern'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final saved = await database.select(database.events).getSingle();
    expect(saved.nagCount, 2);
    expect(saved.nagMinutes, 5);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await database.close();
  });
}
