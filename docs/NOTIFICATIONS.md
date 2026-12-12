# Notifications MUSC TOGO

## Comment ça marche

1. **Le serveur crée les notifications** (table `notifications`, Supabase), en respectant les réglages « Me prévenir pour » de chaque personne (`notification_preferences`) :
   - déclencheurs : nouvelle annonce (si « Envoyer une notification »), adhésion acceptée / refusée, nouvelle demande d'adhésion (bureau), changement de rôle, nouvel événement, changement d'heure ou de lieu (inscrits), annulation d'événement, cotisation enregistrée (reçu) ;
   - rappels planifiés `app.run_scheduled_notifications()` toutes les 10 min (pg_cron, tâche `musc-notifications`) : match 1 h avant, événement la veille et 1 h avant, anniversaires du jour à partir de 7 h (désactivés par défaut), cotisation 7 jours avant l'échéance et le lendemain si elle est en retard.
   - Migrations : `20261211115900_notification_types.sql`, `20261211120000_annonces_notifications.sql`.
2. **Dans l'app** : centre de notifications (cloche, point rouge), et notification système sur le téléphone quand une notification arrive alors que l'app est ouverte ou en arrière-plan (`flutter_local_notifications`, `NotificationHost`).
3. **App fermée (push)** : chaque nouvelle ligne de `notifications` appelle la fonction Edge `send-push` (pg_net), qui l'envoie par Firebase Cloud Messaging aux téléphones de la personne (table `device_tokens`). Sans configuration Firebase, cette étape ne fait rien et le reste fonctionne.

## Activer le push (gratuit), à faire une fois

1. Créer un projet sur https://console.firebase.google.com (offre Spark gratuite), puis y ajouter une application Android avec le package `tg.musctogo.app.online` (et `tg.musctogo.app` pour la prod).
2. Noter les 4 valeurs publiques (Paramètres du projet → Général) et créer `dart_defines.json` à la racine de `Code/` (fichier **non versionné**) :
   ```json
   {
     "FIREBASE_API_KEY": "...",
     "FIREBASE_APP_ID": "...",
     "FIREBASE_SENDER_ID": "...",
     "FIREBASE_PROJECT_ID": "..."
   }
   ```
   Lancer avec : `flutter run --flavor online -t lib/main_online.dart --dart-define-from-file=dart_defines.json`
3. Compte de service : Paramètres du projet → Comptes de service → « Générer une nouvelle clé privée ». **Ne jamais mettre ce fichier dans le code ni dans Git.** L'enregistrer comme secret Supabase :
   `supabase secrets set FIREBASE_SERVICE_ACCOUNT="$(cat chemin/vers/cle.json)"`
4. Déployer la fonction : `supabase functions deploy send-push --no-verify-jwt`
   (sans vérification JWT : elle n'accepte qu'un identifiant de notification existante et ne l'envoie qu'une fois, colonne `pushed_at`).

## Vérifier

- Publier une annonce avec « Envoyer une notification » depuis un compte du bureau : les autres membres la voient dans la cloche, et en notification système.
- Journaux de la fonction : tableau de bord Supabase → Edge Functions → send-push → Logs.
