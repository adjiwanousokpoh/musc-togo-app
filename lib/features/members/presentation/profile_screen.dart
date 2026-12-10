import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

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
                _IdentityCard(user: user),
                if (user.profession != null ||
                    user.bio != null ||
                    user.whatsappNumber != null) ...[
                  const SizedBox(height: 24),
                  _AboutSection(user: user),
                ],
                const SizedBox(height: 24),
                _MenuItem(
                  icon: Icons.edit_rounded,
                  title: 'Modifier mon profil',
                  subtitle: 'Photo, nom, infos personnelles',
                  onTap: () => context.push(Routes.editProfile),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.lock_outline_rounded,
                  title: 'Confidentialité',
                  subtitle: 'Ce que les membres voient de toi',
                  onTap: () => context.push(Routes.privacy),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.receipt_long_rounded,
                  title: 'Ma cotisation et mes reçus',
                  subtitle: 'Historique et statut',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Aide et contact',
                  subtitle: 'FAQ, contacter le bureau',
                  onTap: () => context.push(Routes.helpContact),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.menu_book_rounded,
                  title: 'Règlement du club',
                  subtitle: 'Consulter les règles',
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                _SignOutButton(
                  onTap: () => showSignOutSheet(context, ref),
                ),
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

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(user.firstName, user.lastName);
    final isMember = user.membershipStatus == MembershipStatus.member;
    final paidOk = user.paidUntil != null && user.paidUntil!.isAfter(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: MuscColors.yellow, width: 3),
              image: user.photoUrl != null
                  ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover)
                  : null,
            ),
            alignment: Alignment.center,
            child: user.photoUrl == null
                ? Text(
                    initials,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.fullName,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: const TextStyle(fontSize: 14, color: Color(0xCCFFFFFF)),
            textAlign: TextAlign.center,
          ),
          if (isMember) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (user.memberSince != null) _Badge(
                  text: 'Membre depuis ${user.memberSince!.year}',
                  color: const Color(0x33FFFFFF),
                  textColor: Colors.white,
                ),
                _Badge(
                  text: paidOk ? 'Cotisation à jour' : 'Cotisation en retard',
                  color: paidOk ? MuscColors.green : const Color(0xFFCC3333),
                  textColor: Colors.white,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _initials(String firstName, String lastName) {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color, required this.textColor});
  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }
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
          'À propos',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
        ),
        const SizedBox(height: 12),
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
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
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
                Container(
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
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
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

class _MenuItem extends StatelessWidget {
  const _MenuItem({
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
      color: MuscColors.black,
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
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: MuscColors.yellow, size: 22),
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
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20),
                ),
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
      shape: StadiumBorder(side: BorderSide(color: const Color(0xFF111111).withValues(alpha: 0.2), width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: const SizedBox(
          height: 56,
          child: Center(
            child: Text(
              'Se déconnecter',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
            ),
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
            'Te déconnecter ?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ta carte de membre reste sur ton téléphone, même hors connexion. Tu pourras te reconnecter avec ton e-mail.',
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
                    'Rester connecté',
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
                    'Se déconnecter',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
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
