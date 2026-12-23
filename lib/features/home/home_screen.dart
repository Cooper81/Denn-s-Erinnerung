import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_info.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/clock.dart';
import '../../data/agenda.dart';
import '../../data/providers.dart';
import '../events/event_edit_screen.dart';
import '../events/event_list_screen.dart';
import '../reminders/permission_banner.dart';
import '../rules/rules_screen.dart';
import '../settings/settings_screen.dart';
import 'dashboard_tile.dart';

/// Startseite.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _gap = 14.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider).value ?? const [];
    final completions = ref.watch(completionsProvider).value ?? const [];
    final due = todayItems(
      events,
      completions,
      ref.watch(nowProvider),
      ref.watch(pausesProvider).value ?? const [],
    ).length;

    void open(EventList list) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => EventListScreen(list)),
    );

    Widget large(
      String title,
      String subtitle,
      IconData icon,
      List<Color> colors,
      VoidCallback onTap, {
      String? detail,
    }) => Expanded(
      child: DashboardTile(
        title: title,
        subtitle: subtitle,
        icon: icon,
        colors: colors,
        large: true,
        detail: detail,
        onTap: onTap,
      ),
    );

    Widget small(
      String title,
      IconData icon,
      List<Color> colors,
      VoidCallback onTap,
    ) => SizedBox(
      height: 68,
      child: DashboardTile(
        title: title,
        icon: icon,
        colors: colors,
        onTap: onTap,
      ),
    );

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppLogo(size: 88),
              const SizedBox(width: 10),
              const Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Clock(),
                ),
              ),
              const SizedBox(width: 10),
              AppIconButton(
                icon: Icons.settings_rounded,
                label: tr('Einstellungen'),
                bordered: true,
                accent: const [Color(0xFF34D399), Color(0xFF0D9488)],
                onPressed: () => openSettings(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const PermissionBanner(),
          large(
            tr('Heute'),
            tr('Was jetzt ansteht'),
            Icons.notifications_active_rounded,
            const [AppColors.cyan, Color(0xFF3B82F6)],
            () => open(EventList.today),
            detail: due == 0 ? null : tr('{0} offen', [due]),
          ),
          const SizedBox(height: _gap),
          large(
            tr('Demnächst'),
            tr('Die nächsten Termine'),
            Icons.event_rounded,
            const [AppColors.pink, AppColors.violet],
            () => open(EventList.upcoming),
          ),
          const SizedBox(height: _gap),
          large(
            tr('Erledigt'),
            tr('Bestätigte Erinnerungen'),
            Icons.task_alt_rounded,
            const [Color(0xFF34D399), Color(0xFF0D9488)],
            () => open(EventList.done),
          ),
          const SizedBox(height: _gap),
          small(tr('Neues Ereignis'), Icons.add_rounded, const [
            AppColors.cyan,
            AppColors.violet,
          ], () => openEventEditor(context)),
          const SizedBox(height: _gap),
          small(tr('Kalender-Regeln'), Icons.rule_rounded, const [
            Color(0xFFFFB84D),
            Color(0xFFF97316),
          ], () => openRules(context)),
          const SizedBox(height: 10),
          const Text(
            AppInfo.copyright,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
