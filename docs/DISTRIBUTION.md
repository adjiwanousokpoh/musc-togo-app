# Distribuer l'app aux testeurs (Firebase App Distribution)

## Principe
À chaque envoi sur `main` (ou à la main : GitHub → Actions → « Distribuer l'app (testeurs) » → Run workflow), GitHub Actions :
1. lance les tests ;
2. construit les APK signés (version `online`, un APK par type de téléphone, ~20 Mo) ; le numéro de version augmente tout seul ;
3. garde les APK 30 jours dans le run (onglet Actions → le run → Artifacts) ;
4. envoie l'APK `arm64` aux testeurs Firebase avec les notes de version (derniers commits).

Les testeurs reçoivent un e-mail, installent l'app **Firebase App Tester** une fois, puis chaque mise à jour en un toucher, par-dessus l'ancienne version (même clé de signature).

## Mise en place (une seule fois)

### 1. Firebase (gratuit, offre Spark)
1. https://console.firebase.google.com → **Ajouter un projet** « musc-togo » (Google Analytics : facultatif).
2. **Ajouter une application Android** : nom du package `tg.musctogo.app.online`. Ignorer le téléchargement de `google-services.json`.
3. Menu **Exécuter → App Distribution** → Commencer. Onglet **Testeurs et groupes** → créer le groupe **`testeurs`** (identifiant exact) et y ajouter les e-mails.
4. **Identifiant de l'app** : Paramètres du projet → Général → « ID d'application » (forme `1:123…:android:abc…`).
5. **Compte de service** : Paramètres du projet → Comptes de service → « Gérer les autorisations du compte de service » (Google Cloud) → Créer un compte de service `github-distribution`, rôle **Administrateur Firebase App Distribution** → Clés → Ajouter une clé → JSON. Ne jamais mettre ce fichier dans le code.

### 2. Secrets GitHub
Dépôt → Settings → Secrets and variables → Actions → **New repository secret** :

| Nom | Valeur |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | contenu de `Cles-signature/secret-ANDROID_KEYSTORE_BASE64.txt` (OneDrive) |
| `ANDROID_KEYSTORE_PASSWORD` | mot de passe noté dans `Cles-signature/LISEZMOI.txt` |
| `FIREBASE_ANDROID_APP_ID` | ID d'application (étape 1.4) |
| `FIREBASE_DISTRIBUTION_SERVICE_ACCOUNT` | tout le contenu du fichier JSON (étape 1.5) |
| `FIREBASE_DART_DEFINES` | facultatif, pour le push : le contenu de `dart_defines.json` (voir NOTIFICATIONS.md) |

Sans les secrets Firebase, le workflow construit quand même les APK (téléchargeables dans Artifacts).

## Clé de signature
`OneDrive/Documents/MUSC-TOGO App/Cles-signature/` (hors Git). **La perdre = plus aucune mise à jour possible** : garder une copie sur une clé USB et le mot de passe dans un gestionnaire de mots de passe. En local, `android/key.properties` (non versionné) la pointe pour `flutter build apk --release`.

## Plus tard : Google Play
Pour tous les membres : compte développeur Google Play (25 $ une fois), même clé (inscrite comme clé d'importation), et une étape de plus dans ce workflow.
