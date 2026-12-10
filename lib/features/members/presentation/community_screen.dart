import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/app_user.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  int _tab = 0; // 0 = Tous, 1 = Bureau, 2 = Ma ville
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).value;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildTabs(),
              const SizedBox(height: 16),
              if (_tab != 1) _buildSearchBar(),
              if (_tab != 1) const SizedBox(height: 16),
              Expanded(
                child: _tab == 1
                    ? _BureauOrgChart(ref: ref)
                    : _MemberList(
                        ref: ref,
                        tab: _tab,
                        query: _search.text,
                        currentCity: currentUser?.city,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
              alignment: Alignment.center,
              child: const Icon(Icons.chevron_left_rounded, size: 22, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Ma communauté',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: StreamBuilder<List<AppUser>>(
        stream: ref.watch(userRepositoryProvider).watchAllMembers(),
        builder: (context, snapshot) {
          final members = snapshot.data ?? [];
          final currentUser = ref.watch(currentUserProvider).value;
          final bureauCount = members.where((m) => m.role != null).length;
          final cityCount = currentUser != null
              ? members.where((m) => m.city.toLowerCase() == currentUser.city.toLowerCase()).length
              : 0;
          final tabs = [
            'TOUS (${members.length})',
            'BUREAU ($bureauCount)',
            'MA VILLE ($cityCount)',
          ];

          return Container(
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F3),
              borderRadius: BorderRadius.circular(26),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: List.generate(3, (i) {
                final active = i == _tab;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: active ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: active
                            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 2))]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        tabs[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.06 * 13,
                          color: active ? const Color(0xFF111111) : const Color(0xFF6B7280),
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFEDEDED),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 20, color: Color(0xFF555555)),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 16, fontFamily: MuscFonts.text, color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Chercher un membre',
                  hintStyle: TextStyle(color: Color(0xFF6B6B6B)),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Member list (tab 0 = all, tab 2 = city)

class _MemberList extends StatelessWidget {
  const _MemberList({required this.ref, required this.tab, required this.query, this.currentCity});
  final WidgetRef ref;
  final int tab;
  final String query;
  final String? currentCity;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: ref.watch(userRepositoryProvider).watchAllMembers(),
      builder: (context, snapshot) {
        var members = snapshot.data ?? [];
        if (tab == 2 && currentCity != null) {
          members = members.where((m) => m.city.toLowerCase() == currentCity!.toLowerCase()).toList();
        }
        if (query.isNotEmpty) {
          final q = query.toLowerCase();
          members = members.where((m) {
            return m.fullName.toLowerCase().contains(q) ||
                (m.profession?.toLowerCase().contains(q) ?? false) ||
                m.city.toLowerCase().contains(q);
          }).toList();
        }

        if (members.isEmpty) {
          return _EmptyState(query: query);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: members.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _MemberCard(member: members[i]),
          ),
        );
      },
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});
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
        UserRole.superadmin => 'Président',
        UserRole.president => 'Président',
        UserRole.board => 'Bureau',
        UserRole.treasurer => 'Trésorier',
        null => null,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.memberDetail, extra: member),
      child: Container(
        decoration: BoxDecoration(
          color: MuscColors.black,
          borderRadius: BorderRadius.circular(28),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _avatarColor,
                    borderRadius: BorderRadius.circular(26),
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
                        member.fullName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                      ),
                      if (member.profession != null && member.professionVisible) ...[
                        const SizedBox(height: 2),
                        Text(
                          member.profession!,
                          style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text),
                        ),
                      ],
                    ],
                  ),
                ),
                if (_roleLabel != null)
                  Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: member.role == UserRole.superadmin || member.role == UserRole.president
                          ? MuscColors.green
                          : MuscColors.yellow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _roleLabel!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: member.role == UserRole.superadmin || member.role == UserRole.president
                            ? Colors.white
                            : Colors.black,
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: Colors.white.withValues(alpha: 0.14)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.city, style: const TextStyle(fontSize: 16, color: Colors.white, fontFamily: MuscFonts.text)),
                      const SizedBox(height: 2),
                      Text('Ville', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.memberSince != null ? '${member.memberSince!.year}' : '—',
                        style: const TextStyle(fontSize: 16, color: Colors.white, fontFamily: MuscFonts.text),
                      ),
                      const SizedBox(height: 2),
                      Text('Membre depuis', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text)),
                    ],
                  ),
                ),
                if (member.whatsappNumber != null && member.whatsappVisible)
                  GestureDetector(
                    onTap: () => _openWhatsApp(member.whatsappNumber!),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.green),
                      alignment: Alignment.center,
                      child: const Icon(Icons.chat_rounded, size: 20, color: Colors.white),
                    ),
                  )
                else
                  Text('Pas de WhatsApp', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openWhatsApp(String number) {
    final cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');
    launchUrl(Uri.parse('https://wa.me/$cleaned'));
  }
}

// ─────────────────────────────────────── Bureau org chart (tab 1)

class _BureauOrgChart extends StatelessWidget {
  const _BureauOrgChart({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: ref.watch(userRepositoryProvider).watchAllMembers(),
      builder: (context, snapshot) {
        final members = snapshot.data ?? [];
        final bureau = members.where((m) => m.role != null).toList();

        if (bureau.isEmpty) {
          return const Center(
            child: Text('Aucun membre du bureau', style: TextStyle(fontSize: 16, color: Color(0xFF555555))),
          );
        }

        final president = bureau.where((m) => m.role == UserRole.superadmin || m.role == UserRole.president).toList();
        final others = bureau.where((m) => m.role != UserRole.superadmin && m.role != UserRole.president).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  image: const DecorationImage(
                    image: AssetImage('assets/dotted_bg.png'),
                    repeat: ImageRepeat.repeat,
                    opacity: 0.12,
                  ),
                  color: const Color(0xFFFAFAFA),
                ),
                child: Column(
                  children: [
                    if (president.isNotEmpty) ...[
                      _OrgChartItem(member: president.first, size: 88, fontSize: 28, isPresident: true),
                      if (others.isNotEmpty) ...[
                        Container(width: 2, height: 20, color: const Color(0xFFEDEDED)),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 16,
                          runSpacing: 16,
                          children: others.map((m) => _OrgChartItem(member: m, size: 76, fontSize: 22)).toList(),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Touche un membre pour voir sa fiche et lui écrire.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _OrgChartItem extends StatelessWidget {
  const _OrgChartItem({required this.member, required this.size, required this.fontSize, this.isPresident = false});
  final AppUser member;
  final double size;
  final double fontSize;
  final bool isPresident;

  String get _initials {
    final f = member.firstName.isNotEmpty ? member.firstName[0] : '';
    final l = member.lastName.isNotEmpty ? member.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  Color get _bgColor {
    final hash = member.uid.hashCode;
    const colors = [
      Color(0xFFCFF0D9),
      Color(0xFFE3DBFA),
      Color(0xFFFFF6A8),
      Color(0xFFFCDDE8),
      Color(0xFFD9ECFF),
      Color(0xFFFFE2CC),
      Color(0xFFEDEDED),
    ];
    return colors[hash.abs() % colors.length];
  }

  Color get _textColor {
    final hash = member.uid.hashCode;
    const colors = [
      Color(0xFF00703C),
      Color(0xFF5B3FB3),
      Color(0xFF6B5E00),
      Color(0xFFC21866),
      Color(0xFF1F5FA8),
      Color(0xFFA3480F),
      Color(0xFF333333),
    ];
    return colors[hash.abs() % colors.length];
  }

  String get _roleLabel => switch (member.role) {
        UserRole.superadmin => 'Président',
        UserRole.president => 'Président',
        UserRole.board => 'Bureau',
        UserRole.treasurer => 'Trésorier',
        null => 'Membre',
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.memberDetail, extra: member),
      child: SizedBox(
        width: isPresident ? 160 : 104,
        child: Column(
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(size * 0.3),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials,
                style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: _textColor, fontFamily: MuscFonts.text),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              member.fullName,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isPresident ? 16 : 13,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: const Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isPresident ? MuscColors.green : const Color(0xFF111111),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _roleLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isPresident ? MuscColors.green : const Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Empty state

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
              alignment: Alignment.center,
              child: const Icon(Icons.search_rounded, size: 28, color: MuscColors.yellow),
            ),
            const SizedBox(height: 12),
            Text(
              query.isNotEmpty
                  ? 'Aucun membre trouvé pour « $query »'
                  : 'Aucun membre pour le moment',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
            if (query.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                "Verifie l'orthographe ou cherche par ville ou profession.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
