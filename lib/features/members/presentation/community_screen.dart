import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/app_user.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key, this.initialTab = 0});

  /// Onglet ouvert à l'arrivée (3 = Adhésions, depuis la tuile de l'accueil).
  final int initialTab;

  /// Valeur du paramètre `?onglet=` qui ouvre l'onglet Adhésions.
  static const adhesionsTab = 'adhesions';

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  late int _tab = widget.initialTab;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _isBureau {
    final user = ref.watch(currentUserProvider).value;
    return user != null &&
        (user.role == UserRole.board ||
            user.role == UserRole.treasurer ||
            user.role == UserRole.president ||
            user.role == UserRole.superadmin);
  }

  bool get _isAdmin {
    final user = ref.watch(currentUserProvider).value;
    return user != null &&
        (user.role == UserRole.president || user.role == UserRole.superadmin);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).value;
    final isBureau = _isBureau;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isBureau),
              const SizedBox(height: 16),
              _buildTabs(isBureau),
              const SizedBox(height: 16),
              if (_tab != 1 && _tab != 3) _buildSearchBar(),
              if (_tab != 1 && _tab != 3) const SizedBox(height: 16),
              Expanded(child: _buildBody(currentUser, isBureau)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isBureau) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 48),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              'Ma communauté',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
          if (isBureau) ...[
            const SizedBox(width: 8),
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield_rounded, size: 14, color: MuscColors.yellow),
                  SizedBox(width: 6),
                  Text(
                    'Bureau',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabs(bool isBureau) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: StreamBuilder<List<AppUser>>(
        stream: ref.watch(userRepositoryProvider).watchAllMembers(),
        builder: (context, snapshot) {
          final tabLabels = isBureau
              ? ['Tous', 'Bureau', 'Ma ville', null]
              : ['Tous', 'Bureau', 'Ma ville'];

          return Container(
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F3),
              borderRadius: BorderRadius.circular(26),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                for (int i = 0; i < tabLabels.length; i++)
                  Expanded(
                    child: tabLabels[i] == null
                        ? _pendingTabBuilder()
                        : _tabPill(i, tabLabels[i]!),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _tabPill(int index, String label, {int pending = 0}) {
    final active = _tab == index;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: Container(
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          boxShadow: active
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 2))]
              : null,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active ? const Color(0xFF111111) : const Color(0xFF6B7280),
                fontFamily: MuscFonts.text,
              ),
            ),
            if (pending > 0) ...[
              const SizedBox(width: 4),
              Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: MuscColors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$pending',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pendingTabBuilder() {
    return StreamBuilder<List<AppUser>>(
      stream: ref.watch(membershipRepositoryProvider).watchPendingRequests(),
      builder: (_, snapshot) => _tabPill(3, 'Adhésions', pending: snapshot.data?.length ?? 0),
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

  Widget _buildBody(AppUser? currentUser, bool isBureau) {
    if (_tab == 1) return _BureauOrgChart(ref: ref);
    if (_tab == 3 && isBureau) return _PendingRequestsTab(ref: ref);

    return _MemberList(
      ref: ref,
      tab: _tab,
      query: _search.text,
      currentCity: currentUser?.city,
      isAdmin: _isAdmin,
      currentUserUid: currentUser?.uid,
    );
  }
}

// ─────────────────────────────────────────────────────────────── Member list

class _MemberList extends StatelessWidget {
  const _MemberList({required this.ref, required this.tab, required this.query, this.currentCity, this.isAdmin = false, this.currentUserUid});
  final WidgetRef ref;
  final int tab;
  final String query;
  final String? currentCity;
  final bool isAdmin;
  final String? currentUserUid;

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

        if (members.isEmpty) return _EmptyState(query: query);

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
          itemCount: members.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _MemberCard(member: members[i], isAdmin: isAdmin, currentUserUid: currentUserUid, widgetRef: ref, allMembers: members),
          ),
        );
      },
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, this.isAdmin = false, this.currentUserUid, this.widgetRef, this.allMembers = const []});
  final AppUser member;
  final bool isAdmin;
  final String? currentUserUid;
  final WidgetRef? widgetRef;
  final List<AppUser> allMembers;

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
        UserRole.superadmin => 'Présidente',
        UserRole.president => 'Président',
        UserRole.board => 'Bureau',
        UserRole.treasurer => 'Trésorier',
        null => null,
      };

  Color _roleChipBg() {
    if (member.role == UserRole.superadmin || member.role == UserRole.president) {
      return MuscColors.green;
    }
    return MuscColors.yellow;
  }

  Color _roleChipText() {
    if (member.role == UserRole.superadmin || member.role == UserRole.president) {
      return Colors.white;
    }
    return Colors.black;
  }

  void _showRoleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RoleChangerSheet(member: member, ref: widgetRef!, allMembers: allMembers),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showDots = isAdmin && widgetRef != null && member.uid != currentUserUid;

    Widget memberInfoRow = Row(
      children: [
        ClubAvatar(photoUrl: member.photoUrl, initials: _initials, size: 52, backgroundColor: _avatarColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
              if (member.profession != null && member.professionVisible) ...[
                const SizedBox(height: 2),
                Text(member.profession!, style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
              ],
            ],
          ),
        ),
        if (_roleLabel != null) ...[
          const SizedBox(width: 8),
          Container(
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: _roleChipBg(), borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: Text(_roleLabel!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _roleChipText(), fontFamily: MuscFonts.text)),
          ),
        ],
      ],
    );

    Widget bottomRow = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.city, style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
              const SizedBox(height: 2),
              const Text('Ville', style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.memberSince != null ? '${member.memberSince!.year}' : '—',
                style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 2),
              const Text('Membre depuis', style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
            ],
          ),
        ),
        if (member.whatsappNumber != null && member.whatsappVisible)
          GestureDetector(
            onTap: () {
              final cleaned = member.whatsappNumber!.replaceAll(RegExp(r'[^\d+]'), '');
              launchUrl(Uri.parse('https://wa.me/$cleaned'));
            },
            child: Container(
              width: 48, height: 48,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.green),
              alignment: Alignment.center,
              child: const Icon(Icons.chat_rounded, size: 20, color: Colors.white),
            ),
          )
        else
          const Text('Pas de WhatsApp', style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
      ],
    );

    final card = Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(28)),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => context.push(Routes.memberDetail, extra: member),
                  child: memberInfoRow,
                ),
              ),
              if (showDots) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _showRoleSheet(context),
                  child: Container(
                    width: 48, height: 48,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                    alignment: Alignment.center,
                    child: const Text('⋯', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.black.withValues(alpha: 0.06)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => context.push(Routes.memberDetail, extra: member),
            child: bottomRow,
          ),
        ],
      ),
    );

    if (showDots) return card;
    return GestureDetector(
      onTap: () => context.push(Routes.memberDetail, extra: member),
      child: card,
    );
  }
}

// ─────────────────────────────────────────────── Role changer bottom sheet

class _RoleChangerSheet extends StatefulWidget {
  const _RoleChangerSheet({required this.member, required this.ref, required this.allMembers});
  final AppUser member;
  final WidgetRef ref;
  final List<AppUser> allMembers;

  @override
  State<_RoleChangerSheet> createState() => _RoleChangerSheetState();
}

class _RoleChangerSheetState extends State<_RoleChangerSheet> {
  UserRole? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.member.role;
  }

  String _roleLabel(UserRole? role) => switch (role) {
    null => 'Membre',
    UserRole.treasurer => 'Trésorier',
    UserRole.board => 'Bureau',
    UserRole.president => 'Président',
    UserRole.superadmin => 'Présidente',
  };

  String _roleDesc(UserRole? role) => switch (role) {
    null => "Accès à toute l'app",
    UserRole.treasurer => 'Enregistre les cotisations et les dons',
    UserRole.board => 'Crée les événements, valide les demandes',
    UserRole.president => "Comme le bureau, plus les rôles et l'annulation",
    UserRole.superadmin => '',
  };

  Future<void> _confirm() async {
    if (_selected == UserRole.president) {
      final currentPresident = widget.allMembers
          .where((m) => m.role == UserRole.president)
          .firstOrNull;
      if (!mounted) return;
      Navigator.pop(context);
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _RoleConfirmSheet(
          member: widget.member,
          currentPresidentName: currentPresident?.fullName,
          ref: widget.ref,
        ),
      );
      return;
    }
    Navigator.pop(context);
    try {
      await widget.ref.read(membershipRepositoryProvider).setRole(widget.member.uid, _selected);
      if (!mounted) return;
      _showSnack("${widget.member.firstName} est maintenant ${_roleLabel(_selected).toLowerCase()} ✓", success: true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString());
    }
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: MuscFonts.text)),
      backgroundColor: success ? MuscColors.green : MuscColors.redDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  String get _initials {
    final f = widget.member.firstName.isNotEmpty ? widget.member.firstName[0] : '';
    final l = widget.member.lastName.isNotEmpty ? widget.member.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  Color get _avatarColor {
    final hash = widget.member.uid.hashCode;
    const colors = [
      Color(0xFFC4161C), Color(0xFF6D4CC2), Color(0xFF555555),
      Color(0xFF00703C), Color(0xFF1F5FA8), Color(0xFFA3480F),
    ];
    return colors[hash.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final roles = [null, UserRole.treasurer, UserRole.board, UserRole.president];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(
            width: 44, height: 5,
            decoration: BoxDecoration(color: const Color(0xFFD6D6D6), borderRadius: BorderRadius.circular(3)),
          )),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: _avatarColor, borderRadius: BorderRadius.circular(24)),
                alignment: Alignment.center,
                child: Text(_initials, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Rôle de ${widget.member.fullName}",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
                    const Text('Un seul rôle par personne',
                        style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...roles.map((role) {
            final selected = _selected == role;
            return GestureDetector(
              onTap: () => setState(() => _selected = role),
              child: Container(
                color: Colors.transparent,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_roleLabel(role), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
                                Text(_roleDesc(role), style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                              ],
                            ),
                          ),
                          Container(
                            width: 26, height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? Colors.black : const Color(0xFFBDBDBD),
                                width: selected ? 8 : 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _confirm,
            child: Container(
              width: double.infinity, height: 56,
              decoration: BoxDecoration(color: MuscColors.yellow, borderRadius: BorderRadius.circular(28)),
              alignment: Alignment.center,
              child: Text(
                'Confirmer : ${_roleLabel(_selected)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "${widget.member.firstName} sera prévenu(e) par une notification.",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────── Role confirm (president) sheet

class _RoleConfirmSheet extends StatefulWidget {
  const _RoleConfirmSheet({required this.member, this.currentPresidentName, required this.ref});
  final AppUser member;
  final String? currentPresidentName;
  final WidgetRef ref;

  @override
  State<_RoleConfirmSheet> createState() => _RoleConfirmSheetState();
}

class _RoleConfirmSheetState extends State<_RoleConfirmSheet> {
  bool _loading = false;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      await widget.ref.read(membershipRepositoryProvider).setRole(widget.member.uid, UserRole.president);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("${widget.member.firstName} est maintenant président(e) ✓",
            style: const TextStyle(fontFamily: MuscFonts.text)),
        backgroundColor: MuscColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString(), style: const TextStyle(fontFamily: MuscFonts.text)),
        backgroundColor: MuscColors.redDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(
            width: 44, height: 5,
            decoration: BoxDecoration(color: const Color(0xFFD6D6D6), borderRadius: BorderRadius.circular(3)),
          )),
          const SizedBox(height: 20),
          Container(
            width: 64, height: 64,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFE3E4)),
            alignment: Alignment.center,
            child: const Icon(Icons.warning_rounded, size: 30, color: MuscColors.red),
          ),
          const SizedBox(height: 16),
          Text(
            'Nommer ${widget.member.fullName} président ?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 12),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(fontSize: 16, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
              children: [
                const TextSpan(text: 'Il pourra changer les rôles et annuler des événements. '),
                if (widget.currentPresidentName != null) ...[
                  TextSpan(
                    text: '${widget.currentPresidentName} redeviendra membre du bureau',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                  ),
                  const TextSpan(text: ", car le club n'a qu'un président."),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _loading ? null : _confirm,
            child: Container(
              width: double.infinity, height: 56,
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(28)),
              alignment: Alignment.center,
              child: _loading
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Oui, nommer président', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 48,
              alignment: Alignment.center,
              child: const Text('Annuler',
                  style: TextStyle(fontSize: 16, decoration: TextDecoration.underline, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(18)),
            child: const Text(
              "Le super admin n'est pas un rôle qu'on donne : il est fixé à l'installation de l'app et n'apparaît pas dans la liste.",
              style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────── Bureau chart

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
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: const Color(0xFFFAFAFA),
                ),
                child: Column(
                  children: [
                    if (president.isNotEmpty) ...[
                      _OrgChartItem(member: president.first, size: 88, fontSize: 28, isPresident: true),
                      if (others.isNotEmpty) ...[
                        Container(width: 2, height: 20, color: const Color(0xFFEDEDED)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: others.take(3).map((m) => _OrgChartItem(member: m, size: 76, fontSize: 20)).toList(),
                        ),
                        if (others.length > 3) ...[
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: others.skip(3).map((m) => _OrgChartItem(member: m, size: 76, fontSize: 20)).toList(),
                          ),
                        ],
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
      Color(0xFFCFF0D9), Color(0xFFE3DBFA), Color(0xFFFFF6A8),
      Color(0xFFFCDDE8), Color(0xFFD9ECFF), Color(0xFFFFE2CC), Color(0xFFEDEDED),
    ];
    return colors[hash.abs() % colors.length];
  }

  Color get _textColor {
    final hash = member.uid.hashCode;
    const colors = [
      Color(0xFF00703C), Color(0xFF5B3FB3), Color(0xFF6B5E00),
      Color(0xFFC21866), Color(0xFF1F5FA8), Color(0xFFA3480F), Color(0xFF333333),
    ];
    return colors[hash.abs() % colors.length];
  }

  String get _roleLabel => switch (member.role) {
        UserRole.superadmin => 'Présidente',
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

// ─────────────────────────────────────────────────── Pending requests (tab 3)

class _PendingRequestsTab extends StatefulWidget {
  const _PendingRequestsTab({required this.ref});
  final WidgetRef ref;

  @override
  State<_PendingRequestsTab> createState() => _PendingRequestsTabState();
}

class _PendingRequestsTabState extends State<_PendingRequestsTab> {
  final Set<String> _loading = {};

  Future<void> _approve(AppUser user) async {
    setState(() => _loading.add(user.uid));
    try {
      final number = await widget.ref.read(membershipRepositoryProvider).approve(user.uid);
      if (!mounted) return;
      _showSnack('${user.firstName} est maintenant membre${number != null ? ' · $number' : ''} ✓', success: true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _loading.remove(user.uid));
    }
  }

  Future<void> _refuse(AppUser user) async {
    final reason = await _askReason(user);
    if (reason == null || !mounted) return;
    setState(() => _loading.add(user.uid));
    try {
      await widget.ref.read(membershipRepositoryProvider).refuse(user.uid, reason: reason);
      if (!mounted) return;
      _showSnack('Demande de ${user.firstName} refusée.', success: false);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _loading.remove(user.uid));
    }
  }

  Future<String?> _askReason(AppUser user) async {
    String reason = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Refuser ${user.firstName} ${user.lastName}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Indiquez un motif (obligatoire). Le demandeur le recevra.',
              style: TextStyle(fontSize: 14, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
          const SizedBox(height: 12),
          TextField(
            autofocus: true,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Ex : informations incomplètes…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            style: const TextStyle(fontSize: 14, fontFamily: MuscFonts.text),
            onChanged: (v) => reason = v.trim(),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              if (reason.isEmpty) return;
              Navigator.pop(ctx, reason);
            },
            child: const Text('Refuser', style: TextStyle(color: Color(0xFFC4161C))),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: MuscFonts.text)),
      backgroundColor: success ? MuscColors.green : MuscColors.redDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: widget.ref.watch(membershipRepositoryProvider).watchPendingRequests(),
      builder: (context, snapshot) {
        final requests = snapshot.data ?? [];

        if (requests.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF0F0F0)),
                    alignment: Alignment.center,
                    child: const Icon(Icons.how_to_reg_outlined, size: 36, color: Color(0xFFAAAAAA)),
                  ),
                  const SizedBox(height: 20),
                  const Text('Aucune demande en attente',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
                  const SizedBox(height: 8),
                  const Text('Toutes les demandes ont été traitées.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF888888), fontFamily: MuscFonts.text)),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                  children: [
                    TextSpan(
                      text: '${requests.length} demande${requests.length > 1 ? 's' : ''} d\'adhésion',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: " attendent une réponse. Le bureau, la présidente et le super admin peuvent répondre."),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                itemCount: requests.length,
                itemBuilder: (context, i) {
                  final user = requests[i];
                  final isLoading = _loading.contains(user.uid);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _ApplicationCard(
                      user: user,
                      isLoading: isLoading,
                      onApprove: () => _approve(user),
                      onRefuse: () => _refuse(user),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.user, required this.isLoading, required this.onApprove, required this.onRefuse});
  final AppUser user;
  final bool isLoading;
  final VoidCallback onApprove;
  final VoidCallback onRefuse;

  String get _initials {
    final f = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final l = user.lastName.isNotEmpty ? user.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  Color get _avatarColor {
    final hash = user.uid.hashCode;
    const colors = [
      Color(0xFF1F5FA8), Color(0xFFA3480F), Color(0xFF555555),
      Color(0xFF00703C), Color(0xFFC4161C), Color(0xFF6D4CC2),
    ];
    return colors[hash.abs() % colors.length];
  }

  String get _timeAgo {
    final req = user.membershipRequest;
    if (req == null) return '';
    final diff = DateTime.now().difference(req.requestedAt);
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    if (diff.inDays == 1) return 'Hier';
    return 'Il y a ${diff.inDays} jours';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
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
                      user.fullName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [if (user.profession != null) user.profession!, user.city].join(', '),
                      style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
              Text(_timeAgo, style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
            ],
          ),
          const SizedBox(height: 14),
          if (isLoading)
            const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)))
          else
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onApprove,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: MuscColors.yellow,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Valider', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: onRefuse,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFCFCFCF), width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Refuser', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────── Empty state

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
                "Vérifie l'orthographe ou cherche par ville ou profession.",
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
