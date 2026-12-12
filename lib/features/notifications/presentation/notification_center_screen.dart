import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../events/presentation/event_ui.dart';
import '../domain/app_notification.dart';

const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);
const _redText = Color(0xFF9B1117);

/// Notifications de la personne connectée, les plus récentes d'abord.
final notificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchNotifications();
});

/// Nombre de notifications non lues (point rouge sur la cloche).
final unreadNotificationsProvider = Provider.autoDispose<int>(
  (ref) => ref.watch(notificationsProvider).value?.where((n) => !n.read).length ?? 0,
);

String notificationEmoji(NotificationKind kind) => switch (kind) {
  NotificationKind.annonce => '📣',
  NotificationKind.anniversaire => '🎂',
  NotificationKind.match => '⚽',
  NotificationKind.recu => '✅',
  NotificationKind.evenement => '📅',
  NotificationKind.collecte => '💛',
  NotificationKind.cotisation => '💳',
  NotificationKind.compte => '👤',
};

/// Fond du cercle d'icône selon le type (consignes du 12 déc.).
Color _iconBackground(NotificationKind kind) => switch (kind) {
  NotificationKind.cotisation || NotificationKind.compte => const Color(0xFFFDECEC),
  NotificationKind.annonce || NotificationKind.collecte => const Color(0xFFFFF8C2),
  NotificationKind.match || NotificationKind.recu || NotificationKind.evenement => const Color(0xFFE3F3EA),
  NotificationKind.anniversaire => const Color(0xFFF4F4F4),
};

/// Importantes : cotisations, adhésion / compte, annulations d'événement.
bool _isImportant(AppNotification n) =>
    n.kind == NotificationKind.cotisation ||
    n.kind == NotificationKind.compte ||
    (n.kind == NotificationKind.evenement && n.title.toLowerCase().contains('annulé'));

/// Identifiant d'événement contenu dans le lien `/evenements/<id>`.
String? _eventIdOf(AppNotification n) {
  final match = RegExp(r'^/evenements/([0-9a-f-]{36})$').firstMatch(n.link ?? '');
  return match?.group(1);
}

enum _Filter { all, important, events }

/// Centre de notifications (maquettes Notifications et NotifRecues, validées
/// le 12 déc.) : cartes avec bouton d'action, filtres, groupes par date.
class NotificationCenterScreen extends ConsumerStatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  ConsumerState<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends ConsumerState<NotificationCenterScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(notificationsProvider);
    final all = async.value ?? const <AppNotification>[];
    final unread = all.where((n) => !n.read).length;
    final items = switch (_filter) {
      _Filter.all => all,
      _Filter.important => all.where(_isImportant).toList(),
      _Filter.events =>
        all
            .where((n) => n.kind == NotificationKind.evenement || n.kind == NotificationKind.match || n.kind == NotificationKind.collecte)
            .toList(),
    };

    return Scaffold(
      backgroundColor: Colors.white,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Color(0xFFFFF6F0)]),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 16, 8),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Retour',
                      excludeSemantics: true,
                      child: Material(
                        color: Colors.black,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.canPop() ? context.pop() : context.go(Routes.home),
                          child: const SizedBox.square(dimension: 48, child: Icon(Icons.chevron_left_rounded, color: Colors.white)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: const Text(
                          'Notifications',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                        ),
                      ),
                    ),
                    if (unread > 0)
                      TextButton(
                        onPressed: () => ref.read(notificationRepositoryProvider).markAllRead().catchError((_) {}),
                        style: TextButton.styleFrom(foregroundColor: _ink, minimumSize: const Size(48, 48)),
                        child: const Text(
                          'Tout marquer lu',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  children: [
                    _FilterChip(
                      label: 'Toutes',
                      count: unread,
                      selected: _filter == _Filter.all,
                      onTap: () => setState(() => _filter = _Filter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Importantes',
                      selected: _filter == _Filter.important,
                      onTap: () => setState(() => _filter = _Filter.important),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Événements',
                      selected: _filter == _Filter.events,
                      onTap: () => setState(() => _filter = _Filter.events),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: async.isLoading && all.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: MuscColors.red))
                    : items.isEmpty
                    ? _Empty(offline: async.hasError, filtered: _filter != _Filter.all)
                    : _NotificationList(items: items),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.count = 0});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: count > 0 ? '$label, $count non lues' : label,
    excludeSemantics: true,
    child: Material(
      color: selected ? Colors.black : Colors.white,
      shape: StadiumBorder(side: BorderSide(color: selected ? Colors.black : const Color(0xFFE5E5E5))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? MuscColors.yellow : _ink,
                  fontFamily: MuscFonts.text,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(color: const Color(0xFFC4161C), borderRadius: BorderRadius.circular(11)),
                  alignment: Alignment.center,
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.items});
  final List<AppNotification> items;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(const Duration(days: 6));
    final groups = <String, List<AppNotification>>{"Aujourd'hui": [], 'Cette semaine': [], 'Plus ancien': []};
    for (final n in items) {
      final local = n.createdAt.toLocal();
      final key = !local.isBefore(today)
          ? "Aujourd'hui"
          : !local.isBefore(weekStart)
          ? 'Cette semaine'
          : 'Plus ancien';
      groups[key]!.add(n);
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom + 32),
      children: [
        for (final entry in groups.entries)
          if (entry.value.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
              child: Semantics(
                header: true,
                child: Text(
                  entry.key,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _muted, fontFamily: MuscFonts.text),
                ),
              ),
            ),
            for (final n in entry.value) _NotificationCard(notification: n),
          ],
      ],
    );
  }
}

class _NotificationCard extends ConsumerStatefulWidget {
  const _NotificationCard({required this.notification});
  final AppNotification notification;

  @override
  ConsumerState<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends ConsumerState<_NotificationCard> {
  bool _working = false;
  bool _registered = false;

  AppNotification get n => widget.notification;

  String _when() {
    final local = n.createdAt.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return 'maintenant';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24 && local.day == DateTime.now().day) return DateFormat("HH 'h' mm", 'fr_FR').format(local);
    if (diff.inDays < 7) return DateFormat('EEE', 'fr_FR').format(local).replaceAll('.', '');
    return DateFormat('d MMM', 'fr_FR').format(local);
  }

  void _markRead() {
    if (!n.read) ref.read(notificationRepositoryProvider).markRead(n.id).catchError((_) {});
  }

  void _open([String? link]) {
    _markRead();
    final target = link ?? n.link;
    if (target != null && target.startsWith('/')) context.push(target);
  }

  Future<void> _join(String eventId) async {
    _markRead();
    setState(() => _working = true);
    try {
      await ref.read(eventRepositoryProvider).register(eventId);
      if (!mounted) return;
      setState(() => _registered = true);
      showEventSnack(context, "C'est noté, tu viens !");
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  /// Bouton d'action selon le type (consignes du 12 déc., point 3).
  ({String label, VoidCallback? onTap})? _action() {
    switch (n.kind) {
      case NotificationKind.cotisation:
        return (label: 'Voir ma cotisation', onTap: () => _open(Routes.memberCard));
      case NotificationKind.recu:
        return (label: 'Voir le reçu', onTap: () => _open(Routes.memberCard));
      case NotificationKind.annonce:
        return (label: 'Lire', onTap: () => _open());
      case NotificationKind.anniversaire:
        return (label: 'Souhaiter', onTap: () => _open(n.link ?? Routes.birthdays));
      case NotificationKind.collecte:
        return (label: 'Voir la collecte', onTap: () => _open());
      case NotificationKind.evenement:
        final eventId = _eventIdOf(n);
        if (eventId == null || n.title.toLowerCase().contains('annulé')) return null;
        final overview = ref.watch(attendanceOverviewProvider).value;
        final going = _registered || (overview?.isGoing(eventId) ?? false);
        if (going) return (label: 'Inscrit', onTap: null);
        if (!n.title.startsWith('Nouvel événement')) return null;
        return (label: 'Je viens', onTap: _working ? null : () => _join(eventId));
      case NotificationKind.match:
      case NotificationKind.compte:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = _action();
    final when = _when();
    final sentence = '${n.title}${n.body.isEmpty ? '' : ', ${n.body}'}, $when${n.read ? '' : ', non lue'}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: n.read ? null : Border.all(color: const Color(0xFFFDECEC), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8))],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () => _open(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: _iconBackground(n.kind), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: ExcludeSemantics(child: Text(notificationEmoji(n.kind), style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          label: sentence,
                          excludeSemantics: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.3,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                        fontFamily: MuscFonts.text,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    when,
                                    style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text),
                                  ),
                                ],
                              ),
                              if (n.body.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  n.body,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14, height: 1.4, color: _muted, fontFamily: MuscFonts.text),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (action != null) ...[
                          const SizedBox(height: 12),
                          _ActionButton(label: action.label, onTap: action.onTap, working: _working),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onTap, required this.working});
  final String label;
  final VoidCallback? onTap;
  final bool working;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: Colors.white,
      elevation: 0,
      shape: const StadiumBorder(),
      shadowColor: Colors.black,
      child: Ink(
        decoration: const ShapeDecoration(
          color: Colors.white,
          shape: StadiumBorder(),
          shadows: [BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (working)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: _redText))
                else ...[
                  if (onTap == null) ...[const Icon(Icons.check_rounded, size: 18, color: MuscColors.green), const SizedBox(width: 6)],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: onTap == null ? MuscColors.green : _redText,
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.offline, required this.filtered});
  final bool offline;
  final bool filtered;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ExcludeSemantics(child: Text('🔔', style: TextStyle(fontSize: 48))),
          const SizedBox(height: 16),
          Text(
            offline
                ? 'Pas de connexion'
                : filtered
                ? 'Rien dans ce filtre'
                : 'Rien de nouveau',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 8),
          Text(
            offline
                ? 'Tes notifications s’afficheront dès que tu seras connecté.'
                : 'Tu verras ici les annonces, les événements, les matchs et tes reçus.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.5, color: _muted, fontFamily: MuscFonts.text),
          ),
        ],
      ),
    ),
  );
}
