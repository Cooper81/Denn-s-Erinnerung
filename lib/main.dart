import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Die Sprache des Handys, solange keine andere gewählt ist.
  final device = PlatformDispatcher.instance.locale.languageCode;
  runApp(
    ProviderScope(
      child: DennsErinnerungApp(
        language: device == 'de' ? 'de' : 'en',
        checkUpdates: true,
      ),
    ),
  );
}
