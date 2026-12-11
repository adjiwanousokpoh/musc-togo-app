import 'app_notification.dart';

abstract interface class NotificationRepository {
  /// Notifications de la personne connectée, les plus récentes d'abord
  /// (mises à jour en temps réel).
  Stream<List<AppNotification>> watchNotifications();

  Future<void> markRead(String notificationId);

  Future<void> markAllRead();

  Stream<NotificationPreferences> watchPreferences();

  Future<void> savePreferences(NotificationPreferences preferences);

  /// Enregistre le jeton push (FCM) de ce téléphone pour la personne connectée.
  Future<void> registerDeviceToken(String token, {required String platform});

  /// Retire ce jeton (déconnexion).
  Future<void> unregisterDeviceToken(String token);
}
