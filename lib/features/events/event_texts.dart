import '../../core/l10n/l10n.dart';
import '../../data/recurrence.dart';

String repeatText(Repeat repeat) => switch (repeat) {
  Repeat.once => tr('Einmalig'),
  Repeat.daily => tr('Täglich'),
  Repeat.weekly => tr('Wöchentlich'),
  Repeat.monthly => tr('Monatlich'),
};
