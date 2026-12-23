import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_page.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/reminder_platform.dart';
import '../../data/settings.dart';
import '../events/nag_fields.dart';
import 'rule_texts.dart';

Future<void> openRuleEditor(BuildContext context, {CalendarRule? rule}) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => RuleEditScreen(rule: rule)),
    );

typedef _Calendar = ({int id, String name, String account});

/// Anlegen (ohne [rule]) oder Bearbeiten.
class RuleEditScreen extends ConsumerStatefulWidget {
  const RuleEditScreen({super.key, this.rule});

  final CalendarRule? rule;

  @override
  ConsumerState<RuleEditScreen> createState() => _RuleEditScreenState();
}

class _RuleEditScreenState extends ConsumerState<RuleEditScreen> {
  late final _rule = widget.rule;
  late final _word = TextEditingController(text: _rule?.word ?? '');
  late final _name = TextEditingController(text: _rule?.name ?? '');
  late final _note = TextEditingController(text: _rule?.note ?? '');
  late final _amount = TextEditingController(text: '${_rule?.amount ?? 1}');
  late final _nag = () {
    final rule = _rule;
    final defaults = ref.read(settingsProvider).value ?? const AppSettings();
    return NagController(
      rule?.nagMinutes ?? defaults.nagMinutes,
      rule == null ? defaults.nagCount : rule.nagCount,
    );
  }();
  late int? _calendarId = _rule?.calendarId;
  late String _calendarName = _rule?.calendarName ?? '';
  late bool _pause = _rule?.pause ?? true;
  late final Set<int> _targets = {...?_rule?.targetIds};
  late bool _all = _targets.isEmpty;
  // Vorgabe: am Vorabend um 19 Uhr.
  late int _unit = _rule?.unit ?? 2;
  late bool _before = _rule?.before ?? true;
  late bool _fromEnd = _rule?.fromEnd ?? false;
  late int _atMinute = _rule?.atMinute ?? 19 * 60;

  List<_Calendar> _calendars = const [];
  List<CalendarMatch>? _matches;
  String? _wordError;
  int _search = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final calendars = await ref.read(reminderPlatformProvider).calendars();
      if (mounted) setState(() => _calendars = calendars);
      await _preview();
    } on MissingPluginException {
      // Ohne Android, zum Beispiel im Test.
    }
  }

  /// „Diese Termine passen zur Regel“.
  Future<void> _preview() async {
    final search = ++_search;
    final word = _word.text.trim();
    try {
      final matches = word.isEmpty
          ? null
          : await ref.read(reminderPlatformProvider).preview(word, _calendarId);
      // Inzwischen kann weitergetippt worden sein.
      if (mounted && search == _search) setState(() => _matches = matches);
    } on MissingPluginException {
      // Ohne Android, zum Beispiel im Test.
    }
  }

  @override
  void dispose() {
    _word.dispose();
    _name.dispose();
    _note.dispose();
    _amount.dispose();
    _nag.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final word = _word.text.trim();
    if (word.isEmpty) {
      setState(() => _wordError = tr('Bitte ein Wort eingeben.'));
      return;
    }
    // Zweimal Tippen soll nicht zwei Regeln anlegen.
    if (_saving) return;
    _saving = true;
    await ref
        .read(databaseProvider)
        .saveCalendarRule(
          CalendarRulesCompanion.insert(
            id: Value.absentIfNull(_rule?.id),
            word: word,
            calendarId: Value(_calendarId),
            calendarName: Value(_calendarName),
            pause: Value(_pause),
            targets: Value(_all ? '' : _targets.join(',')),
            name: Value(_name.text.trim()),
            note: Value(_note.text.trim()),
            amount: Value(NumberField.read(_amount, 1, 999, min: 0)),
            unit: Value(_unit),
            before: Value(_before),
            fromEnd: Value(_fromEnd),
            atMinute: Value(_unit == 2 ? _atMinute : null),
            nagMinutes: Value(_nag.minutes),
            nagCount: Value(_nag.count),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: tr('Regel löschen?'),
      message: whenText(_rule!),
      action: tr('Löschen'),
    );
    if (!sure) return;
    await ref.read(databaseProvider).deleteCalendarRule(_rule.id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _atMinute ~/ 60, minute: _atMinute % 60),
    );
    if (time != null) {
      setState(() => _atMinute = time.hour * 60 + time.minute);
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
  );

  Widget _chips<T>(
    List<(T, String)> options,
    bool Function(T) selected,
    void Function(T) pick,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        AppChip(
          label: label,
          selected: selected(value),
          onPressed: () => setState(() => pick(value)),
        ),
    ],
  );

  String _matchText(CalendarMatch match) {
    final format = DateFormat(
      appLanguage == 'en' ? 'EEE, MMM d' : 'EEE, d. MMM',
      appLanguage,
    );
    DateTime date(int day) =>
        DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);
    final first = format.format(date(match.firstDay));
    final range = match.lastDay == match.firstDay
        ? first
        : '$first – ${format.format(date(match.lastDay))}';
    final time = match.allDay ? '' : ', ${timeText(match.begin)}';
    return '$range$time · ${match.title}';
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider).value ?? const [];
    final matches = _matches;
    return AppPage(
      title: _rule == null ? tr('Neue Regel') : tr('Bearbeiten'),
      child: ListView(
        padding: const EdgeInsets.all(4),
        children: [
          TextField(
            controller: _word,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: tr('Wenn dieses Wort im Kalender steht'),
              hintText: tr('zum Beispiel Urlaub'),
              errorText: _wordError,
            ),
            onChanged: (_) {
              setState(() => _wordError = null);
              unawaited(_preview());
            },
          ),
          _label(tr('Kalender')),
          _chips<int?>(
            [
              (null, tr('Alle Kalender')),
              for (final c in _calendars) (c.id, c.name),
            ],
            (id) => id == _calendarId,
            (id) {
              _calendarId = id;
              _calendarName = [
                for (final c in _calendars)
                  if (c.id == id) c.name,
              ].join();
              unawaited(_preview());
            },
          ),
          if (matches != null) ...[
            _label(tr('Diese Termine passen zur Regel')),
            if (matches.isEmpty) Text(tr('Keine kommenden Termine.')),
            for (final match in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  _matchText(match),
                  style: const TextStyle(color: AppColors.cyan),
                ),
              ),
          ],
          _label(tr('Dann')),
          _chips<bool>(
            [(true, tr('Pausieren')), (false, tr('Erinnern'))],
            (pause) => pause == _pause,
            (pause) => _pause = pause,
          ),
          if (_pause) ...[
            _label(tr('Was pausiert an diesen Tagen?')),
            _chips<bool>(
              [(true, tr('Alle Ereignisse')), (false, tr('Einzelne'))],
              (all) => all == _all,
              (all) => _all = all,
            ),
            if (!_all) ...[
              const SizedBox(height: 12),
              _chips<int>(
                [for (final e in events) (e.id, e.name)],
                _targets.contains,
                (id) => _targets.contains(id)
                    ? _targets.remove(id)
                    : _targets.add(id),
              ),
            ],
          ] else ...[
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: tr('Name der Erinnerung'),
                hintText: tr('zum Beispiel Tonne rausstellen'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: tr('Notiz (freiwillig)')),
            ),
            _label(tr('Wann')),
            NumberField(_amount, tr('Wie viel')),
            const SizedBox(height: 10),
            _chips<int>(
              [for (var unit = 0; unit < 3; unit++) (unit, unitText(unit))],
              (unit) => unit == _unit,
              (unit) => _unit = unit,
            ),
            const SizedBox(height: 10),
            _chips<bool>(
              [(true, tr('vor')), (false, tr('nach'))],
              (before) => before == _before,
              (before) => _before = before,
            ),
            const SizedBox(height: 10),
            _chips<bool>(
              [(false, tr('Beginn')), (true, tr('Ende'))],
              (fromEnd) => fromEnd == _fromEnd,
              (fromEnd) => _fromEnd = fromEnd,
            ),
            if (_unit == 2) ...[
              _label(tr('Um welche Uhrzeit?')),
              AppButton(
                label: timeText(
                  DateTime(2026, 1, 1, _atMinute ~/ 60, _atMinute % 60),
                ),
                icon: Icons.schedule_rounded,
                onPressed: _pickTime,
              ),
            ],
            const SizedBox(height: 18),
            NagFields(_nag),
          ],
          const SizedBox(height: 22),
          AppButton(label: tr('Speichern'), primary: true, onPressed: _save),
          if (_rule != null) ...[
            const SizedBox(height: 12),
            AppButton(
              label: tr('Löschen'),
              icon: Icons.delete_outline_rounded,
              danger: true,
              onPressed: _delete,
            ),
          ],
        ],
      ),
    );
  }
}
