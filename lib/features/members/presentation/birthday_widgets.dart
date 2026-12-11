import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/app_user.dart';

// Éléments partagés par l'accueil et la page Anniversaires (maquettes
// Accueil2 / Accueil2SansAnniv / Anniversaires, 11 déc.).

const _grey = Color(0xFFF4F4F4);
const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);

String _cap(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int birthdayKey(int month, int day) => month * 100 + day;

/// Membres dont l'anniversaire est visible, rangés par jour (mois × 100 + jour).
Map<int, List<AppUser>> birthdaysByDay(List<AppUser> members) {
  final map = <int, List<AppUser>>{};
  for (final u in members) {
    final b = u.birthDate;
    if (!u.birthDateVisible || b == null) continue;
    map.putIfAbsent(birthdayKey(b.month, b.day), () => []).add(u);
  }
  for (final list in map.values) {
    list.sort((a, b) => a.firstName.compareTo(b.firstName));
  }
  return map;
}

List<AppUser> birthdaysOn(Map<int, List<AppUser>> byDay, DateTime day) => byDay[birthdayKey(day.month, day.day)] ?? const [];

/// « Afi », « Afi et Komlan », « Afi, Komlan et Edem », « Afi, Komlan et 2 autres ».
String birthdayNames(List<AppUser> people) {
  final names = people.map((u) => u.firstName).toList();
  if (names.length == 1) return names.first;
  if (names.length == 2) return '${names[0]} et ${names[1]}';
  if (names.length == 3) return '${names[0]}, ${names[1]} et ${names[2]}';
  return '${names[0]}, ${names[1]} et ${names.length - 2} autres';
}

/// Premier jour après [from] (sur un an) où quelqu'un fête son anniversaire.
DateTime? nextBirthdayDay(Map<int, List<AppUser>> byDay, DateTime from) {
  for (var i = 1; i <= 366; i++) {
    final d = DateTime(from.year, from.month, from.day + i);
    if (byDay.containsKey(birthdayKey(d.month, d.day))) return d;
  }
  return null;
}

String initialsOf(AppUser u) =>
    '${u.firstName.isNotEmpty ? u.firstName[0] : ''}${u.lastName.isNotEmpty ? u.lastName[0] : ''}'.toUpperCase();

/// Ouvre le profil public du membre (fiche de Ma communauté).
void openMemberProfile(BuildContext context, AppUser user) => context.push(Routes.memberDetail, extra: user);

/// Photo ou initiales du membre ; un toucher ouvre son profil public.
class MemberAvatarButton extends StatelessWidget {
  const MemberAvatarButton({super.key, required this.user, this.size = 40, this.background = MuscColors.red, this.ringColor});

  final AppUser user;
  final double size;
  final Color background;
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Voir le profil de ${user.fullName}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openMemberProfile(context, user),
        child: ClubAvatar(
          photoUrl: user.photoUrl,
          initials: initialsOf(user),
          size: size,
          backgroundColor: background,
          border: ringColor == null ? null : Border.all(color: ringColor!, width: 3),
        ),
      ),
    );
  }
}

/// Mois affiché + bandeau d'une semaine (lun. → dim.) que l'on fait glisser.
/// Un toucher sur le mois ouvre un calendrier pour choisir un autre jour.
class BirthdayWeekPicker extends StatefulWidget {
  const BirthdayWeekPicker({super.key, required this.selected, required this.byDay, required this.onSelected});

  final DateTime selected;
  final Map<int, List<AppUser>> byDay;
  final ValueChanged<DateTime> onSelected;

  @override
  State<BirthdayWeekPicker> createState() => _BirthdayWeekPickerState();
}

class _BirthdayWeekPickerState extends State<BirthdayWeekPicker> {
  static const _origin = 520; // ~10 ans de semaines de part et d'autre

  late final DateTime _baseMonday;
  late int _page;
  late final PageController _pages;

  static DateTime _mondayOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));

  @override
  void initState() {
    super.initState();
    _baseMonday = _mondayOf(dateOnly(DateTime.now()));
    _page = _pageFor(widget.selected);
    _pages = PageController(initialPage: _page);
  }

  @override
  void didUpdateWidget(BirthdayWeekPicker old) {
    super.didUpdateWidget(old);
    final target = _pageFor(widget.selected);
    if (target != _page && _pages.hasClients) {
      _pages.animateToPage(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  DateTime _mondayForPage(int page) => DateTime(_baseMonday.year, _baseMonday.month, _baseMonday.day + 7 * (page - _origin));

  int _pageFor(DateTime d) => _origin + (_mondayOf(d).difference(_baseMonday).inHours / (24 * 7)).round();

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.selected,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: 'Choisir un jour',
    );
    if (picked != null && mounted) widget.onSelected(dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final visibleMonday = _mondayForPage(_page);
    final monthLabel = _cap(DateFormat('MMMM y', 'fr_FR').format(visibleMonday.add(const Duration(days: 3))));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            label: 'Changer de jour, $monthLabel',
            excludeSemantics: true,
            child: InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      monthLabel,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: _ink),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          // Marge haut et bas : les jours respirent et l'ombre du jour
          // choisi n'est pas coupée.
          height: 128,
          child: PageView.builder(
            controller: _pages,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, page) {
              final monday = _mondayForPage(page);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Builder(
                        builder: (context) {
                          final date = DateTime(monday.year, monday.month, monday.day + i);
                          return _DayCell(
                            date: date,
                            selected: date == widget.selected,
                            today: date == today,
                            hasBirthday: widget.byDay.containsKey(birthdayKey(date.month, date.day)),
                            onTap: () => widget.onSelected(date),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.date, required this.selected, required this.today, required this.hasBirthday, required this.onTap});

  final DateTime date;
  final bool selected;
  final bool today;
  final bool hasBirthday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final weekday = _cap(DateFormat('E', 'fr_FR').format(date).replaceAll('.', ''));
    final size = selected ? 56.0 : 46.0;
    final label = DateFormat('EEEE d MMMM', 'fr_FR').format(date);

    return Semantics(
      button: true,
      selected: selected,
      label: '$label${hasBirthday ? ', anniversaire' : ''}${today ? ", aujourd'hui" : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                weekday,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected || today ? FontWeight.w700 : FontWeight.w400,
                  color: selected || today ? _ink : _muted,
                  fontFamily: MuscFonts.text,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? MuscColors.red : Colors.white,
                  border: !selected && today ? Border.all(color: MuscColors.red, width: 2) : null,
                  boxShadow: [
                    BoxShadow(
                      color: selected ? MuscColors.red.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.08),
                      blurRadius: selected ? 16 : 8,
                      offset: Offset(0, selected ? 6 : 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : _ink,
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasBirthday ? (selected ? MuscColors.yellow : MuscColors.red) : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Encart du jour choisi : qui fête son anniversaire, ou le prochain.
/// Les photos ouvrent le profil public ; le reste de l'encart lance [onTap].
class BirthdayDayCard extends StatelessWidget {
  const BirthdayDayCard({super.key, required this.day, required this.byDay, this.onTap});

  final DateTime day;
  final Map<int, List<AppUser>> byDay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final people = birthdaysOn(byDay, day);
    final isToday = day == dateOnly(DateTime.now());
    final String title;
    final String subtitle;
    if (people.isNotEmpty) {
      final when = isToday ? "aujourd'hui" : 'le ${DateFormat('EEEE d MMMM', 'fr_FR').format(day)}';
      title = birthdayNames(people);
      subtitle = '${people.length == 1 ? 'fête son anniversaire' : 'fêtent leur anniversaire'} $when';
    } else {
      final next = nextBirthdayDay(byDay, day);
      title = isToday ? "Pas d'anniversaire aujourd'hui" : "Pas d'anniversaire ce jour-là";
      subtitle = next == null
          ? "Aucun membre n'a encore partagé sa date d'anniversaire."
          : 'Prochain : ${birthdayNames(birthdaysOn(byDay, next))}, ${DateFormat('EEEE d MMM', 'fr_FR').format(next)}';
    }
    final shown = people.take(3).toList();

    return Material(
      color: _grey,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (shown.isEmpty)
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                  alignment: Alignment.center,
                  child: const Icon(Icons.cake_outlined, size: 20, color: _muted),
                )
              else
                SizedBox(
                  width: 40.0 + 30.0 * (shown.length - 1),
                  height: 40,
                  child: Stack(
                    children: [
                      for (var i = 0; i < shown.length; i++)
                        Positioned(
                          left: 30.0 * i,
                          child: MemberAvatarButton(
                            user: shown[i],
                            background: i.isEven ? MuscColors.red : MuscColors.green,
                            ringColor: _grey,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
              if (shown.isNotEmpty) ...[
                const SizedBox(width: 12),
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.yellow),
                  alignment: Alignment.center,
                  child: const Icon(Icons.cake_outlined, size: 20, color: Colors.black),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
