import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../domain/app_user.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

/// Profil seul (fond blanc) : compte inscrit mais pas encore membre.
/// Maquettes ProfilAttente et ProfilRefus.
class ProfileOnlyScreen extends ConsumerWidget {
  const ProfileOnlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;

    ref.listen(currentUserProvider, (_, next) {
      if (next.value?.membershipStatus == MembershipStatus.member) {
        context.go(Routes.home);
      }
    });

    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
            child: CircularProgressIndicator(color: MuscColors.yellow)),
      );
    }

    Future<void> signOut() async {
      await ref.read(authRepositoryProvider).signOut();
      if (context.mounted) context.go(Routes.welcome);
    }

    final initials = _initials(user.firstName, user.lastName);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _whiteBars,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header : "Mon profil" + "Modifier"
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Mon profil',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111111),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                // TODO: navigate to edit profile
                              },
                              child: Text(
                                'Modifier',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF111111),
                                  decoration: TextDecoration.underline,
                                  decorationColor: Color(0xFF111111),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Avatar + nom + email + section
                        Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: MuscColors.black,
                                image: user.photoUrl != null
                                    ? DecorationImage(
                                        image: NetworkImage(user.photoUrl!),
                                        fit: BoxFit.cover)
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: user.photoUrl == null
                                  ? Text(
                                      initials,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.fullName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111111),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.email,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Section : ${user.city}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Status card
                        switch (user.membershipStatus) {
                          MembershipStatus.pending => _PendingCard(),
                          MembershipStatus.refused =>
                            _RefusedCard(reason: user.refusalReason),
                          _ => _NoneCard(l10n: l10n),
                        },

                        const SizedBox(height: 16),

                        // Help text
                        Text(
                          user.membershipStatus == MembershipStatus.refused
                              ? 'Tu peux corriger ton profil et refaire une demande. Pour toute question, contacte le bureau.'
                              : 'Une fois ta demande validée, l\'app s\'ouvre en entier : actus, matchs, événements et ta carte.',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: Color(0xFF222222),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer buttons
                const SizedBox(height: 16),
                if (user.membershipStatus == MembershipStatus.refused) ...[
                  YellowButton(
                    label: l10n.profileOnlyRetry,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.push(Routes.signUpRulesResend),
                  ),
                  const SizedBox(height: 8),
                ],
                const _WhatsAppBureauButton(),
                const SizedBox(height: 8),
                _SignOutLink(onTap: signOut),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _initials(String firstName, String lastName) {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }
}

/// Lien "Se déconnecter" en style fond blanc (texte noir souligné).
class _SignOutLink extends StatelessWidget {
  const _SignOutLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: const SizedBox(
          height: 48,
          child: Center(
            widthFactor: 1,
            child: Text(
              'Se déconnecter',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF111111),
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFF111111),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte noire : demande en attente avec tracker 3 étapes.
class _PendingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Icon(Icons.access_time_rounded,
                  color: MuscColors.yellow, size: 24),
              const SizedBox(width: 12),
              const Text(
                'Demande en attente',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Step 1: Demande envoyée (done)
          _TrackerStep(
            icon: _StepIcon.done,
            title: 'Demande envoyée',
            subtitle: _formatDate(DateTime.now()),
          ),
          const SizedBox(height: 16),

          // Step 2: Examen par le bureau (in progress)
          const _TrackerStep(
            icon: _StepIcon.inProgress,
            title: 'Examen par le bureau',
            subtitle: 'En cours',
          ),
          const SizedBox(height: 16),

          // Step 3: Validation et carte de membre (pending)
          const _TrackerStep(
            icon: _StepIcon.pending,
            title: 'Validation et carte de membre',
            subtitle: 'Tu recevras une notification',
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime d) =>
      'Le ${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

enum _StepIcon { done, inProgress, pending }

class _TrackerStep extends StatelessWidget {
  const _TrackerStep({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final _StepIcon icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildIcon(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: icon == _StepIcon.pending
                      ? const Color(0xCCFFFFFF)
                      : Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xD9FFFFFF),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIcon() {
    switch (icon) {
      case _StepIcon.done:
        return Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: MuscColors.green,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 16),
        );
      case _StepIcon.inProgress:
        return Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: MuscColors.yellow,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: MuscColors.black,
            ),
          ),
        );
      case _StepIcon.pending:
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0x99FFFFFF),
              width: 2,
            ),
          ),
        );
    }
  }
}

/// Carte blanche bordée : demande refusée.
class _RefusedCard extends StatelessWidget {
  const _RefusedCard({this.reason});
  final String? reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x38000000), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: MuscColors.red, size: 24),
              const SizedBox(width: 12),
              const Text(
                'Demande non acceptée',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF000000),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Motif : ${reason ?? '—'}',
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Color(0xFF000000),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Réponse du ${_formatDate(DateTime.now())}',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF444444),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

const _bureauWhatsApp = '22890006923';

class _WhatsAppBureauButton extends StatelessWidget {
  const _WhatsAppBureauButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF25D366),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
        label: const Text('Contacter le bureau sur WhatsApp'),
        onPressed: () async {
          final uri = Uri.parse('https://wa.me/$_bureauWhatsApp');
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        },
      ),
    );
  }
}

/// Carte noire : pas de demande envoyee.
class _NoneCard extends StatelessWidget {
  const _NoneCard({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        l10n.statusNoneBody,
        style: const TextStyle(
          fontSize: 14,
          height: 1.4,
          color: Colors.white,
        ),
      ),
    );
  }
}
