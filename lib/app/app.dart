import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/notifications/application/notification_host.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class MuscTogoApp extends ConsumerWidget {
  const MuscTogoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: MuscTheme.light(),
      darkTheme: MuscTheme.dark(),
      // Interface en français ; l'anglais s'ajoutera par un fichier app_en.arb.
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => NotificationHost(child: child ?? const SizedBox.shrink()),
    );
  }
}
