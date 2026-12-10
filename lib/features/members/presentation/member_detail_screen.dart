import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../domain/app_user.dart';

class MemberDetailScreen extends StatelessWidget {
  const MemberDetailScreen({super.key, required this.member});
  final AppUser member;

  String get _initials {
    final f = member.firstName.isNotEmpty ? member.firstName[0] : '';
    final l = member.lastName.isNotEmpty ? member.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  Color get _avatarColor {
    final hash = member.uid.hashCode;
    const colors = [
      Color(0xFFC4161C),
      Color(0xFF6D4CC2),
      Color(0xFF555555),
      Color(0xFF00703C),
      Color(0xFF1F5FA8),
      Color(0xFFA3480F),
    ];
    return colors[hash.abs() % colors.length];
  }

  String? get _roleLabel => switch (member.role) {
        UserRole.superadmin => 'Bureau, président',
        UserRole.president => 'Bureau, président',
        UserRole.board => 'Bureau',
        UserRole.treasurer => 'Trésorier',
        null => null,
      };

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (member.photoUrl != null)
              Positioned.fill(
                child: Image.network(member.photoUrl!, fit: BoxFit.cover),
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.3, -1),
                    end: Alignment(-0.3, 1),
                    colors: [Color(0xFF5A4A3E), Color(0xFF3A2E26)],
                  ),
                ),
              ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.75),
                      Colors.black.withValues(alpha: 0.92),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(context),
                  const Spacer(),
                  _buildContent(context),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _avatarColor,
              border: Border.all(color: MuscColors.yellow, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              _initials,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Membre depuis',
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 2),
                Text(
                  member.memberSince != null ? '${member.memberSince!.year}' : '—',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.18),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.close_rounded, size: 22, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_roleLabel != null)
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                color: Colors.white.withValues(alpha: 0.12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.group_rounded, size: 16, color: MuscColors.yellow),
                  const SizedBox(width: 6),
                  Text(
                    _roleLabel!,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                  ),
                ],
              ),
            ),
          Text(
            member.firstName,
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, height: 1.05, color: Colors.white, fontFamily: MuscFonts.text),
          ),
          Text(
            member.lastName,
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, height: 1.05, color: Colors.white, fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 8),
          Text(
            [
              if (member.profession != null && member.professionVisible) member.profession!,
              member.city,
            ].join(', '),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
          ),
          if (member.bio != null && member.professionVisible) ...[
            const SizedBox(height: 8),
            Text(
              member.bio!,
              style: TextStyle(fontSize: 16, height: 1.45, color: Colors.white.withValues(alpha: 0.88), fontFamily: MuscFonts.text),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              if (member.whatsappNumber != null && member.whatsappVisible) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      final cleaned = member.whatsappNumber!.replaceAll(RegExp(r'[^\d+]'), '');
                      launchUrl(Uri.parse('https://wa.me/$cleaned'));
                    },
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: MuscColors.green,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_rounded, size: 20, color: Colors.white),
                          SizedBox(width: 8),
                          Text('WhatsApp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.reply_rounded, size: 20, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Partager', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (member.birthDate != null && member.birthDateVisible) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.cake_outlined, size: 18, color: MuscColors.yellow),
                const SizedBox(width: 8),
                Text(
                  'Anniversaire le ${member.birthDate!.day} ${_monthName(member.birthDate!.month)}',
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _monthName(int month) => const [
        'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
        'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
      ][month - 1];
}
