import '../../core/l10n/l10n.dart';
import '../../core/utils/time_text.dart';
import '../../data/database.dart';

String unitText(int unit) =>
    [tr('Minuten'), tr('Stunden'), tr('Tage')][unit.clamp(0, 2)];

/// Zum Beispiel „Wenn „Müll“ im Kalender steht“.
String whenText(CalendarRule rule) => rule.calendarId == null
    ? tr('Wenn „{0}“ im Kalender steht', [rule.word])
    : tr('Wenn „{0}“ in „{1}“ steht', [rule.word, rule.calendarName]);

/// Was dann passiert.
String thenText(CalendarRule rule) {
  if (rule.pause) {
    return rule.targetIds.isEmpty
        ? tr('Alle Erinnerungen pausieren')
        : tr('Ausgewählte Erinnerungen pausieren');
  }
  final point = rule.fromEnd ? tr('Ende') : tr('Beginn');
  final side = rule.before ? tr('vor') : tr('nach');
  final at = rule.unit == 2 && rule.atMinute != null
      ? ', ${timeText(DateTime(2026, 1, 1, rule.atMinute! ~/ 60, rule.atMinute! % 60))}'
      : '';
  return tr('Erinnern: {0} {1} {2} {3}{4}', [
    rule.amount,
    unitText(rule.unit),
    side,
    point,
    at,
  ]);
}
