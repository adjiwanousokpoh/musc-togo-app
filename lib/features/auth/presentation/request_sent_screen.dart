import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_flow.dart';
import 'auth_widgets.dart';

/// « Demande envoyée » : compte créé, demande en attente du bureau.
class RequestSentScreen extends ConsumerWidget {
  const RequestSentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(authFlowProvider).draft?.firstName ?? '';
    return AuthScaffold(
      footer: [
        YellowButton(label: l10n.sentFollow, onPressed: () => context.go(Routes.myProfile)),
      ],
      children: [
        const SizedBox(height: 48),
        Center(
          child: Container(
            width: 136,
            height: 136,
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.yellow),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.black),
              child: const DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: MuscColors.green),
                child: Center(child: Icon(Icons.check_rounded, color: MuscColors.white, size: 56)),
              ),
            ),
          ),
        ),
        TwoLineTitle(l10n.sentTitleLine1, l10n.sentTitleLine2(name)),
        Lead(l10n.sentLead),
        BlackCard(
          child: Row(
            children: [
              const Icon(Icons.hourglass_top_rounded, color: MuscColors.yellow),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.statusPendingTitle,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.yellow)),
                    const SizedBox(height: 4),
                    Text(l10n.statusPendingBody,
                        style: const TextStyle(fontSize: 14, height: 1.4, color: MuscColors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
