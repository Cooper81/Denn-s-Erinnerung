import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import 'agenda.dart';
import 'database.dart';
import 'settings.dart';

/// Was Android den Erinnerungen erlaubt.
class Permissions {
  const Permissions({
    this.notifications = true,
    this.exactAlarms = true,
    this.battery = true,
    this.calendar = true,
  });

  /// Die App darf den Kalender lesen.
  final bool calendar;

  final bool notifications;
  final bool exactAlarms;

  /// Die Akku-Optimierung bremst die App nicht.
  final bool battery;
}

/// Die Brücke zum Android-Teil, der die Alarme stellt.
class ReminderPlatform {
  static const _channel = MethodChannel('denns/reminders');

  /// Ruft [onConfirmed], wenn in einer Benachrichtigung bestätigt wurde.
  void listen(void Function()? onConfirmed) => _channel.setMethodCallHandler(
    onConfirmed == null ? null : (_) async => onConfirmed(),
  );

  Future<void> sync(String plan) => _channel.invokeMethod('sync', plan);

  Future<List<({int eventId, int day, DateTime at})>> drain() async {
    final list = await _channel.invokeListMethod<Map>('drain') ?? const [];
    return [
      for (final c in list)
        (
          eventId: c['eventId'] as int,
          day: c['day'] as int,
          at: DateTime.fromMillisecondsSinceEpoch(c['at'] as int),
        ),
    ];
  }

  Future<Permissions> status() async {
    final map = await _channel.invokeMapMethod<String, bool>('status');
    return Permissions(
      notifications: map?['notifications'] ?? true,
      exactAlarms: map?['exactAlarms'] ?? true,
      battery: map?['battery'] ?? true,
      calendar: map?['calendar'] ?? true,
    );
  }

  Future<void> request(String what) => _channel.invokeMethod('request', what);

  /// Öffnet die Android-Einstellungen für den Klingelton.
  Future<void> chooseSound() => _channel.invokeMethod('chooseSound');

  Future<String> version() async =>
      await _channel.invokeMethod<String>('version') ?? '';

  Future<List<({int id, String name, String account})>> calendars() async {
    final list = await _channel.invokeListMethod<Map>('calendars') ?? const [];
    return [
      for (final c in list)
        (
          id: c['id'] as int,
          name: c['name'] as String,
          account: c['account'] as String,
        ),
    ];
  }

  /// An welchen Tagen der Kalender pausiert.
  Future<List<Pause>> pauses() async {
    final list = await _channel.invokeListMethod<Map>('pauses') ?? const [];
    return [
      for (final p in list)
        Pause(p['day'] as int, {
          ...(p['targets'] as List).cast<int>(),
        }, p['reason'] as String),
    ];
  }

  /// Die nächsten Termine, die zum Wort im Kalender passen.
  Future<List<CalendarMatch>> preview(String word, int? calendarId) async {
    final list =
        await _channel.invokeListMethod<Map>(
          'preview',
          jsonEncode({'word': word, 'calendarId': ?calendarId}),
        ) ??
        const [];
    return [
      for (final m in list)
        CalendarMatch(
          m['title'] as String,
          m['first'] as int,
          m['last'] as int,
          DateTime.fromMillisecondsSinceEpoch(m['begin'] as int),
          m['allDay'] as bool,
        ),
    ];
  }
}

class CalendarMatch {
  const CalendarMatch(
    this.title,
    this.firstDay,
    this.lastDay,
    this.begin,
    this.allDay,
  );

  final String title;
  final int firstDay;
  final int lastDay;
  final DateTime begin;
  final bool allDay;
}

final reminderPlatformProvider = Provider((ref) => ReminderPlatform());

/// Alles, was Android braucht, um ohne die App zu erinnern.
String buildPlan(
  List<Event> events,
  List<Completion> completions, [
  List<CalendarRule> rules = const [],
  AppSettings settings = const AppSettings(),
]) => jsonEncode({
  'calendar': [
    for (final r in rules)
      {
        'id': r.id,
        'word': r.word,
        'calendarId': ?r.calendarId,
        'pause': r.pause,
        'targets': r.targetIds.toList(),
        'name': r.name,
        'note': r.note,
        'amount': r.amount,
        'unit': r.unit,
        'before': r.before,
        'fromEnd': r.fromEnd,
        'atMinute': ?r.atMinute,
        'nagMinutes': r.nagMinutes,
        'nagCount': ?r.nagCount,
      },
  ],
  'texts': {
    'channel': tr('Erinnerungen'),
    'title': tr('Aktivität um {0} ⏰'),
    'confirm': tr('Bestätigen'),
    'later': tr('30 Min. später'),
    'five': tr('5 Min. später'),
    'use24h': appUse24h,
    'sound': settings.sound,
    'vibrate': settings.vibrate,
  },
  'events': [
    for (final e in events)
      if (e.enabled)
        {
          'id': e.id,
          'name': e.name,
          'note': e.note,
          'day': e.day,
          'minute': e.minute,
          'repeat': e.repeat.index,
          'weekdays': e.weekdays,
          'nagMinutes': e.nagMinutes,
          // Fehlt: bis zur Bestätigung.
          'nagCount': ?e.nagCount,
          'done': [
            for (final c in completions)
              if (c.eventId == e.id) c.day,
          ],
        },
  ],
});

/// Holt Bestätigungen ab und übergibt Android den neuen Stand.
Future<void> syncReminders(
  AppDatabase database,
  ReminderPlatform platform,
) async {
  final confirmed = await platform.drain();
  var events = await database.select(database.events).get();
  final ids = {for (final e in events) e.id};
  for (final c in confirmed) {
    // Das Ereignis kann inzwischen gelöscht sein.
    if (ids.contains(c.eventId)) {
      await database.confirmOccurrence(c.eventId, c.day, c.at);
    }
  }
  events = await database.select(database.events).get();
  final completions = await database.select(database.completions).get();
  final rules = await database.select(database.calendarRules).get();
  final settings = await database.loadSettings();
  settings.apply();
  await platform.sync(buildPlan(events, completions, rules, settings));
}
