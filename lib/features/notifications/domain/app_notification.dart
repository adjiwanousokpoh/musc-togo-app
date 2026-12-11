/// Type de notification (enum `notification_type` de la base).
enum NotificationKind {
  annonce,
  anniversaire,
  match,
  recu,
  evenement,
  collecte,
  cotisation,

  /// Adhésion acceptée ou refusée, changement de rôle : toujours envoyé.
  compte,
}

NotificationKind notificationKindFrom(Object? value) => NotificationKind.values.firstWhere(
      (k) => k.name == value,
      orElse: () => NotificationKind.annonce,
    );

/// Notification reçue par la personne connectée (centre de notifications,
/// maquettes Notifications / NotificationsVide).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.link,
    this.read = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;

  /// Écran à ouvrir au toucher (chemin de l'app, ex. `/annonces/<id>`).
  final String? link;
  final bool read;
  final DateTime createdAt;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        kind: kind,
        title: title,
        body: body,
        link: link,
        read: read ?? this.read,
        createdAt: createdAt,
      );
}

/// Ce que la personne veut recevoir (maquette ProfilNotifs). Les messages
/// sur l'adhésion et le compte arrivent toujours.
class NotificationPreferences {
  const NotificationPreferences({
    this.matches = true,
    this.events = true,
    this.announcements = true,
    this.dues = true,
    this.birthdays = false,
  });

  final bool matches;
  final bool events;
  final bool announcements;
  final bool dues;
  final bool birthdays;

  NotificationPreferences copyWith({
    bool? matches,
    bool? events,
    bool? announcements,
    bool? dues,
    bool? birthdays,
  }) =>
      NotificationPreferences(
        matches: matches ?? this.matches,
        events: events ?? this.events,
        announcements: announcements ?? this.announcements,
        dues: dues ?? this.dues,
        birthdays: birthdays ?? this.birthdays,
      );

  /// Une notification de ce type est-elle voulue ?
  bool allows(NotificationKind kind) => switch (kind) {
        NotificationKind.match => matches,
        NotificationKind.evenement || NotificationKind.collecte => events,
        NotificationKind.annonce => announcements,
        NotificationKind.cotisation || NotificationKind.recu => dues,
        NotificationKind.anniversaire => birthdays,
        NotificationKind.compte => true,
      };
}
