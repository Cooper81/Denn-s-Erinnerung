import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_info.dart';
import 'core/l10n/l10n.dart';
import 'core/theme/app_theme.dart';
import 'data/providers.dart';
import 'data/settings.dart';
import 'features/home/home_screen.dart';
import 'features/reminders/reminder_sync.dart';
import 'features/update/update_dialog.dart';

class DennsErinnerungApp extends ConsumerWidget {
  const DennsErinnerungApp({
    super.key,
    required this.language,
    this.checkUpdates = false,
  });

  /// Nach neuen Versionen suchen. In Tests aus.
  final bool checkUpdates;

  /// Die Sprache des Handys: 'de' oder 'en'.
  final String language;

  /// Texte kommen ohne Umweg über Flutter, darum wird nach einem Wechsel
  /// alles neu gezeichnet. Die offenen Seiten bleiben dabei erhalten.
  static void _rebuild(BuildContext context) {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    deviceLanguage = language;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    settings.apply();
    ref.listen(settingsProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _rebuild(context);
      });
    });
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      locale: Locale(appLanguage),
      supportedLocales: const [Locale('de'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.dark,
      home: ReminderSync(
        child: checkUpdates
            ? const UpdateCheck(child: HomeScreen())
            : const HomeScreen(),
      ),
    );
  }
}
