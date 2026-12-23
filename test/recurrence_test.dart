import 'package:denns_erinnerung/data/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2027, 1, 31, 8);

  test('einmalig', () {
    expect(occurrenceOn(start, Repeat.once, DateTime(2027, 1, 31)), start);
    expect(occurrenceOn(start, Repeat.once, DateTime(2027, 2, 1)), isNull);
    expect(nextOccurrence(start, Repeat.once, DateTime(2027, 2, 1)), isNull);
    expect(nextOccurrence(start, Repeat.once, DateTime(2026)), start);
  });

  test('täglich behält die Uhrzeit über die Zeitumstellung', () {
    final time = occurrenceOn(start, Repeat.daily, DateTime(2027, 3, 29));
    expect(time, DateTime(2027, 3, 29, 8));
    expect(occurrenceOn(start, Repeat.daily, DateTime(2027, 1, 30)), isNull);
  });

  test('wöchentlich am selben Wochentag', () {
    expect(
      nextOccurrence(start, Repeat.weekly, DateTime(2027, 2, 1)),
      DateTime(2027, 2, 7, 8),
    );
  });

  test('monatlich nimmt sonst den letzten Tag des Monats', () {
    DateTime? next(DateTime from) =>
        nextOccurrence(start, Repeat.monthly, from);
    expect(next(DateTime(2027, 2, 1)), DateTime(2027, 2, 28, 8));
    expect(next(DateTime(2027, 3, 1)), DateTime(2027, 3, 31, 8));
    expect(next(DateTime(2027, 4, 1)), DateTime(2027, 4, 30, 8));
    expect(next(DateTime(2028, 2, 1)), DateTime(2028, 2, 29, 8));
  });

  test('mehrere Wochentage', () {
    // Start am Mittwoch, dem 23. Dezember 2026; Montag und Freitag gewählt.
    final start = DateTime(2026, 12, 23, 8);
    final days = weekdayBit(DateTime.monday) | weekdayBit(DateTime.friday);
    DateTime? next(DateTime from) =>
        nextOccurrence(start, Repeat.weekly, from, days);
    expect(next(start), DateTime(2026, 12, 25, 8));
    expect(next(DateTime(2026, 12, 26)), DateTime(2026, 12, 28, 8));
    expect(occurrenceOn(start, Repeat.weekly, start, days), isNull);
  });
}
