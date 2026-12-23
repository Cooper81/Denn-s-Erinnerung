import 'database.dart';
import 'recurrence.dart';

/// An [day] pausiert der Kalender die Ereignisse [targets] (leer: alle).
class Pause {
  const Pause(this.day, this.targets, this.reason);

  final int day;
  final Set<int> targets;
  final String reason;
}

/// Warum [eventId] am Tag [day] pausiert, sonst `null`.
String? pauseReason(List<Pause> pauses, int eventId, int day) {
  for (final pause in pauses) {
    if (pause.day == day &&
        (pause.targets.isEmpty || pause.targets.contains(eventId))) {
      return pause.reason;
    }
  }
  return null;
}

/// Ein Eintrag in einer Liste: ein Ereignis mit einem seiner Termine.
class AgendaItem {
  const AgendaItem(
    this.event,
    this.time, {
    this.overdue = false,
    this.pausedBy,
  });

  /// Der Kalender-Termin, wegen dem nicht erinnert wird.
  final String? pausedBy;

  final Event event;
  final DateTime time;

  /// Die Zeit ist vorbei und noch nicht bestätigt.
  final bool overdue;
}

/// Was heute ansteht: die unbestätigten Termine von heute, dazu verpasste
/// einmalige Ereignisse von früher. Was der Kalender heute pausiert, fehlt.
List<AgendaItem> todayItems(
  List<Event> events,
  List<Completion> completions,
  DateTime now, [
  List<Pause> pauses = const [],
]) {
  final done = {for (final c in completions) (c.eventId, c.day)};
  final items = <AgendaItem>[];
  for (final event in events.where((e) => e.enabled)) {
    var time = occurrenceOn(event.start, event.repeat, now, event.weekdays);
    if (time == null &&
        event.repeat == Repeat.once &&
        event.day < dayKey(now)) {
      time = event.start;
    }
    if (time == null || done.contains((event.id, dayKey(time)))) continue;
    // Pausiert zählt der heutige Tag, auch für Verpasstes von früher.
    if (pauseReason(pauses, event.id, dayKey(now)) != null) continue;
    items.add(AgendaItem(event, time, overdue: !time.isAfter(now)));
  }
  return items..sort((a, b) => a.time.compareTo(b.time));
}

/// Der nächste Termin nach heute für jedes eingeschaltete Ereignis.
List<AgendaItem> upcomingItems(
  List<Event> events,
  List<Completion> completions,
  DateTime now, [
  List<Pause> pauses = const [],
]) {
  final done = {for (final c in completions) (c.eventId, c.day)};
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final items = <AgendaItem>[];
  for (final event in events.where((e) => e.enabled)) {
    var time = nextOccurrence(
      event.start,
      event.repeat,
      tomorrow,
      event.weekdays,
    );
    // Ein heute pausiertes einmaliges Ereignis hat keinen nächsten Termin und
    // bliebe sonst in keiner Liste sichtbar.
    final pausedToday = pauseReason(pauses, event.id, dayKey(now));
    if (event.repeat == Repeat.once &&
        event.day <= dayKey(now) &&
        pausedToday != null &&
        !done.contains((event.id, event.day))) {
      items.add(AgendaItem(event, event.start, pausedBy: pausedToday));
      continue;
    }
    // Schon vorab bestätigte Termine überspringen.
    while (time != null && done.contains((event.id, dayKey(time)))) {
      time = nextOccurrence(
        event.start,
        event.repeat,
        DateTime(time.year, time.month, time.day + 1),
        event.weekdays,
      );
    }
    if (time != null) {
      items.add(
        AgendaItem(
          event,
          time,
          pausedBy: pauseReason(pauses, event.id, dayKey(time)),
        ),
      );
    }
  }
  return items..sort((a, b) => a.time.compareTo(b.time));
}
