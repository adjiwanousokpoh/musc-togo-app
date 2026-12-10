import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_flow.dart';
import 'auth_widgets.dart';

/// Inscription, étape 4 : règlement du club et envoi de la demande.
/// Avec [resend], la personne a déjà un profil (demande refusée ou jamais
/// envoyée) : on envoie seulement la demande, puis retour au profil.
class RulesScreen extends ConsumerStatefulWidget {
  const RulesScreen({super.key, this.resend = false});

  final bool resend;

  @override
  ConsumerState<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends ConsumerState<RulesScreen> {
  var _accepted = false;
  var _sending = false;

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      if (widget.resend) {
        await ref.read(membershipRepositoryProvider).requestMembership(claimsExistingMember: false);
        if (mounted) context.go(Routes.myProfile);
      } else {
        await ref.read(authFlowProvider.notifier).submitApplication();
        if (mounted) context.go(Routes.signUpSent);
      }
    } on BackendException catch (e) {
      if (mounted) showMuscSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthScaffold(
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.myProfile),
      step: widget.resend ? null : 4,
      footer: [
        YellowButton(
          label: l10n.rulesSend,
          loading: _sending,
          onPressed: _accepted ? _send : null,
        ),
      ],
      children: [
        TwoLineTitle(l10n.rulesTitleLine1, l10n.rulesTitleLine2),
        Lead(l10n.rulesLead),
        Container(
          margin: const EdgeInsets.only(top: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: MuscColors.white, borderRadius: BorderRadius.circular(16)),
          child: Text(
            l10n.rulesText,
            style: const TextStyle(fontSize: 14, height: 1.6, color: MuscColors.black),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          checked: _accepted,
          child: InkWell(
            onTap: () => setState(() => _accepted = !_accepted),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _accepted ? MuscColors.yellow : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: _accepted ? null : Border.all(color: MuscColors.white, width: 2),
                    ),
                    child: _accepted ? const Icon(Icons.check_rounded, size: 18, color: MuscColors.black) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.rulesAccept, style: const TextStyle(fontSize: 15, height: 1.5)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
