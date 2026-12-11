import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../payments/domain/dues_status.dart';
import '../domain/app_user.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class MemberCardScreen extends ConsumerWidget {
  const MemberCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _whiteBars,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Material(
                      color: MuscColors.black,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.pop(),
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Profil', style: TextStyle(fontSize: 13, color: Color(0xFF555555))),
                          const Text(
                            'Ma carte de membre',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: user != null && user.membershipStatus == MembershipStatus.member
                      ? _CardView(user: user)
                      : const _NoCard(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = duesStatus(paidUntil: user.paidUntil, now: now);
    final isUpToDate = status == DuesStatus.upToDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --- Carte membre ---
        Container(
          height: 214,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0, 0.45, 1.0],
              colors: [Color(0xFFC4161C), Color(0xFF9B1117), Color(0xFF000000)],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x59_9B1117),
                blurRadius: 36,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: logo + name + status chip
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Logo', style: TextStyle(fontSize: 11, color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'MUSC TOGO',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFamily: MuscFonts.display,
                          letterSpacing: 0.04 * 20,
                        ),
                      ),
                    ),
                    Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: isUpToDate ? MuscColors.green : MuscColors.red,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            isUpToDate ? 'À jour' : 'En retard',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Bottom: name + details
                Text(
                  user.fullName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (user.memberNumber != null)
                      _CardDetail(label: 'N° membre', value: user.memberNumber!),
                    if (user.paidUntil != null) ...[
                      const SizedBox(width: 24),
                      _CardDetail(
                        label: 'Valable jusqu\'au',
                        value: _fmt(user.paidUntil!),
                      ),
                    ],
                    if (user.memberSince != null) ...[
                      const SizedBox(width: 24),
                      _CardDetail(label: 'Depuis', value: '${user.memberSince!.year}'),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // --- QR code section ---
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _QrPlaceholder(data: user.memberNumber ?? user.uid),
              ),
              const SizedBox(height: 10),
              const Text(
                'À montrer à l\'entrée',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pour les événements : projections et sorties du club. Marche sans connexion.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // --- Info rows ---
        _InfoRow(
          label: 'Cotisation ${DateTime.now().year}',
          value: user.paidUntil != null ? 'Payée le ${_fmtShort(user.paidUntil!)}' : 'Non payée',
        ),
        _InfoRow(label: 'Rôle', value: 'Membre'),
        _InfoRow(label: 'Ville', value: '${user.city}, ${user.country}'),
        const SizedBox(height: 16),

        // --- Buttons ---
        Row(
          children: [
            Expanded(
              child: Material(
                color: MuscColors.yellow,
                borderRadius: BorderRadius.circular(28),
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fonctionnalité à venir')),
                  ),
                  child: const SizedBox(
                    height: 56,
                    child: Center(
                      child: Text(
                        'Enregistrer en image',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Material(
                color: MuscColors.black,
                borderRadius: BorderRadius.circular(28),
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fonctionnalité à venir')),
                  ),
                  child: const SizedBox(
                    height: 56,
                    child: Center(
                      child: Text(
                        'Partager',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  static String _fmtShort(DateTime d) =>
      '${d.day} ${_months[d.month - 1]}.';
  static const _months = ['jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.'];
}

class _CardDetail extends StatelessWidget {
  const _CardDetail({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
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
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF555555)))),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
        ],
      ),
    );
  }
}

/// QR code simplifié — carré noir sur fond blanc.
/// En production, utiliser le package qr_flutter avec les données réelles.
class _QrPlaceholder extends StatelessWidget {
  const _QrPlaceholder({required this.data});
  final String data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      height: 164,
      child: CustomPaint(painter: _QrPainter()),
    );
  }
}

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF111111);
    final cell = size.width / 17;

    void rect(int col, int row, {int w = 1, int h = 1}) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(col * cell, row * cell, w * cell, h * cell),
          Radius.circular(cell * 0.15),
        ),
        paint,
      );
    }

    // Corner patterns
    for (final (ox, oy) in [(0, 0), (10, 0), (0, 10)]) {
      rect(ox, oy, w: 7, h: 1);
      rect(ox, oy + 6, w: 7, h: 1);
      rect(ox, oy + 1, w: 1, h: 5);
      rect(ox + 6, oy + 1, w: 1, h: 5);
      rect(ox + 2, oy + 2, w: 3, h: 3);
    }

    // Timing
    for (int i = 8; i <= 8; i += 2) {
      rect(i, 6);
      rect(6, i);
    }

    // Data modules (placeholder pattern)
    for (final pos in [
      (8, 8), (9, 9), (10, 8), (8, 10), (11, 9), (12, 8),
      (13, 11), (14, 12), (15, 11), (16, 12),
      (8, 13), (9, 14), (10, 15), (11, 16),
    ]) {
      rect(pos.$1, pos.$2);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NoCard extends StatelessWidget {
  const _NoCard();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 300,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.badge_outlined, size: 64, color: Color(0xFFCCCCCC)),
            SizedBox(height: 16),
            Text(
              'Carte non disponible',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              "Ta carte sera disponible une fois ton adhésion validée.",
              style: TextStyle(fontSize: 13, color: Color(0xFF999999)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
