import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/focus_card.dart';
import '../../data/agenda.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/recurrence.dart';
import 'event_edit_screen.dart';
import 'event_texts.dart';

enum EventList { today, upcoming, done }

class EventListScreen extends ConsumerWidget {
  const EventListScreen(this.list, {super.key});

  final EventList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider).value;
    final completions = ref.watch(completionsProvider).value;
    final now = ref.watch(nowProvider);
    final title = switch (list) {
      EventList.today => tr('Heute'),
      EventList.upcoming => tr('Demnächst'),
      EventList.done => tr('Erledigt'),
    };
    return AppPage(
      title: title,
      child: events == null || completions == null
          ? const Center(child: CircularProgressIndicator())
          : _list(context, ref, events, completions, now),
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    List<Event> events,
    List<Completion> completions,
    DateTime now,
  ) {
    final database = ref.read(databaseProvider);
    final pauses = ref.watch(pausesProvider).value ?? const <Pause>[];
    String paused(String reason) => tr('Pausiert: {0}', [reason]);
    final rows = <Widget>[];
    switch (list) {
      case EventList.today:
        for (final item in todayItems(events, completions, now, pauses)) {
          final overdue = item.overdue ? ' · ${tr('Überfällig')}' : '';
          rows.add(
            _EventCard(
              event: item.event,
              when: '${dayText(item.time, now: now)}, ${timeText(item.time)}',
              info: '${repeatText(item.event.repeat)}$overdue',
              infoColor: item.overdue ? AppColors.warning : null,
              // Bestätigen geht erst, wenn die Erinnerung fällig ist.
              action: !item.overdue
                  ? null
                  : AppButton(
                      label: tr('Bestätigen'),
                      primary: true,
                      onPressed: () => database.confirmOccurrence(
                        item.event.id,
                        dayKey(item.time),
                        DateTime.now(),
                      ),
                    ),
            ),
          );
        }
      case EventList.upcoming:
        for (final item in upcomingItems(events, completions, now, pauses)) {
          rows.add(
            _EventCard(
              event: item.event,
              when: '${dayText(item.time, now: now)}, ${timeText(item.time)}',
              info: item.pausedBy == null
                  ? repeatText(item.event.repeat)
                  : paused(item.pausedBy!),
              infoColor: item.pausedBy == null ? null : AppColors.warning,
            ),
          );
        }
        // Ausgeschaltete bleiben hier erreichbar.
        for (final event in events.where((e) => !e.enabled)) {
          rows.add(
            _EventCard(
              event: event,
              when: timeText(event.start),
              info: '${repeatText(event.repeat)} · ${tr('Ausgeschaltet')}',
            ),
          );
        }
      case EventList.done:
        final byId = {for (final e in events) e.id: e};
        for (final completion in completions) {
          final event = byId[completion.eventId];
          if (event == null) continue;
          final day = completion.day;
          final date = DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);
          rows.add(
            _EventCard(
              event: event,
              when: '${dayText(date, now: now)}, ${timeText(event.start)}',
              info: tr('Bestätigt um {0}', [timeText(completion.confirmedAt)]),
              action: AppButton(
                label: tr('Zurücknehmen'),
                onPressed: () => database.undoCompletion(event.id, day),
              ),
            ),
          );
        }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: rows.isEmpty
              ? Center(
                  child: Text(
                    tr('Hier ist nichts.'),
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(4),
                  itemCount: rows.length,
                  itemBuilder: (context, index) => rows[index],
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                ),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: tr('Neues Ereignis'),
          icon: Icons.add_rounded,
          primary: true,
          onPressed: () => openEventEditor(context),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.when,
    required this.info,
    this.infoColor,
    this.action,
  });

  final Event event;
  final String when;
  final String info;
  final Color? infoColor;
  final Widget? action;

  @override
  Widget build(BuildContext context) => FocusCard(
    onTap: () => openEventEditor(context, event: event),
    focusedScale: 1.02,
    fillOnFocus: false,
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            when,
            style: const TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            event.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          if (event.note.isNotEmpty)
            Text(
              event.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          const SizedBox(height: 4),
          Text(
            info,
            style: TextStyle(
              color: infoColor ?? AppColors.textMuted,
              fontSize: 13,
            ),
          ),
          if (action case final action?) ...[
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerRight, child: action),
          ],
        ],
      ),
    ),
  );
}
