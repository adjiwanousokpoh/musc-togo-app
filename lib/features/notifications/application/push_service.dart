import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/app_notification.dart';

/// Projet Firebase utilisé uniquement pour les notifications push (FCM,
/// offre gratuite). Ces valeurs sont publiques par conception ; elles sont
/// passées au build : `--dart-define-from-file=firebase.json` (voir
/// docs/NOTIFICATIONS.md). Sans elles, l'app garde les notifications locales.
abstract final class FirebaseProject {
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  static bool get configured => apiKey.isNotEmpty && appId.isNotEmpty && senderId.isNotEmpty && projectId.isNotEmpty;
}

/// Notifications système du téléphone :
/// - locales (flutter_local_notifications), affichées quand une notification
///   arrive en direct et que l'app est ouverte ou en arrière-plan ;
/// - push (Firebase Cloud Messaging) quand l'app est fermée ; envoyées par la
///   fonction serveur send-push.
/// Toucher une notification ouvre son lien ([onOpen]).
class PushService {
  PushService();

  /// Un canal Android par type (consignes du 12 déc.), mêmes identifiants
  /// que la fonction serveur send-push : le membre règle chacun dans Android.
  static const channels = <String, (String, String)>{
    'musc_annonces': ('Annonces', 'Annonces du bureau et anniversaires.'),
    'musc_evenements': ('Événements et matchs', 'Nouveaux événements, rappels et matchs.'),
    'musc_cotisations': ('Cotisations', 'Échéances, reçus et collectes.'),
    'musc_adhesion': ('Adhésion', 'Réponse à ta demande et changements de rôle.'),
  };

  static String channelFor(NotificationKind kind) => switch (kind) {
    NotificationKind.annonce || NotificationKind.anniversaire => 'musc_annonces',
    NotificationKind.evenement || NotificationKind.match => 'musc_evenements',
    NotificationKind.cotisation || NotificationKind.recu || NotificationKind.collecte => 'musc_cotisations',
    NotificationKind.compte => 'musc_adhesion',
  };

  static String emojiFor(NotificationKind kind) => switch (kind) {
    NotificationKind.annonce => '📣',
    NotificationKind.anniversaire => '🎂',
    NotificationKind.match => '⚽',
    NotificationKind.recu => '✅',
    NotificationKind.evenement => '📅',
    NotificationKind.collecte => '💛',
    NotificationKind.cotisation => '💳',
    NotificationKind.compte => '👤',
  };

  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _firebaseReady = false;
  void Function(String link)? _onOpen;
  String? _pendingLink;
  final _tokens = StreamController<String>.broadcast();
  String? _token;

  /// Push FCM disponible (Firebase configuré et initialisé).
  bool get hasPush => _firebaseReady;

  /// Jeton FCM de ce téléphone, s'il est connu.
  String? get token => _token;

  /// Nouveaux jetons FCM (premier jeton et renouvellements).
  Stream<String> get tokens => _tokens.stream;

  bool get _supported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init({required void Function(String link) onOpen}) async {
    _onOpen = onOpen;
    if (_ready || !_supported) return;
    _ready = true;
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (response) => _open(response.payload),
      );
      for (final entry in channels.entries) {
        await _android?.createNotificationChannel(
          AndroidNotificationChannel(entry.key, entry.value.$1, description: entry.value.$2, importance: Importance.high),
        );
      }
      final launch = await _local.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _open(launch!.notificationResponse?.payload);
      }
    } catch (error) {
      debugPrint('Notifications locales indisponibles : $error');
    }
    await _initFirebase();
  }

  Future<void> _initFirebase() async {
    if (!FirebaseProject.configured) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: FirebaseProject.apiKey,
            appId: FirebaseProject.appId,
            messagingSenderId: FirebaseProject.senderId,
            projectId: FirebaseProject.projectId,
          ),
        );
      }
      final messaging = FirebaseMessaging.instance;
      _firebaseReady = true;
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data['link'] as String?));
      final initial = await messaging.getInitialMessage();
      if (initial != null) _open(initial.data['link'] as String?);
      // Jeton FCM classique, attendu par send-push (API HTTP v1, champ
      // « token »). register()/onRegistered donnent un identifiant
      // d'installation pour un autre mode d'envoi : à migrer ensemble.
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen(_setToken);
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) _setToken(token);
    } catch (error) {
      _firebaseReady = false;
      debugPrint('Firebase indisponible : $error');
    }
  }

  void _setToken(String token) {
    _token = token;
    _tokens.add(token);
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  void _open(String? link) {
    if (link == null || !link.startsWith('/')) return;
    final onOpen = _onOpen;
    if (onOpen == null) {
      _pendingLink = link;
    } else {
      onOpen(link);
    }
  }

  /// Lien d'une notification touchée avant que l'app soit prête.
  String? takePendingLink() {
    final link = _pendingLink;
    _pendingLink = null;
    return link;
  }

  /// Les notifications sont-elles autorisées sur ce téléphone ?
  Future<bool> areEnabled() async {
    if (!_supported) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _android?.areNotificationsEnabled() ?? false;
      }
      final settings = await _local.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.checkPermissions();
      return settings?.isEnabled ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Demande l'autorisation (Android 13+, iPhone). Renvoie l'état final.
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _android?.requestNotificationsPermission();
      } else {
        await _local.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      if (_firebaseReady) await FirebaseMessaging.instance.requestPermission();
    } catch (error) {
      debugPrint('Autorisation des notifications : $error');
    }
    return areEnabled();
  }

  /// Affiche une notification système pour [notification].
  Future<void> show(AppNotification notification) async {
    if (!_ready) return;
    try {
      await _local.show(
        id: notification.id.hashCode & 0x7fffffff,
        title: '${emojiFor(notification.kind)} ${notification.title}',
        body: notification.body.isEmpty ? null : notification.body,
        payload: notification.link,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelFor(notification.kind),
            channels[channelFor(notification.kind)]!.$1,
            importance: Importance.high,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(notification.body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (error) {
      debugPrint('Notification locale : $error');
    }
  }
}
