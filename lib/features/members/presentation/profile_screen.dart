import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/app_user.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: MuscColors.yellow)),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _whiteBars,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(onEdit: () => context.push(Routes.editProfile)),
                const SizedBox(height: 24),
                _IdentityBanner(user: user),
                const SizedBox(height: 16),
                if (user.profession != null ||
                    user.bio != null ||
                    user.whatsappNumber != null) ...[
                  _AboutSection(user: user),
                  const SizedBox(height: 16),
                ],
                _GreyMenuItem(
                  icon: Icons.edit_rounded,
                  title: 'Modifier mon profil',
                  subtitle: 'Photo, nom, infos personnelles',
                  onTap: () => context.push(Routes.editProfile),
                ),
                const SizedBox(height: 8),
                _GreyMenuItem(
                  icon: Icons.credit_card_rounded,
                  title: 'Ma carte de membre',
                  subtitle: 'QR code et numero de membre',
                  onTap: () => context.push(Routes.memberCard),
                ),
                const SizedBox(height: 8),
                _GreyMenuItem(
                  icon: Icons.lock_outline_rounded,
                  title: 'Confidentialite',
                  subtitle: 'Ce que les membres voient de toi',
                  onTap: () => context.push(Routes.privacy),
                ),
                const SizedBox(height: 8),
                _GreyMenuItem(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Gerer mes alertes',
                  onTap: () => context.push(Routes.notifications),
                ),
                const SizedBox(height: 8),
                _GreyMenuItem(
                  icon: Icons.receipt_long_rounded,
                  title: 'Ma cotisation et mes recus',
                  subtitle: 'Historique et statut',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _GreyMenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Aide et contact',
                  subtitle: 'FAQ, contacter le bureau',
                  onTap: () => context.push(Routes.helpContact),
                ),
                const SizedBox(height: 8),
                _GreyMenuItem(
                  icon: Icons.menu_book_rounded,
                  title: 'Reglement du club',
                  subtitle: 'Consulter les regles',
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                _SignOutButton(onTap: () => showSignOutSheet(context, ref)),
                const SizedBox(height: 16),
                const _VersionLabel(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onEdit});
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(Routes.home);
          }
        }),
        const Expanded(
          child: Text(
            'Mon profil',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111111),
            ),
          ),
        ),
        GestureDetector(
          onTap: onEdit,
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            child: const Icon(Icons.edit_outlined, color: Color(0xFF111111), size: 22),
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Retour',
      child: Material(
        color: MuscColors.black,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const SizedBox.square(
            dimension: 48,
            child: Icon(Icons.arrow_back_rounded, color: MuscColors.yellow, size: 22),
          ),
        ),
      ),
    );
  }
}

// Banniere rouge avec degrade et maillot SVG floque (prenom + numero membre)
class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.user});
  final AppUser user;

  static String _initials(String firstName, String lastName) {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }

  @override
  Widget build(BuildContext context) {
    final isMember = user.membershipStatus == MembershipStatus.member;
    final paidOk = user.paidUntil != null && user.paidUntil!.isAfter(DateTime.now());
    final memberNum = user.memberNumber ?? '';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC4161C), Color(0xFF6B0D10)],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Maillot SVG en filigrane (cote droit)
          Positioned(
            right: -20,
            top: -10,
            child: Opacity(
              opacity: 0.12,
              child: _JerseySvg(
                name: user.firstName.isNotEmpty ? user.firstName.toUpperCase() : '',
                number: memberNum,
                size: 180,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: MuscColors.yellow, width: 3),
                    image: user.photoUrl != null
                        ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover)
                        : null,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  alignment: Alignment.center,
                  child: user.photoUrl == null
                      ? Text(
                          _initials(user.firstName, user.lastName),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                // Infos
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if (memberNum.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'N $memberNum',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      if (isMember)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: paidOk ? MuscColors.green : const Color(0xFFCC3333),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            paidOk ? 'Cotisation a jour' : 'Cotisation en retard',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      if (!isMember)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusLabel(user.membershipStatus),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _statusLabel(MembershipStatus s) {
    switch (s) {
      case MembershipStatus.pending:
        return 'En attente de validation';
      case MembershipStatus.refused:
        return 'Demande refusee';
      case MembershipStatus.member:
        return 'Membre';
      case MembershipStatus.none:
        return 'Pas encore membre';
    }
  }
}

// SVG simplifie d un maillot de foot avec prenom et numero
class _JerseySvg extends StatelessWidget {
  const _JerseySvg({required this.name, required this.number, required this.size});
  final String name;
  final String number;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.2),
      painter: _JerseyPainter(name: name, number: number),
    );
  }
}

class _JerseyPainter extends CustomPainter {
  const _JerseyPainter({required this.name, required this.number});
  final String name;
  final String number;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;

    final w = size.width;
    final h = size.height;

    // Corps du maillot
    final body = Path()
      ..moveTo(w * 0.25, h * 0.1)
      ..lineTo(w * 0.1, h * 0.3)
      ..lineTo(w * 0.25, h * 0.35)
      ..lineTo(w * 0.25, h * 0.95)
      ..lineTo(w * 0.75, h * 0.95)
      ..lineTo(w * 0.75, h * 0.35)
      ..lineTo(w * 0.9, h * 0.3)
      ..lineTo(w * 0.75, h * 0.1)
      ..quadraticBezierTo(w * 0.5, h * 0.18, w * 0.25, h * 0.1)
      ..close();
    canvas.drawPath(body, paint);

    // Manches
    final leftSleeve = Path()
      ..moveTo(w * 0.25, h * 0.1)
      ..lineTo(w * 0.0, h * 0.08)
      ..lineTo(w * 0.1, h * 0.3)
      ..lineTo(w * 0.25, h * 0.35);
    canvas.drawPath(leftSleeve, paint);

    final rightSleeve = Path()
      ..moveTo(w * 0.75, h * 0.1)
      ..lineTo(w * 1.0, h * 0.08)
      ..lineTo(w * 0.9, h * 0.3)
      ..lineTo(w * 0.75, h * 0.35);
    canvas.drawPath(rightSleeve, paint);

    // Numero
    if (number.isNotEmpty) {
      final numPainter = TextPainter(
        text: TextSpan(
          text: number,
          style: TextStyle(
            color: Colors.white,
            fontSize: h * 0.22,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      numPainter.paint(
        canvas,
        Offset(w / 2 - numPainter.width / 2, h * 0.5 - numPainter.height / 2),
      );
    }

    // Nom
    if (name.isNotEmpty) {
      final namePainter = TextPainter(
        text: TextSpan(
          text: name.length > 10 ? name.substring(0, 10) : name,
          style: TextStyle(
            color: Colors.white,
            fontSize: h * 0.08,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: w * 0.7);
      namePainter.paint(
        canvas,
        Offset(w / 2 - namePainter.width / 2, h * 0.38),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JerseyPainter old) =>
      old.name != name || old.number != number;
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'A propos',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (user.profession != null) ...[
                Text(
                  user.profession!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (user.bio != null) ...[
                Text(
                  user.bio!,
                  style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 12),
              ],
              if (user.whatsappNumber != null)
                GestureDetector(
                  onTap: () => launchUrl(
                    Uri.parse('https://wa.me/${user.whatsappNumber!.replaceAll(RegExp(r'[^0-9]'), '')}'),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.message_rounded, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'WhatsApp : ${user.whatsappNumber}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// Menu gris clair avec icone rouge fonce (#9B1117)
class _GreyMenuItem extends StatelessWidget {
  const _GreyMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: MuscColors.red.withValues(alpha: 0.1),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: MuscColors.red, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111111),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF888888)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFFCCCCCC), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: const Color(0xFF111111).withValues(alpha: 0.2), width: 1.5),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: const SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, size: 18, color: Color(0xFF111111)),
              SizedBox(width: 8),
              Text(
                'Se deconnecter',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111111),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionLabel extends StatelessWidget {
  const _VersionLabel();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? '...';
        return Text(
          'Version $version',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
        );
      },
    );
  }
}

Future<void> showSignOutSheet(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Te deconnecter ?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ta carte de membre reste sur ton telephone, meme hors connexion. Tu pourras te reconnecter avec ton e-mail.',
            style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 24),
          Material(
            color: MuscColors.black,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => Navigator.pop(context, false),
              child: const SizedBox(
                height: 56,
                child: Center(
                  child: Text(
                    'Rester connecte',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.transparent,
            shape: StadiumBorder(
              side: BorderSide(color: const Color(0xFF111111).withValues(alpha: 0.2), width: 1.5),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => Navigator.pop(context, true),
              child: const SizedBox(
                height: 56,
                child: Center(
                  child: Text(
                    'Se deconnecter',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  if (result == true && context.mounted) {
    await ref.read(authRepositoryProvider).signOut();
    if (context.mounted) context.go(Routes.welcome);
  }
}