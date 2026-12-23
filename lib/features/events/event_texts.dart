import 'package:intl/intl.dart';

import '../../core/l10n/l10n.dart';
import '../../data/database.dart';
import '../../data/recurrence.dart';

String repeatText(Repeat repeat) => switch (repeat) {
  Repeat.once => tr('Einmalig'),
  Repeat.daily => tr('Täglich'),
  Repeat.weekly => tr('Wöchentlich'),
  Repeat.monthly => tr('Monatlich'),
};

/// „Mo“ bis „So“, [weekday] wie bei [DateTime.weekday].
String weekdayText(int weekday) =>
    // Der 1. Januar 2024 war ein Montag.
    DateFormat(
      'EEE',
      appLanguage,
    ).format(DateTime(2024, 1, weekday)).replaceAll('.', '');

/// Die Wiederholung eines Ereignisses, mit seinen Wochentagen.
String eventRepeatText(Event event) {
  if (event.repeat != Repeat.weekly || event.weekdays == 0) {
    return repeatText(event.repeat);
  }
  return [
    for (var day = 1; day <= 7; day++)
      if (event.weekdays & weekdayBit(day) != 0) weekdayText(day),
  ].join(', ');
}
