import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../domain/app_user.dart';

/// « Profil seul » : compte inscrit mais pas encore membre. Montre où en est
/// la demande (en attente, refusée, pas envoyée). Passe à l'accueil membre
/// dès que le bureau valide (le profil est suivi en temps réel).
class ProfileOnlyScreen extends ConsumerWidget {
  const ProfileOnlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;

    ref.listen(currentUserProvider, (_, next) {
      if (next.value?.membershipStatus == MembershipStatus.member) context.go(Routes.home);
    });

    if (user == null) {
      return const Scaffold(
        backgroundColor: MuscColors.redDark,
        body: Center(child: CircularProgressIndicator(color: MuscColors.yellow)),
      );
    }

    Future<void> signOut() async {
      await ref.read(authRepositoryProvider).signOut();
      if (context.mounted) context.go(Routes.welcome);
    }

    const cardText = TextStyle(fontSize: 14, height: 1.4, color: MuscColors.white);
    const cardTitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.yellow);

    return AuthScaffold(
      footer: [
        if (user.membershipStatus != MembershipStatus.pending)
          YellowButton(
            label: user.membershipStatus == MembershipStatus.refused ? l10n.profileOnlyRetry : l10n.rulesSend,
            onPressed: () => context.push(Routes.signUpRulesResend),
          ),
        UnderlinedLink(label: l10n.signOut, onPressed: signOut),
      ],
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: MuscColors.yellow,
              backgroundImage: user.photoUrl == null ? null : NetworkImage(user.photoUrl!),
              child: user.photoUrl == null
                  ? Text(
                      user.firstName.isEmpty ? '?' : user.firstName[0].toUpperCase(),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: MuscColors.black),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  Text(user.city, style: const TextStyle(fontSize: 14, color: Color(0xD1FFFFFF))),
                ],
              ),
            ),
          ],
        ),
        TwoLineTitle(l10n.profileOnlyTitleLine1, l10n.profileOnlyTitleLine2(user.firstName)),
        switch (user.membershipStatus) {
          MembershipStatus.pending => _Tracker(l10n: l10n),
          MembershipStatus.refused => BlackCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.statusRefusedTitle, style: cardTitle),
                  const SizedBox(height: 8),
                  Text(l10n.statusRefusedReason(user.refusalReason ?? '—'), style: cardText),
                ],
              ),
            ),
          _ => BlackCard(child: Text(l10n.statusNoneBody, style: cardText)),
        },
      ],
    );
  }
}

/// Suivi en 3 étapes : compte créé, demande envoyée, validation en cours.
class _Tracker extends StatelessWidget {
  const _Tracker({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final steps = [
      (l10n.trackerAccount, true),
      (l10n.trackerSent, true),
      (l10n.trackerReview, false),
    ];
    return BlackCard(
      child: Column(
        children: [
          for (final (label, done) in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    done ? Icons.check_circle_rounded : Icons.hourglass_top_rounded,
                    color: done ? MuscColors.green : MuscColors.yellow,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: done ? FontWeight.w400 : FontWeight.w700,
                        color: MuscColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
