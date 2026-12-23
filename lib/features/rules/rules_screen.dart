import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/focus_card.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../data/reminder_platform.dart';
import 'rule_edit_screen.dart';
import 'rule_texts.dart';

Future<void> openRules(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const RulesScreen()),
);

class RulesScreen extends ConsumerStatefulWidget {
  const RulesScreen({super.key});

  @override
  ConsumerState<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends ConsumerState<RulesScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _allowed = true;

  Future<void> _check() async {
    try {
      final permissions = await ref.read(reminderPlatformProvider).status();
      if (mounted) setState(() => _allowed = permissions.calendar);
    } on MissingPluginException {
      // Ohne Android, zum Beispiel im Test.
    }
  }

  @override
  void initState() {
    super.initState();
    // Auch nach dem Dialog von Android und der Rückkehr aus den Einstellungen.
    _lifecycle = AppLifecycleListener(onResume: _check);
    unawaited(_check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(calendarRulesProvider).value ?? const [];
    return AppPage(
      title: tr('Kalender-Regeln'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_allowed) ...[
            GlassPanel(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr(
                      'Für die Regeln liest die App deinen Kalender. Sie ändert nichts daran, und die Daten bleiben auf dem Gerät.',
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: tr('Erlauben'),
                    primary: true,
                    onPressed: () =>
                        ref.read(reminderPlatformProvider).request('calendar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: rules.isEmpty
                ? Center(
                    child: Text(
                      tr(
                        'Noch keine Regel. Zum Beispiel: Steht „Urlaub“ im Kalender, pausieren die Erinnerungen.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(4),
                    itemCount: rules.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final rule = rules[index];
                      return FocusCard(
                        onTap: () => openRuleEditor(context, rule: rule),
                        focusedScale: 1.02,
                        fillOnFocus: false,
                        child: Padding(
                          padding: const EdgeInsets.all(13),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                whenText(rule),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                thenText(rule),
                                style: const TextStyle(color: AppColors.cyan),
                              ),
                              if (!rule.pause && rule.name.isNotEmpty)
                                Text(
                                  rule.name,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: tr('Neue Regel'),
            icon: Icons.add_rounded,
            primary: true,
            onPressed: () => openRuleEditor(context),
          ),
        ],
      ),
    );
  }
}
