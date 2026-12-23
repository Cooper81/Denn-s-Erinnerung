import 'dart:convert';

import 'package:denns_erinnerung/app.dart';
import 'package:denns_erinnerung/core/l10n/l10n.dart';
import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/providers.dart';
import 'package:denns_erinnerung/data/reminder_platform.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Sprache wechseln und Vorgabe übernehmen', (tester) async {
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
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    // Die Seite bleibt offen und ist sofort übersetzt.
    expect(find.text('Settings'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Off'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    final settings = await database.loadSettings();
    expect(settings.language, 'en');
    expect(settings.nagCount, 0);
    final plan = jsonDecode(buildPlan(const [], const [], const [], settings));
    expect((plan as Map)['texts']['sound'], isTrue);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New event'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'x');
    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final event = await database.select(database.events).getSingle();
    expect(event.nagCount, 0);

    appLanguage = 'de';
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await database.close();
  });
}
