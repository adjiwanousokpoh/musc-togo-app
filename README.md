# MUSC TOGO

Application mobile du fan club MUSC TOGO (Android d'abord, iPhone en V2).

## Documentation

La documentation de référence est dans OneDrive, `Documents\MUSC-TOGO App\Documentation` (commencer par `00-etat-du-projet.md`). Ancien cahier des charges :
`Documents\MUSC-TOGO App\Documentation\Cahier des charges MUSCU-TOGO - complet.docx`

Chaque fonctionnalité y porte un identifiant (M1-01, M2-04…) à reprendre dans les commits, les tickets et les tests.

## Installation

Voir [docs/INSTALLATION.md](docs/INSTALLATION.md) : outils installés, configuration, reste à faire.

## Technologies

- Flutter (application mobile et back-office web)
- Back-end : Supabase (Auth e-mail + code, PostgreSQL avec RLS, Storage, Edge Functions) ; Firebase seulement pour les notifications push (FCM), voir [docs/NOTIFICATIONS.md](docs/NOTIFICATIONS.md)
- Paiements : V1 en espèces enregistrées par le trésorier ; Mobile Money reporté en V2

## Lancer le projet

```
flutter pub get
flutter run --flavor online -t lib/main_online.dart   # données en ligne (Supabase)
```

Prérequis : Flutter SDK, Android SDK (via Android Studio), un téléphone Android ou un émulateur.

Le logo s'affiche si `assets/images/logo.jpg` existe (voir [assets/images/LISEZMOI.md](assets/images/LISEZMOI.md)) ; sinon un emblème texte provisoire le remplace.

## Vérifier

```
flutter analyze
flutter test
```

## Organisation du code

Selon le guide technique développeur : un dossier par fonctionnalité, et un écran ne parle jamais directement à Firebase.

```
lib/
├── main.dart                 démarrage : charge les préférences, lance l'app
├── app/                      app, thème (rouge dominant), routes, routeur (go_router)
├── core/                     éléments partagés : stockage local, logo, écran « bientôt disponible »
├── features/<fonctionnalité>/
│   ├── data/                 accès aux données (préférences, plus tard Firestore)
│   ├── domain/               règles et état (Riverpod)
│   └── presentation/         écrans
└── l10n/app_fr.arb           tous les textes de l'interface (français)
```

Fait : splash screen, 4 slides au premier lancement, écran de bienvenue (parcours §1). La connexion (`features/auth/domain/auth_state.dart`) répond « non connecté » tant que Firebase (T05, T10) n'est pas branché.
