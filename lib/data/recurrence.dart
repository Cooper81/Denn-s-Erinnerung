/// Wiederholungen. Gerechnet wird mit Kalendertagen und Uhrzeiten der
/// Wanduhr, so bleibt 08:00 auch nach der Zeitumstellung 08:00.
library;

/// Die Reihenfolge wird gespeichert, neue Werte nur hinten anfügen.
enum Repeat { once, daily, weekly, monthly }

/// Ein Tag als Zahl, zum Beispiel 20261223.
int dayKey(DateTime day) => day.year * 10000 + day.month * 100 + day.day;

DateTime _at(int year, int month, int day, int minute) =>
    DateTime(year, month, day, minute ~/ 60, minute % 60);

/// Der Termin am Tag [day] oder `null`, wenn an diesem Tag keiner ist.
///
/// [start] ist Datum und Uhrzeit des ersten Termins. [weekdays] gilt nur für
/// wöchentlich: Bit 0 ist Montag, Bit 6 Sonntag, 0 heißt der Wochentag von
/// [start].
DateTime? occurrenceOn(
  DateTime start,
  Repeat repeat,
  DateTime day, [
  int weekdays = 0,
]) {
  if (dayKey(day) < dayKey(start)) return null;
  final matches = switch (repeat) {
    Repeat.once => dayKey(day) == dayKey(start),
    Repeat.daily => true,
    Repeat.weekly =>
      weekdays == 0
          ? day.weekday == start.weekday
          : weekdays & weekdayBit(day.weekday) != 0,
    // Fehlt der Tag im Monat, gilt der letzte Tag des Monats.
    Repeat.monthly =>
      day.day ==
          (start.day < _daysIn(day.year, day.month)
              ? start.day
              : _daysIn(day.year, day.month)),
  };
  if (!matches) return null;
  return _at(day.year, day.month, day.day, start.hour * 60 + start.minute);
}

/// Das Bit eines Wochentags, [weekday] wie bei [DateTime.weekday].
int weekdayBit(int weekday) => 1 << (weekday - 1);

int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

/// Der erste Termin an einem Tag ab [from], oder `null`, wenn keiner mehr
/// kommt.
DateTime? nextOccurrence(
  DateTime start,
  Repeat repeat,
  DateTime from, [
  int weekdays = 0,
]) {
  final first = dayKey(from) < dayKey(start) ? start : from;
  // Länger als ein Monat liegen zwei Termine nie auseinander.
  for (var offset = 0; offset <= 31; offset++) {
    final found = occurrenceOn(
      start,
      repeat,
      DateTime(first.year, first.month, first.day + offset),
      weekdays,
    );
    if (found != null) return found;
  }
  return null;
}
