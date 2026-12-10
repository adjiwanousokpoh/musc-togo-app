import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_logo.dart';
import '../../payments/domain/dues_status.dart';
import '../domain/app_user.dart';

class MemberCardScreen extends ConsumerWidget {
  const MemberCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Carte de membre',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
            const SizedBox(height: 24),
            if (user != null && user.membershipStatus == MembershipStatus.member)
              Expanded(child: _CardView(user: user))
            else
              const Expanded(child: _NoCard()),
          ],
        ),
      ),
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.user});
  final AppUser user;

  String get _initials {
    final f = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final l = user.lastName.isNotEmpty ? user.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = duesStatus(paidUntil: user.paidUntil, now: now);
    final statusColor = switch (status) {
      DuesStatus.upToDate => MuscColors.green,
      DuesStatus.late => MuscColors.red,
      DuesStatus.toPay => const Color(0xFFFF9800),
    };
    final statusLabel = switch (status) {
      DuesStatus.upToDate => 'À jour',
      DuesStatus.late => 'En retard',
      DuesStatus.toPay => 'Non payée',
    };

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: MuscColors.black,
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    const ClubLogo(size: 40),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'MUSC TOGO',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFamily: MuscFonts.display,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        statusLabel,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                if (user.photoUrl != null) ...[
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: NetworkImage(user.photoUrl!),
                    backgroundColor: const Color(0xFF333333),
                  ),
                ] else ...[
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF333333),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _initials,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  user.fullName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                  textAlign: TextAlign.center,
                ),
                if (user.memberNumber != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'N° ${user.memberNumber}',
                    style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.75), fontFamily: MuscFonts.text),
                  ),
                ],
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (user.memberSince != null)
                        _InfoItem(label: 'Membre depuis', value: DateFormat('MMM yyyy', 'fr_FR').format(user.memberSince!)),
                      if (user.paidUntil != null)
                        _InfoItem(label: 'Cotisation jusqu\'au', value: DateFormat('dd/MM/yyyy').format(user.paidUntil!)),
                      if (user.city.isNotEmpty)
                        _InfoItem(label: 'Ville', value: user.city),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEDEDED),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF555555)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Présente cette carte pour t\'identifier lors des événements du club.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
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

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text)),
      ],
    );
  }
}

class _NoCard extends StatelessWidget {
  const _NoCard();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.badge_outlined, size: 64, color: Color(0xFFCCCCCC)),
          SizedBox(height: 16),
          Text(
            'Carte non disponible',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Ta carte sera disponible une fois ton adhésion validée.',
            style: TextStyle(fontSize: 13, color: Color(0xFF999999), fontFamily: MuscFonts.text),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
