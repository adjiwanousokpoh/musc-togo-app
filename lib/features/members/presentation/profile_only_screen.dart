import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../../notifications/application/notification_host.dart';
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
        body: Center(child: CircularProgressIndicator(color: MuscColors.yellow)),
      );
    }

    Future<void> signOut() async {
      await signOutAndForgetDevice(ref);
      if (context.mounted) context.go(Routes.welcome);
    }

    final initials = _initials(user.firstName, user.lastName);
    final isRefused = user.membershipStatus == MembershipStatus.refused;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _whiteBars,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Text(
                    'Ma demande',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                  ),
                ),
                const SizedBox(height: 16),

                // User card (black)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: MuscColors.black,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MuscColors.redDark,
                            border: Border.all(color: MuscColors.yellow, width: 3),
                            image: user.photoUrl != null
                                ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover)
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: user.photoUrl == null
                              ? Text(initials, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white))
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${user.profession ?? ''}${user.profession != null && user.city.isNotEmpty ? ', ' : ''}${user.city}',
                                style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Status card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: isRefused
                      ? _RefusedStatusCard(user: user)
                      : const _PendingStatusCard(),
                ),
                const SizedBox(height: 16),

                // Mon profil section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Mon profil',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(Routes.editProfile),
                            child: const SizedBox(
                              height: 48,
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  'Modifier',
                                  style: TextStyle(fontSize: 13, color: MuscColors.redDark),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      _ProfileRow(label: 'Pays et ville', value: '${user.country}, ${user.city}'),
                      _ProfileRow(label: 'Profession', value: user.profession ?? '—'),
                      _ProfileRow(
                        label: 'WhatsApp',
                        value: user.whatsappNumber != null ? _maskPhone(user.whatsappNumber!) : '—',
                      ),
                      _ProfileRow(label: 'E-mail', value: user.email),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Hint text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    isRefused
                        ? 'Corrige ton profil si besoin, puis refais une demande. Pour toute question, contacte le bureau.'
                        : "Une fois ta demande validée, l'app s'ouvre en entier : événements, matchs, communauté et ta carte.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                  ),
                ),
                const SizedBox(height: 16),

                // "Refaire une demande" button (refused only)
                if (isRefused)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: YellowButton(
                      label: l10n.profileOnlyRetry,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => context.push(Routes.signUpRulesResend),
                    ),
                  ),

                // Sign out link
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: Center(
                    child: InkWell(
                      onTap: signOut,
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
                  ),
                ),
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

  static String _maskPhone(String phone) {
    if (phone.length < 4) return phone;
    final visible = phone.substring(0, phone.length - 4);
    return '$visible•• ••';
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE6E6E6))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF555555))),
          ),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
        ],
      ),
    );
  }
}

class _PendingStatusCard extends StatelessWidget {
  const _PendingStatusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Yellow chip
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: MuscColors.yellow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time_rounded, size: 16, color: Colors.black),
                SizedBox(width: 6),
                Text('En attente', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Step 1: done
          _Step(
            isDone: true,
            isInProgress: false,
            title: 'Demande envoyée',
            subtitle: 'Le ${_today()}',
            showLine: true,
          ),
          // Step 2: in progress
          _Step(
            isDone: false,
            isInProgress: true,
            title: 'Examen par le bureau',
            subtitle: 'En cours',
            showLine: true,
          ),
          // Step 3: pending
          _Step(
            isDone: false,
            isInProgress: false,
            title: 'Validation et carte de membre',
            subtitle: 'Tu recevras une notification',
            showLine: false,
          ),
        ],
      ),
    );
  }

  static String _today() {
    final d = DateTime.now();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.isDone,
    required this.isInProgress,
    required this.title,
    required this.subtitle,
    required this.showLine,
  });
  final bool isDone;
  final bool isInProgress;
  final String title;
  final String subtitle;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _buildDot(),
            if (showLine)
              Container(width: 2, height: 20, color: isDone ? MuscColors.green : const Color(0xFFE2E2E2)),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: showLine ? 18 : 0, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: (!isDone && !isInProgress) ? const Color(0xFF888888) : const Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xFF555555))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDot() {
    if (isDone) {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.green),
        child: const Icon(Icons.check, color: Colors.white, size: 16),
      );
    }
    if (isInProgress) {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.yellow),
      );
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD0D0D0), width: 2),
      ),
    );
  }
}

class _RefusedStatusCard extends StatelessWidget {
  const _RefusedStatusCard({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE3E4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Red chip
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: MuscColors.red,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: Colors.white),
                SizedBox(width: 6),
                Text('Demande non acceptée', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text('Motif du bureau', style: TextStyle(fontSize: 13, color: Color(0xFF5A0A0E))),
          const SizedBox(height: 4),
          Text(
            user.refusalReason ?? '—',
            style: const TextStyle(fontSize: 16, height: 1.45, color: Color(0xFF111111)),
          ),
          const SizedBox(height: 4),
          Text(
            'Réponse du ${_formatDate(DateTime.now())}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF5A0A0E)),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
