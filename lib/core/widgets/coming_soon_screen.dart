import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';

/// Écran d'attente pour les parties de l'app pas encore développées
/// (inscription, connexion, accueil…). À remplacer au fil des tâches.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction_rounded, size: 72,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(l10n.comingSoonTitle,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(l10n.comingSoonBody, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(Routes.welcome),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
