import 'dart:io';
import 'dart:ui' as ui;

import 'package:denns_erinnerung/app.dart';
import 'package:denns_erinnerung/data/database.dart';
import 'package:denns_erinnerung/data/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Mit SHOTS=1 entstehen Bilder in APK/.
Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
  if (Platform.environment['SHOTS'] != '1') return;
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage('assets/branding/logo.png'),
      key.currentContext!,
    );
  });
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('APK/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  late AppDatabase database;

  Future<GlobalKey> start(WidgetTester tester, String language) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    database = AppDatabase(NativeDatabase.memory());
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: RepaintBoundary(
          key: key,
          child: DennsErinnerungApp(language: language),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return key;
  }

  /// Baum abbauen, damit keine Zeitgeber von Uhr und Datenbank übrig bleiben.
  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (language, title) in [('de', 'DEMNÄCHST'), ('en', 'UPCOMING')]) {
    testWidgets('Startseite auf kleinem Handy ($language)', (tester) async {
      await start(tester, language);
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
      await stop(tester);
    });
  }

  testWidgets('Anlegen, anzeigen und bestätigen', (tester) async {
    final key = await start(tester, 'de');
    await tester.tap(find.text('Neues Ereignis'));
    await tester.pumpAndSettle();

    Future<void> tapText(String text) async {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    // Ohne Namen wird nichts gespeichert.
    await tapText('Speichern');
    await tester.drag(find.byType(ListView), const Offset(0, 800));
    await tester.pumpAndSettle();
    expect(find.text('Bitte gib einen Namen ein.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Stempeln');
    await tapText('Wöchentlich');
    // Für das Bild zwei weitere Tage wählen.
    if (Platform.environment['SHOTS'] == '1') {
      await tapText('Mo');
      await tapText('Fr');
    }
    await tester.drag(find.byType(ListView), const Offset(0, 800));
    await tester.pumpAndSettle();
    await shot(tester, key, 'eingabe');
    await tapText('Speichern');

    // Der Vorschlag liegt eine Stunde voraus, kurz vor Mitternacht morgen.
    final tomorrow = DateTime.now().hour == 23;
    await tester.tap(find.text(tomorrow ? 'DEMNÄCHST' : 'HEUTE'));
    await tester.pumpAndSettle();
    expect(find.text('Stempeln'), findsOneWidget);
    await shot(tester, key, 'liste');
    // Vor der Uhrzeit lässt sich nichts bestätigen.
    expect(find.text('Bestätigen'), findsNothing);
    if (!tomorrow) {
      // Auf heute 0 Uhr gestellt ist der Termin fällig.
      final event = (await database.select(database.events).get()).single;
      await database.update(database.events).replace(event.copyWith(minute: 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bestätigen'));
      await tester.pumpAndSettle();
      expect(find.text('Hier ist nichts.'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await stop(tester);
  });
}
