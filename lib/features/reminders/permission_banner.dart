import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/glass.dart';
import '../../data/reminder_platform.dart';

/// Erklärt auf der Startseite, was noch fehlt, immer eine Sache nach der
/// anderen.
class PermissionBanner extends ConsumerStatefulWidget {
  const PermissionBanner({super.key});

  @override
  ConsumerState<PermissionBanner> createState() => _PermissionBannerState();
}

class _PermissionBannerState extends ConsumerState<PermissionBanner> {
  late final AppLifecycleListener _lifecycle;
  Permissions _permissions = const Permissions();

  Future<void> _check() async {
    try {
      final permissions = await ref.read(reminderPlatformProvider).status();
      if (mounted) setState(() => _permissions = permissions);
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
    final (String, String)? missing = !_permissions.notifications
        ? (
            'notifications',
            tr('Ohne Benachrichtigungen kann die App nicht erinnern.'),
          )
        : !_permissions.exactAlarms
        ? (
            'exactAlarms',
            tr('Für pünktliche Erinnerungen braucht die App exakte Alarme.'),
          )
        : !_permissions.battery
        ? (
            'battery',
            tr(
              'Ohne Ausnahme von der Akku-Optimierung kommen Erinnerungen verspätet.',
            ),
          )
        : null;
    if (missing == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassPanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text(missing.$2, style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(width: 8),
            AppButton(
              label: tr('Erlauben'),
              primary: true,
              onPressed: () =>
                  ref.read(reminderPlatformProvider).request(missing.$1),
            ),
          ],
        ),
      ),
    );
  }
}
