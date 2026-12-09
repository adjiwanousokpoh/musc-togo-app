# MUSCU-TOGO

Application mobile du fan club MUSCU-TOGO (Android d'abord, puis iPhone) et back-office web.

## Documentation

Le cahier des charges complet se trouve dans OneDrive :
`Documents\MUSC-TOGO App\Documentation\Cahier des charges MUSCU-TOGO - complet.docx`

Chaque fonctionnalité y porte un identifiant (M1-01, M2-04…) à reprendre dans les commits, les tickets et les tests.

## Installation

Voir [docs/INSTALLATION.md](docs/INSTALLATION.md) : outils installés, configuration, reste à faire.

## Technologies

- Flutter (application mobile et back-office web)
- Back-end : Firebase ou Supabase (à décider)
- Paiements : agrégateur Mobile Money (Flooz, T-Money)

## Lancer le projet

```
flutter pub get
flutter run
```

Prérequis : Flutter SDK, Android SDK (via Android Studio), un téléphone Android ou un émulateur.
