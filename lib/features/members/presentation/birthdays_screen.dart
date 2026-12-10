import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/app_user.dart';

class BirthdaysScreen extends ConsumerWidget {
  const BirthdaysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.black),
            alignment: Alignment.center,
            child: const Icon(Icons.arrow_back_rounded, size: 18, color: Colors.white),
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Anniversaires',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
        ),
        centerTitle: false,
      ),
      body: StreamBuilder<List<AppUser>>(
        stream: ref.watch(userRepositoryProvider).watchAllMembers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: MuscColors.yellow));
          }

          final all = snapshot.data ?? [];
          // Membres avec date visible uniquement
          final withBirthday = all.where((m) => m.birthDate != null && m.birthDateVisible).toList();

          if (withBirthday.isEmpty) {
            return const _EmptyState();
          }

          final today = DateTime.now();

          // Trier : d'abord par mois (Ã  partir du mois actuel), puis par jour
          withBirthday.sort((a, b) {
            final am = ((a.birthDate!.month - today.month + 12) % 12) * 100 + a.birthDate!.day;
            final bm = ((b.birthDate!.month - today.month + 12) % 12) * 100 + b.birthDate!.day;
            return am.compareTo(bm);
          });

          // Grouper par mois
          final Map<int, List<AppUser>> byMonth = {};
          for (final m in withBirthday) {
            final month = m.birthDate!.month;
            byMonth.putIfAbsent(month, () => []).add(m);
          }

          // Mois dans l'ordre Ã  partir du mois actuel
          final months = byMonth.keys.toList()
            ..sort((a, b) => ((a - today.month + 12) % 12).compareTo((b - today.month + 12) % 12));

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
            itemCount: months.length,
            itemBuilder: (context, i) {
              final month = months[i];
              final members = byMonth[month]!;
              return _MonthSection(month: month, members: members, today: today);
            },
          );
        },
      ),
    );
  }
}

class _MonthSection extends StatelessWidget {
  const _MonthSection({required this.month, required this.members, required this.today});
  final int month;
  final List<AppUser> members;
  final DateTime today;

  static const _months = [
    'Janvier', 'FÃ©vrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'AoÃ»t', 'Septembre', 'Octobre', 'Novembre', 'DÃ©cembre',
  ];

  bool _isToday(DateTime? d) =>
      d != null && d.day == today.day && d.month == today.month;

  @override
  Widget build(BuildContext context) {
    final isCurrentMonth = month == today.month;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Row(
            children: [
              Text(
                _months[month - 1],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isCurrentMonth ? MuscColors.red : const Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
              if (isCurrentMonth) ...[
                const SizedBox(width: 8),
                Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: MuscColors.red,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'ce mois-ci',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                  ),
                ),
              ],
            ],
          ),
        ),
        ...members.map((m) => _BirthdayTile(member: m, isToday: _isToday(m.birthDate))),
      ],
    );
  }
}

class _BirthdayTile extends StatelessWidget {
  const _BirthdayTile({required this.member, required this.isToday});
  final AppUser member;
  final bool isToday;

  String get _initials {
    final f = member.firstName.isNotEmpty ? member.firstName[0] : '';
    final l = member.lastName.isNotEmpty ? member.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  Color get _avatarColor {
    final hash = member.uid.hashCode;
    const colors = [
      Color(0xFFC4161C), Color(0xFF6D4CC2), Color(0xFF555555),
      Color(0xFF00703C), Color(0xFF1F5FA8), Color(0xFFA3480F),
    ];
    return colors[hash.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isToday ? const Color(0xFFFFF8E1) : const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(20),
        border: isToday ? Border.all(color: MuscColors.yellow, width: 2) : null,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _avatarColor,
              image: member.photoUrl != null
                  ? DecorationImage(image: NetworkImage(member.photoUrl!), fit: BoxFit.cover)
                  : null,
            ),
            alignment: Alignment.center,
            child: member.photoUrl == null
                ? Text(_initials, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text))
                : null,
          ),
          const SizedBox(width: 14),
          // Nom + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 2),
                Text(
                  '${member.birthDate!.day} ${_monthShort(member.birthDate!.month)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: isToday ? MuscColors.red : const Color(0xFF888888),
                    fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ],
            ),
          ),
          // Badge anniversaire aujourd'hui
          if (isToday)
            const Text('ðŸŽ‚', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }

  static String _monthShort(int m) => const [
    'jan', 'fÃ©v', 'mar', 'avr', 'mai', 'jun',
    'jul', 'aoÃ»', 'sep', 'oct', 'nov', 'dÃ©c',
  ][m - 1];
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ðŸŽ‚', style: TextStyle(fontSize: 48)),
            SizedBox(height: 16),
            Text(
              'Aucun anniversaire visible',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
            SizedBox(height: 8),
            Text(
              'Les membres peuvent rendre leur date d\'anniversaire visible dans leur profil.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF888888), fontFamily: MuscFonts.text),
            ),
          ],
        ),
      ),
    );
  }
}
