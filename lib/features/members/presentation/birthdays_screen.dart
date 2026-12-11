import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/app_user.dart';
import 'birthday_widgets.dart';

final _birthdayMembersProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).watchAllMembers(),
);

const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);

String _cap(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Page « Anniversaires » (maquette Anniversaires) : même sélecteur de semaine
/// que l'accueil, puis le jour choisi, la suite du mois et les mois suivants.
class BirthdaysScreen extends ConsumerStatefulWidget {
  const BirthdaysScreen({super.key});

  @override
  ConsumerState<BirthdaysScreen> createState() => _BirthdaysScreenState();
}

class _BirthdaysScreenState extends ConsumerState<BirthdaysScreen> {
  DateTime _selected = dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_birthdayMembersProvider);
    final members = async.value ?? const <AppUser>[];
    final byDay = birthdaysByDay(members);
    final media = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, media.top + 12, 24, media.bottom + 32),
        children: [
          Row(
            children: [
              IconButton.filled(
                tooltip: 'Retour',
                onPressed: () => context.pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 12),
              const Text(
                'Anniversaires',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BirthdayWeekPicker(
            selected: _selected,
            byDay: byDay,
            onSelected: (day) => setState(() => _selected = day),
          ),
          const SizedBox(height: 24),
          if (async.isLoading && members.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Center(child: CircularProgressIndicator(color: MuscColors.red)),
            )
          else if (async.hasError && members.isEmpty)
            const _Message('Les anniversaires ne sont pas disponibles pour le moment.')
          else if (byDay.isEmpty)
            const _Message("Aucun membre n'a encore rendu sa date d'anniversaire visible.")
          else
            ..._sections(byDay),
          const SizedBox(height: 24),
          const Text(
            "Seuls les membres qui montrent leur date d'anniversaire apparaissent ici. L'année de naissance n'est jamais affichée.",
            style: TextStyle(fontSize: 13, height: 1.5, color: _muted, fontFamily: MuscFonts.text),
          ),
        ],
      ),
    );
  }

  /// Jour choisi, suite du mois, puis les 11 mois suivants.
  List<Widget> _sections(Map<int, List<AppUser>> byDay) {
    final today = dateOnly(DateTime.now());
    final isToday = _selected == today;
    final widgets = <Widget>[];

    void section(String title, List<(DateTime, AppUser)> rows, {bool highlight = false}) {
      if (rows.isEmpty) return;
      widgets
        ..add(_SectionTitle(title))
        ..add(const SizedBox(height: 12));
      for (final (day, user) in rows) {
        widgets
          ..add(_BirthdayRow(user: user, day: day, highlight: highlight))
          ..add(const SizedBox(height: 8));
      }
      widgets.add(const SizedBox(height: 16));
    }

    // Jour choisi.
    final dayRows = [for (final u in birthdaysOn(byDay, _selected)) (_selected, u)];
    if (dayRows.isEmpty) {
      widgets
        ..add(BirthdayDayCard(day: _selected, byDay: byDay))
        ..add(const SizedBox(height: 24));
    } else {
      section(isToday ? "Aujourd'hui" : _cap(DateFormat('EEEE d MMMM', 'fr_FR').format(_selected)), dayRows,
          highlight: isToday);
    }

    // Reste du mois du jour choisi.
    final lastDay = DateUtils.getDaysInMonth(_selected.year, _selected.month);
    final restOfMonth = <(DateTime, AppUser)>[
      for (var d = _selected.day + 1; d <= lastDay; d++)
        for (final u in birthdaysOn(byDay, DateTime(_selected.year, _selected.month, d)))
          (DateTime(_selected.year, _selected.month, d), u),
    ];
    section('Plus tard ce mois', restOfMonth);

    // Mois suivants.
    for (var m = 1; m <= 11; m++) {
      final month = DateTime(_selected.year, _selected.month + m);
      final days = DateUtils.getDaysInMonth(month.year, month.month);
      final rows = <(DateTime, AppUser)>[
        for (var d = 1; d <= days; d++)
          for (final u in birthdaysOn(byDay, DateTime(month.year, month.month, d)))
            (DateTime(month.year, month.month, d), u),
      ];
      section(_cap(DateFormat('MMMM y', 'fr_FR').format(month)), rows);
    }

    // Début du mois du jour choisi (avant ce jour), pour ne perdre personne.
    final earlier = <(DateTime, AppUser)>[
      for (var d = 1; d < _selected.day; d++)
        for (final u in birthdaysOn(byDay, DateTime(_selected.year + 1, _selected.month, d)))
          (DateTime(_selected.year + 1, _selected.month, d), u),
    ];
    section(_cap(DateFormat('MMMM y', 'fr_FR').format(DateTime(_selected.year + 1, _selected.month))), earlier);

    return widgets;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
        ),
      );
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4, color: _muted, fontFamily: MuscFonts.text)),
      );
}

class _BirthdayRow extends StatelessWidget {
  const _BirthdayRow({required this.user, required this.day, this.highlight = false});
  final AppUser user;
  final DateTime day;
  final bool highlight;

  Color get _avatarColor {
    const colors = [
      Color(0xFFC4161C), Color(0xFF6D4CC2), Color(0xFF555555),
      Color(0xFF00703C), Color(0xFF1F5FA8), Color(0xFFA3480F),
    ];
    return colors[user.uid.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final canWish = highlight && user.whatsappNumber != null && user.whatsappVisible;
    return Material(
      color: highlight ? const Color(0xFFFFF8C2) : const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openMemberProfile(context, user),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MemberAvatarButton(user: user, size: 48, background: _avatarColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                        ),
                        if (user.city.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(user.city, style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    highlight ? "Aujourd'hui" : DateFormat('EEE d', 'fr_FR').format(day),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: highlight ? MuscColors.redDark : _muted,
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ),
              if (canWish) ...[
                const SizedBox(height: 12),
                Material(
                  color: Colors.black,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () {
                      final number = user.whatsappNumber!.replaceAll(RegExp(r'[^\d]'), '');
                      final text = Uri.encodeComponent('Joyeux anniversaire ${user.firstName} ! 🎂 MUSC TOGO');
                      launchUrl(Uri.parse('https://wa.me/$number?text=$text'), mode: LaunchMode.externalApplication);
                    },
                    child: const SizedBox(
                      height: 48,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.cake_outlined, size: 20, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'Souhaiter bon anniversaire',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
