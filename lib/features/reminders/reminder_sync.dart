import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../data/reminder_platform.dart';

/// Hält die Alarme auf dem Stand der Datenbank: bei jeder Änderung, beim
/// Öffnen der App und nach einer Bestätigung in der Benachrichtigung.
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  late final _platform = ref.read(reminderPlatformProvider);
  late final AppLifecycleListener _lifecycle;

  /// Abgleiche laufen nacheinander, nie gleichzeitig.
  Future<void> _last = Future.value();

  void _sync() {
    final database = ref.read(databaseProvider);
    _last = _last.then((_) async {
      try {
        await syncReminders(database, _platform);
        if (mounted) ref.invalidate(pausesProvider);
      } on MissingPluginException {
        // Ohne Android, zum Beispiel im Test.
      } catch (error, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _sync);
    _platform.listen(_sync);
    ref.listenManual(eventsProvider, (_, next) {
      if (next.hasValue) _sync();
    }, fireImmediately: true);
    ref.listenManual(settingsProvider, (_, next) {
      if (next.hasValue) _sync();
    });
    ref.listenManual(calendarRulesProvider, (_, next) {
      if (next.hasValue) _sync();
    });
    ref.listenManual(completionsProvider, (_, next) {
      if (next.hasValue) _sync();
    });
  }

  @override
  void dispose() {
    _platform.listen(null);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
