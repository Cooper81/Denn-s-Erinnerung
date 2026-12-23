import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_info.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_page.dart';
import '../../data/reminder_platform.dart';
import '../update/update_dialog.dart';

Future<void> openAbout(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
);

final _versionProvider = FutureProvider<String>((ref) async {
  try {
    return await ref.watch(reminderPlatformProvider).version();
  } on MissingPluginException {
    return '';
  }
});

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(_versionProvider).value ?? '';
    const muted = TextStyle(color: AppColors.textMuted);
    return AppPage(
      title: tr('Über die App'),
      child: ListView(
        padding: const EdgeInsets.all(4),
        children: [
          const SizedBox(height: 12),
          const Center(child: AppLogo(size: 160)),
          const SizedBox(height: 16),
          const Text(
            AppInfo.name,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          if (version.isNotEmpty)
            Text(
              tr('Version {0}', [version]),
              textAlign: TextAlign.center,
              style: muted,
            ),
          const SizedBox(height: 18),
          Text(
            tr('Erinnerungen mit Nachhaken und Kalender-Regeln.'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Alle Daten bleiben auf deinem Gerät. Keine Werbung, kein Tracking.',
            ),
            textAlign: TextAlign.center,
            style: muted,
          ),
          const SizedBox(height: 18),
          const Text(AppInfo.copyright, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Text(
            AppInfo.repositoryUrl,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.cyan, fontSize: 13),
          ),
          const SizedBox(height: 22),
          AppButton(
            label: tr('Nach Updates suchen'),
            icon: Icons.system_update_rounded,
            primary: true,
            onPressed: () => checkForUpdate(context),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: tr('Verwendete Bibliotheken'),
            icon: Icons.description_outlined,
            onPressed: () => showLicensePage(
              context: context,
              applicationName: AppInfo.name,
              applicationVersion: version,
              applicationLegalese: AppInfo.copyright,
            ),
          ),
        ],
      ),
    );
  }
}
