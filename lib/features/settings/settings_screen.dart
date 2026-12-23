import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_page.dart';
import '../../data/providers.dart';
import '../../data/reminder_platform.dart';
import '../../data/settings.dart';
import '../events/nag_fields.dart';
import 'about_screen.dart';

Future<void> openSettings(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final _start = ref.read(settingsProvider).value ?? const AppSettings();
  late final _nag = NagController(_start.nagMinutes, _start.nagCount);

  @override
  void dispose() {
    _nag.dispose();
    super.dispose();
  }

  void _save(AppSettings Function(AppSettings) change) {
    final settings = ref.read(settingsProvider).value ?? const AppSettings();
    unawaited(ref.read(databaseProvider).saveSettings(change(settings)));
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
  );

  Widget _chips<T>(List<(T, String)> options, T value, void Function(T) pick) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (option, label) in options)
            AppChip(
              label: label,
              selected: option == value,
              onPressed: () => pick(option),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    return AppPage(
      title: tr('Einstellungen'),
      child: ListView(
        padding: const EdgeInsets.all(4),
        children: [
          _label(tr('Sprache')),
          _chips(
            [('', tr('Wie das Handy')), ('de', 'Deutsch'), ('en', 'English')],
            settings.language,
            (language) => _save((s) => s.copyWith(language: language)),
          ),
          _label(tr('Uhrzeit')),
          _chips(
            [(true, tr('24 Stunden')), (false, 'AM / PM')],
            settings.use24h,
            (use24h) => _save((s) => s.copyWith(use24h: use24h)),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Ton')),
            value: settings.sound,
            onChanged: (sound) => _save((s) => s.copyWith(sound: sound)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Vibration')),
            value: settings.vibrate,
            onChanged: (vibrate) => _save((s) => s.copyWith(vibrate: vibrate)),
          ),
          const SizedBox(height: 8),
          AppButton(
            label: tr('Klingelton wählen'),
            icon: Icons.music_note_rounded,
            onPressed: () => ref.read(reminderPlatformProvider).chooseSound(),
          ),
          _label(tr('Vorgabe für neue Ereignisse und Regeln')),
          NagFields(
            _nag,
            onChanged: () => _save((s) => s.withNag(_nag.minutes, _nag.count)),
          ),
          const SizedBox(height: 22),
          AppButton(
            label: tr('Über die App'),
            icon: Icons.info_outline_rounded,
            onPressed: () => openAbout(context),
          ),
        ],
      ),
    );
  }
}
