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
            padding: const EdgeInsets.fromLTRB(0, 48, 0, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header : retour + titre
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                  child: Row(
                    children: [
                      _BackButton(onPressed: () {
                        if (context.canPop()) { context.pop(); }
                        else { context.go(Routes.home); }
                      }),
                      const Expanded(
                        child: Text(
                          'Mon profil',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Banniere identite rouge
                      _IdentityBanner(user: user, onEdit: () => context.push(Routes.editProfile)),
                      const SizedBox(height: 8),
                      // A propos
                      if (user.profession != null || user.bio != null || user.whatsappNumber != null)
                        _AboutSection(user: user),
                      if (user.profession != null || user.bio != null || user.whatsappNumber != null)
                        const SizedBox(height: 8),
                      // Carte de membre (bouton special degrade noir-rouge)
                      _MemberCardButton(onTap: () => context.push(Routes.memberCard)),
                      const SizedBox(height: 8),
                      // Menus gris
                      _MenuItem(
                        icon: const _ProfileIcon(),
                        title: 'Modifier mon profil',
                        subtitle: 'Photo, nom, bio, profession, WhatsApp',
                        onTap: () => context.push(Routes.editProfile),
                      ),
                      const SizedBox(height: 8),
                      _MenuItem(
                        icon: const _BellIcon(),
                        title: 'Notifications',
                        subtitle: 'Matchs, evenements, annonces',
                        onTap: () => context.push(Routes.notifications),
                      ),
                      const SizedBox(height: 8),
                      _MenuItem(
                        icon: const _ShieldIcon(),
                        title: 'Confidentialite',
                        subtitle: 'Ce que les membres voient de toi',
                        onTap: () => context.push(Routes.privacy),
                      ),
                      const SizedBox(height: 8),
                      _MenuItem(
                        icon: const _ReceiptIcon(),
                        title: 'Ma cotisation et mes recus',
                        subtitle: 'Statut et historique des paiements',
                        onTap: () {},
                      ),
                      const SizedBox(height: 8),
                      _MenuItem(
                        icon: const _HelpIcon(),
                        title: 'Aide et contact',
                        subtitle: 'Questions frequentes, contacter le bureau',
                        onTap: () => context.push(Routes.helpContact),
                      ),
                      const SizedBox(height: 8),
                      _MenuItem(
                        icon: const _DocIcon(),
                        title: 'Reglement du club',
                        subtitle: 'Consulter le reglement',
                        onTap: () {},
                      ),
                      const SizedBox(height: 16),
                      // Deconnexion
                      _SignOutButton(onTap: () => showSignOutSheet(context, ref)),
                      const SizedBox(height: 16),
                      const _VersionLabel(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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

// Banniere identite : gradient rouge, jersey SVG filigrane, avatar 56px en haut,
// nom en bas, badge cotisation, bouton edit en haut a droite
class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.user, required this.onEdit});
  final AppUser user;
  final VoidCallback onEdit;

  static String _initials(String f, String l) =>
      '${f.isNotEmpty ? f[0].toUpperCase() : ''}${l.isNotEmpty ? l[0].toUpperCase() : ''}';

  @override
  Widget build(BuildContext context) {
    final isMember = user.membershipStatus == MembershipStatus.member;
    final paidOk = user.paidUntil != null && user.paidUntil!.isAfter(DateTime.now());
    final memberNum = user.memberNumber ?? '';
    final firstName = user.firstName.isNotEmpty ? user.firstName.toUpperCase() : '';

    return Container(
      height: 264,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0, 0.45, 1],
          colors: [Color(0xFFE01B22), Color(0xFFC4161C), Color(0xFF8E0D12)],
          transform: GradientRotation(2.09), // 120deg
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x4D9B1117), blurRadius: 30, offset: Offset(0, 14)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Jersey SVG filigrane (droite + bas)
          Positioned(
            right: -30,
            bottom: -14,
            child: Opacity(
              opacity: 0.18,
              child: SizedBox(
                width: 168,
                height: 184,
                child: CustomPaint(
                  painter: _JerseyPainter(
                    firstName: firstName.length > 10 ? firstName.substring(0, 10) : firstName,
                    number: memberNum,
                  ),
                ),
              ),
            ),
          ),
          // Contenu
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar en haut gauche + badge
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF6E0B10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.85),
                            blurRadius: 0,
                            spreadRadius: 2,
                          ),
                        ],
                        image: user.photoUrl != null
                            ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: user.photoUrl == null
                          ? Text(
                              _initials(user.firstName, user.lastName),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                            )
                          : null,
                    ),
                    if (isMember)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MuscColors.green,
                            boxShadow: [BoxShadow(color: const Color(0xFFC4161C), blurRadius: 0, spreadRadius: 2)],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 13),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                // Infos en bas
                Text(
                  '${user.firstName}\n${user.lastName}',
                  style: const TextStyle(fontSize: 28, height: 1.1, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                if (isMember) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Membre depuis ${user.memberSince?.year ?? '...'}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xEBFFFFFF)),
                  ),
                ],
                if (memberNum.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'N\u00b0 membre : MT-$memberNum',
                    style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isMember
                              ? (paidOk ? const Color(0xFF3DDC84) : const Color(0xFFFF6B6B))
                              : const Color(0xFFFFB347),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isMember
                            ? (paidOk ? 'Cotisation a jour' : 'Cotisation en retard')
                            : _statusLabel(user.membershipStatus),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Bouton edit en haut a droite
          Positioned(
            top: 14,
            right: 14,
            child: Semantics(
              button: true,
              label: 'Modifier mon profil',
              child: GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.28),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _statusLabel(MembershipStatus s) {
    switch (s) {
      case MembershipStatus.pending: return 'En attente';
      case MembershipStatus.refused: return 'Demande refusee';
      case MembershipStatus.member: return 'Membre';
      case MembershipStatus.none: return 'Pas encore membre';
    }
  }
}

// Jersey SVG custom painter fidele a la maquette
class _JerseyPainter extends CustomPainter {
  const _JerseyPainter({required this.firstName, required this.number});
  final String firstName;
  final String number;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [Color(0xFFD8141C), Color(0xFF8E0D12)],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Corps du maillot (chemins issus de la maquette SVG)
    final body = Path();
    body.moveTo(w * 0.295, h * 0.035);
    body.lineTo(w * 0.4, h * 0.009);
    body.quadraticBezierTo(w * 0.5, h * 0.061, w * 0.6, h * 0.009);
    body.lineTo(w * 0.705, h * 0.035);
    body.lineTo(w * 0.971, h * 0.191);
    body.lineTo(w * 0.867, h * 0.4);
    body.lineTo(w * 0.752, h * 0.348);
    body.lineTo(w * 0.752, h);
    body.lineTo(w * 0.248, h);
    body.lineTo(w * 0.248, h * 0.348);
    body.lineTo(w * 0.133, h * 0.4);
    body.lineTo(w * 0.029, h * 0.191);
    body.close();
    canvas.drawPath(body, fill);
    canvas.drawPath(body, stroke);

    // Col
    final collar = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final collarPath = Path();
    collarPath.moveTo(w * 0.4, h * 0.009);
    collarPath.quadraticBezierTo(w * 0.5, h * 0.061, w * 0.6, h * 0.009);
    canvas.drawPath(collarPath, collar);

    // Nom
    if (firstName.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: firstName,
          style: TextStyle(color: Colors.white, fontSize: h * 0.087, fontWeight: FontWeight.w700, letterSpacing: 2),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: w * 0.7);
      tp.paint(canvas, Offset(w / 2 - tp.width / 2, h * 0.165));
    }

    // Numero
    if (number.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: number,
          style: TextStyle(color: Colors.white, fontSize: h * 0.33, fontWeight: FontWeight.w900),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(w / 2 - tp.width / 2, h * 0.37));
    }
  }

  @override
  bool shouldRepaint(covariant _JerseyPainter old) => old.firstName != firstName || old.number != number;
}

// Section A propos (gris clair)
class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(24)),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('A propos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
          const SizedBox(height: 10),
          if (user.profession != null) ...[
            const Text('Profession', style: TextStyle(fontSize: 13, color: Color(0xFF555555))),
            const SizedBox(height: 2),
            Text(user.profession!, style: const TextStyle(fontSize: 16, color: Color(0xFF111111))),
            const SizedBox(height: 10),
          ],
          if (user.bio != null) ...[
            const Text('Bio', style: TextStyle(fontSize: 13, color: Color(0xFF555555))),
            const SizedBox(height: 2),
            Text(user.bio!, style: const TextStyle(fontSize: 16, height: 1.45, color: Color(0xFF111111))),
            const SizedBox(height: 10),
          ],
          if (user.whatsappNumber != null) ...[
            GestureDetector(
              onTap: () => launchUrl(
                Uri.parse('https://wa.me/${user.whatsappNumber!.replaceAll(RegExp(r'[^0-9]'), '')}'),
                mode: LaunchMode.externalApplication,
              ),
              child: Container(
                height: 48,
                decoration: BoxDecoration(color: const Color(0xFF00703C), borderRadius: BorderRadius.circular(24)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.message_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('WhatsApp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const Text(
            'C\'est ce que les autres membres voient dans Ma communaute.',
            style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Bouton carte de membre : degrade rouge -> noir
class _MemberCardButton extends StatelessWidget {
  const _MemberCardButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(36),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0, 0.6, 1],
            colors: [Color(0xFFC4161C), Color(0xFF9B1117), Color(0xFF000000)],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: const SizedBox(
            height: 72,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _IconBox(
                    icon: Icon(Icons.credit_card_rounded, color: MuscColors.yellow, size: 22),
                    dark: true,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ma carte de membre', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        SizedBox(height: 2),
                        Text('QR code a montrer, marche sans connexion', style: TextStyle(fontSize: 13, color: Color(0xCCFFFFFF))),
                      ],
                    ),
                  ),
                  _ChevronBox(dark: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Item de menu gris clair
class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(36),
      child: InkWell(
        borderRadius: BorderRadius.circular(36),
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _IconBox(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xFF555555))),
                    ],
                  ),
                ),
                const _ChevronBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, this.dark = false});
  final Widget icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
      ),
      alignment: Alignment.center,
      child: icon,
    );
  }
}

class _ChevronBox extends StatelessWidget {
  const _ChevronBox({this.dark = false});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dark ? Colors.white.withValues(alpha: 0.14) : Colors.black.withValues(alpha: 0.06),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.chevron_right_rounded,
        color: dark ? Colors.white : const Color(0xFF555555),
        size: 18,
      ),
    );
  }
}

// Icones SVG inline (couleur rouge fonce sur fond gris, maquette)
class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();
  @override
  Widget build(BuildContext context) => const Icon(Icons.person_outline_rounded, color: Color(0xFF9B1117), size: 22);
}
class _BellIcon extends StatelessWidget {
  const _BellIcon();
  @override
  Widget build(BuildContext context) => const Icon(Icons.notifications_outlined, color: Color(0xFF9B1117), size: 22);
}
class _ShieldIcon extends StatelessWidget {
  const _ShieldIcon();
  @override
  Widget build(BuildContext context) => const Icon(Icons.shield_outlined, color: Color(0xFF9B1117), size: 22);
}
class _ReceiptIcon extends StatelessWidget {
  const _ReceiptIcon();
  @override
  Widget build(BuildContext context) => const Icon(Icons.receipt_long_rounded, color: Color(0xFF9B1117), size: 22);
}
class _HelpIcon extends StatelessWidget {
  const _HelpIcon();
  @override
  Widget build(BuildContext context) => const Icon(Icons.help_outline_rounded, color: Color(0xFF9B1117), size: 22);
}
class _DocIcon extends StatelessWidget {
  const _DocIcon();
  @override
  Widget build(BuildContext context) => const Icon(Icons.description_outlined, color: Color(0xFF9B1117), size: 22);
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: const Color(0xFF111111).withValues(alpha: 0.22), width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: const SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, size: 20, color: Color(0xFF111111)),
              SizedBox(width: 8),
              Text('Se deconnecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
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
        final v = snapshot.data?.version ?? '...';
        return Text('Version $v', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF555555)));
      },
    );
  }
}

Future<void> showSignOutSheet(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Te deconnecter ?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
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
              child: const SizedBox(height: 56, child: Center(child: Text('Rester connecte', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)))),
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.transparent,
            shape: StadiumBorder(side: BorderSide(color: const Color(0xFF111111).withValues(alpha: 0.2), width: 1.5)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => Navigator.pop(context, true),
              child: const SizedBox(height: 56, child: Center(child: Text('Se deconnecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))))),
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