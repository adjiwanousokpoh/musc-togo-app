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
- Back-end : Firebase (Auth SMS, Firestore, Storage, FCM, Cloud Functions)
- Paiements : agrégateur Mobile Money (Flooz, T-Money)

## Lancer le projet

```
flutter pub get
flutter run
```

Prérequis : Flutter SDK, Android SDK (via Android Studio), un téléphone Android ou un émulateur.
