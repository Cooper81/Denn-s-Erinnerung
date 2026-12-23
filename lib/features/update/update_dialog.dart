import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_info.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../data/providers.dart';
import '../../data/update/update_service.dart';

final updateServiceProvider = Provider((ref) => UpdateService());

/// Sucht beim Start und später beim Zurückkehren in die App, höchstens alle
/// sechs Stunden. Fehler bleiben still, denn ohne Internet soll niemand eine
/// Meldung sehen.
class UpdateCheck extends ConsumerStatefulWidget {
  const UpdateCheck({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<UpdateCheck> createState() => _UpdateCheckState();
}

class _UpdateCheckState extends ConsumerState<UpdateCheck> {
  static const _pause = Duration(hours: 6);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  DateTime? _last;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _timer = Timer(const Duration(seconds: 3), _check);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final last = _last;
    if (_open || last != null && DateTime.now().difference(last) < _pause) {
      return;
    }
    _last = DateTime.now();
    final AppUpdate? update;
    try {
      update = await ref.read(updateServiceProvider).check();
    } on UpdateException {
      return;
    }
    if (update == null || !mounted) return;
    final settings = await ref.read(databaseProvider).loadSettings();
    if (settings.skippedVersion == '${update.version}') return;
    // Nicht über eine andere Seite legen, in der gerade etwas eingegeben wird.
    if (!mounted || !(ModalRoute.isCurrentOf(context) ?? false)) return;
    _open = true;
    await showUpdate(context, update, canSkip: true);
    _open = false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Suche auf Wunsch, meldet auch Fehler und „ist aktuell“.
Future<void> checkForUpdate(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  void show(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  show(tr('Suche nach Updates …'));
  try {
    final update = await container.read(updateServiceProvider).check();
    if (update == null) {
      show(tr('{0} ist auf dem neuesten Stand.', [AppInfo.name]));
      return;
    }
    messenger.hideCurrentSnackBar();
    if (context.mounted) {
      await showUpdate(context, update, canSkip: false);
    }
  } on UpdateException catch (error) {
    show(tr(error.message));
  }
}

Future<void> showUpdate(
  BuildContext context,
  AppUpdate update, {
  required bool canSkip,
}) => showDialog<void>(
  context: context,
  // Ein Fehltipp daneben soll den Download nicht abbrechen.
  barrierDismissible: false,
  builder: (_) => _UpdateDialog(update, canSkip: canSkip),
);

class _UpdateDialog extends ConsumerStatefulWidget {
  const _UpdateDialog(this.update, {required this.canSkip});

  final AppUpdate update;
  final bool canSkip;

  @override
  ConsumerState<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<_UpdateDialog> {
  CancelToken? _cancelToken;

  /// `null`, solange nichts lädt.
  double? _progress;
  File? _file;
  String? _message;

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<void> _update() async {
    final service = ref.read(updateServiceProvider);
    try {
      var file = _file;
      if (file == null) {
        final token = _cancelToken = CancelToken();
        setState(() {
          _progress = 0;
          _message = null;
        });
        file = await service.download(
          widget.update,
          cancelToken: token,
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
        );
        if (!mounted) return;
        setState(() {
          _file = file;
          _progress = null;
        });
      }
      await service.install(file);
      if (mounted) {
        setState(
          () => _message = tr(
            'Bestätige jetzt die Installation. Fragt Android nach einer Erlaubnis für unbekannte Apps, schalte sie für {0} ein und tippe danach auf „Installieren“.',
            [AppInfo.name],
          ),
        );
      }
    } on UpdateException catch (error) {
      if (!mounted) return;
      setState(() {
        _progress = null;
        _message = tr(error.message);
      });
    }
  }

  Future<void> _skip() async {
    final database = ref.read(databaseProvider);
    final settings = await database.loadSettings();
    await database.saveSettings(
      settings.copyWith(skippedVersion: '${widget.update.version}'),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;
    final canInstall = update.file != null;
    final progress = _progress;
    const muted = TextStyle(color: AppColors.textMuted);
    return AlertDialog(
      title: Text(tr('Update auf {0}', [update.version])),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(tr('Installiert: {0}', [update.installed]), style: muted),
            if (update.size > 0)
              Text(
                tr('Größe: {0} MB', [(update.size / 1e6).toStringAsFixed(1)]),
                style: muted,
              ),
            if (update.notes.isNotEmpty) ...[
              Text(
                tr('Das ist neu'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              Text(update.notes, style: muted),
            ],
            if (!canInstall)
              Text(
                tr('Die neue Version findest du hier:\n{0}/releases', [
                  AppInfo.repositoryUrl,
                ]),
              ),
            if (progress != null) ...[
              LinearProgressIndicator(value: progress),
              Text(tr('Wird geladen … {0} %', [(progress * 100).floor()])),
            ],
            if (_message case final message?) Text(message),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.all(20),
      actionsOverflowButtonSpacing: 12,
      actions: [
        if (progress != null)
          AppButton(
            label: tr('Abbrechen'),
            onPressed: () => _cancelToken?.cancel(),
          )
        else ...[
          if (widget.canSkip)
            AppButton(label: tr('Überspringen'), onPressed: _skip),
          AppButton(
            label: canInstall ? tr('Später') : tr('Schließen'),
            onPressed: () => Navigator.pop(context),
          ),
          if (canInstall)
            AppButton(
              label: _file == null
                  ? tr('Jetzt aktualisieren')
                  : tr('Installieren'),
              icon: Icons.download_rounded,
              primary: true,
              onPressed: () => unawaited(_update()),
            ),
        ],
      ],
    );
  }
}
