import 'package:drift/drift.dart' show Value;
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
import '../../data/recurrence.dart';
import '../../data/settings.dart';
import 'event_texts.dart';
import 'nag_fields.dart';

Future<void> openEventEditor(BuildContext context, {Event? event}) =>
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventEditScreen(event: event)),
    );

/// Anlegen (ohne [event]) oder Bearbeiten.
class EventEditScreen extends ConsumerStatefulWidget {
  const EventEditScreen({super.key, this.event});

  final Event? event;

  @override
  ConsumerState<EventEditScreen> createState() => _EventEditScreenState();
}

class _EventEditScreenState extends ConsumerState<EventEditScreen> {
  late final _name = TextEditingController(text: widget.event?.name);
  late final _note = TextEditingController(text: widget.event?.note);

  /// Vorschlag für neue Ereignisse: die nächste volle Stunde.
  late DateTime _start = widget.event?.start ?? _nextHour(DateTime.now());
  late Repeat _repeat = widget.event?.repeat ?? Repeat.once;
  late bool _enabled = widget.event?.enabled ?? true;

  /// Die gewählten Wochentage, nur bei wöchentlich.
  late int _weekdays = widget.event?.weekdays ?? 0;

  /// Neue Ereignisse bekommen die Vorgabe aus den Einstellungen.
  late final _nag = () {
    final event = widget.event;
    final defaults = ref.read(settingsProvider).value ?? const AppSettings();
    return NagController(
      event?.nagMinutes ?? defaults.nagMinutes,
      event == null ? defaults.nagCount : event.nagCount,
    );
  }();
  String? _nameError;
  bool _saving = false;

  static DateTime _nextHour(DateTime now) =>
      DateTime(now.year, now.month, now.day, now.hour + 1);

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _nag.dispose();
    super.dispose();
  }

  void _setRepeat(Repeat repeat) => setState(() {
    _repeat = repeat;
    if (repeat == Repeat.weekly && _weekdays == 0) {
      _weekdays = weekdayBit(_start.weekday);
    }
  });

  void _toggleWeekday(int day) => setState(() {
    final changed = _weekdays ^ weekdayBit(day);
    // Ein Tag bleibt immer gewählt.
    if (changed != 0) _weekdays = changed;
  });

  /// Der erste Tag, ab dem die Wochentage gelten: heute, wenn die Uhrzeit noch
  /// kommt, sonst morgen. Unverändertes behält seinen Beginn, damit Offenes
  /// nicht verschwindet.
  int _weeklyStart() {
    final event = widget.event;
    if (event != null &&
        event.repeat == Repeat.weekly &&
        event.weekdays == _weekdays &&
        event.minute == _start.hour * 60 + _start.minute) {
      return event.day;
    }
    final now = DateTime.now();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      _start.hour,
      _start.minute,
    );
    return dayKey(
      today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(
      () => _start = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: appUse24h),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = tr('Bitte gib einen Namen ein.'));
      return;
    }
    // Zweimal Tippen soll nicht zwei Ereignisse anlegen.
    if (_saving) return;
    _saving = true;
    final id = widget.event?.id;
    await ref
        .read(databaseProvider)
        .saveEvent(
          EventsCompanion(
            id: id == null ? const Value.absent() : Value(id),
            name: Value(name),
            note: Value(_note.text.trim()),
            day: Value(
              _repeat == Repeat.weekly ? _weeklyStart() : dayKey(_start),
            ),
            weekdays: Value(_repeat == Repeat.weekly ? _weekdays : 0),
            minute: Value(_start.hour * 60 + _start.minute),
            repeat: Value(_repeat),
            enabled: Value(_enabled),
            nagMinutes: Value(_nag.minutes),
            nagCount: Value(_nag.count),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final event = widget.event!;
    final sure = await confirm(
      context,
      title: tr('Ereignis löschen?'),
      message: tr('„{0}“ wird endgültig entfernt.', [event.name]),
      action: tr('Löschen'),
    );
    if (!sure) return;
    await ref.read(databaseProvider).deleteEvent(event.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat(
      appLanguage == 'en' ? 'EEE, MMM d, yyyy' : 'EEE, d. MMM yyyy',
      appLanguage,
    ).format(_start);
    return AppPage(
      title: widget.event == null ? tr('Neues Ereignis') : tr('Bearbeiten'),
      child: ListView(
        padding: const EdgeInsets.all(4),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: tr('Name'),
              errorText: _nameError,
            ),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(labelText: tr('Notiz (freiwillig)')),
          ),
          const SizedBox(height: 16),
          // Wöchentlich zählen die Wochentage statt eines Datums.
          if (_repeat == Repeat.weekly) ...[
            Text(
              tr('Tage in der Woche'),
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var day = 1; day <= 7; day++)
                  AppChip(
                    label: weekdayText(day),
                    selected: _weekdays & weekdayBit(day) != 0,
                    onPressed: () => _toggleWeekday(day),
                  ),
              ],
            ),
          ] else
            AppButton(
              label: date,
              icon: Icons.event_rounded,
              onPressed: _pickDate,
            ),
          const SizedBox(height: 10),
          AppButton(
            label: timeText(_start),
            icon: Icons.schedule_rounded,
            onPressed: _pickTime,
          ),
          const SizedBox(height: 18),
          Text(
            tr('Wiederholung'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final repeat in Repeat.values)
                AppChip(
                  label: repeatText(repeat),
                  selected: repeat == _repeat,
                  onPressed: () => _setRepeat(repeat),
                ),
            ],
          ),
          const SizedBox(height: 18),
          NagFields(_nag),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Eingeschaltet')),
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
          const SizedBox(height: 16),
          AppButton(label: tr('Speichern'), primary: true, onPressed: _save),
          if (widget.event != null) ...[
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
