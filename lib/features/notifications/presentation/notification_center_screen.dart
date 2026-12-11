import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/app_notification.dart';

const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);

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

/// Centre de notifications (maquettes Notifications et NotificationsVide).
class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    final items = async.value ?? const <AppNotification>[];
    final hasUnread = items.any((n) => !n.read);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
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
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.chevron_left_rounded, color: Colors.white),
                        ),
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
                  if (hasUnread)
                    TextButton(
                      onPressed: () async {
                        try {
                          await ref.read(notificationRepositoryProvider).markAllRead();
                        } catch (_) {
                          // Sans connexion : on réessaiera plus tard.
                        }
                      },
                      style: TextButton.styleFrom(foregroundColor: _ink, minimumSize: const Size(48, 48)),
                      child: const Text(
                        'Tout marquer lu',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: async.isLoading && items.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: MuscColors.red))
                  : items.isEmpty
                      ? _Empty(offline: async.hasError)
                      : _NotificationList(items: items),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationList extends ConsumerWidget {
  const _NotificationList({required this.items});
  final List<AppNotification> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(const Duration(days: 6));
    final groups = <String, List<AppNotification>>{
      "Aujourd'hui": [],
      'Cette semaine': [],
      'Plus ancien': [],
    };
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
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
            for (final n in entry.value) _NotificationTile(notification: n),
          ],
      ],
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notification});
  final AppNotification notification;

  String _when(DateTime date) {
    final local = date.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return "À l'instant";
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24 && local.day == DateTime.now().day) return DateFormat("HH 'h' mm", 'fr_FR').format(local);
    if (diff.inDays < 7) {
      final day = DateFormat('EEEE', 'fr_FR').format(local);
      return '${day[0].toUpperCase()}${day.substring(1)}';
    }
    return DateFormat('d MMM', 'fr_FR').format(local);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = notification;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: n.read ? Colors.white : const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (!n.read) {
              ref.read(notificationRepositoryProvider).markRead(n.id).catchError((_) {});
            }
            final link = n.link;
            if (link != null && link.startsWith('/')) context.push(link);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(color: Color(0xFFF4F4F4), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: ExcludeSemantics(child: Text(notificationEmoji(n.kind), style: const TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.3,
                          fontWeight: n.read ? FontWeight.w400 : FontWeight.w700,
                          color: _ink,
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                      if (n.body.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          n.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, height: 1.4, color: _muted, fontFamily: MuscFonts.text),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(_when(n.createdAt), style: const TextStyle(fontSize: 12, color: _muted, fontFamily: MuscFonts.text)),
                    ],
                  ),
                ),
                if (!n.read)
                  Semantics(
                    label: 'Non lue',
                    child: Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(left: 8, top: 6),
                      decoration: const BoxDecoration(color: MuscColors.red, shape: BoxShape.circle),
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

class _Empty extends StatelessWidget {
  const _Empty({required this.offline});
  final bool offline;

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
                offline ? 'Pas de connexion' : 'Rien de nouveau',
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
