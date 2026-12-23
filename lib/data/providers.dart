import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'agenda.dart';
import 'database.dart';
import 'reminder_platform.dart';
import 'settings.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final eventsProvider = StreamProvider<List<Event>>(
  (ref) => ref.watch(databaseProvider).watchEvents(),
);

final completionsProvider = StreamProvider<List<Completion>>(
  (ref) => ref.watch(databaseProvider).watchCompletions(),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);

final calendarRulesProvider = StreamProvider<List<CalendarRule>>(
  (ref) => ref.watch(databaseProvider).watchCalendarRules(),
);

/// Die Pausen aus dem Kalender. Wird nach jedem Abgleich neu gelesen.
final pausesProvider = FutureProvider<List<Pause>>((ref) async {
  try {
    return await ref.watch(reminderPlatformProvider).pauses();
  } on MissingPluginException {
    return const [];
  }
});

/// Die aktuelle Zeit, zu jeder vollen Minute neu.
final nowProvider = NotifierProvider<_Now, DateTime>(_Now.new);

class _Now extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    ref.onDispose(() => _timer?.cancel());
    final now = DateTime.now();
    _timer = Timer(Duration(seconds: 60 - now.second), ref.invalidateSelf);
    return now;
  }
}
