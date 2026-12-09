# Installation de l'environnement de développement

Ce document décrit ce qui a été installé sur le poste de développement (Windows 11) pour le projet MUSC TOGO, et comment refaire l'installation sur un autre ordinateur.

Dernière mise à jour : 9 décembre 2026.

## Où se trouve quoi

| Élément | Emplacement |
|---|---|
| Code de l'application | `OneDrive\Documents\MUSC-TOGO App\Code` (ce dépôt) |
| Cahier des charges, documentation projet | `OneDrive\Documents\MUSC-TOGO App\Documentation` |
| Logo et ressources graphiques | `OneDrive\Documents\MUSC-TOGO App\Images et ressources`. Le logo actuel est conservé (décision du 9 déc.) ; l'app le lit dans `assets/images/logo.jpg` (voir [assets/images/LISEZMOI.md](../assets/images/LISEZMOI.md)) |
| Flutter SDK | `C:\Users\so_ma\dev\flutter` |
| Android SDK | `C:\Users\so_ma\AppData\Local\Android\Sdk` |
| Android Studio | `C:\Program Files\Android\Android Studio` |

Le code est dans le dossier OneDrive du projet (décision d'Adjiwanou du 9 déc.) ; il y a été déplacé depuis `C:\Users\so_ma\Projets\musctogo` avec tout son historique Git. La sauvegarde de référence reste Git (un dépôt distant privé au nom du fan club est à créer, voir « Reste à faire »).

Les dossiers `build/` et `.dart_tool/` sont des fichiers de compilation recréés à chaque build. Si une compilation échoue avec un fichier « verrouillé » ou « en cours d'utilisation », c'est en général OneDrive qui le synchronise : suspendre la synchronisation OneDrive le temps de la compilation (icône OneDrive → Suspendre la synchronisation), puis relancer.

## Outils installés

| Outil | Version | Méthode d'installation | Rôle |
|---|---|---|---|
| Git pour Windows | 2.56.1 | `winget install Git.Git` | Historique et sauvegarde du code |
| Claude Code (ligne de commande) | 2.1.340 | `irm https://claude.ai/install.ps1 \| iex` | Assistant de développement |
| Flutter (canal stable) | 3.50.2 (Dart 3.14.2) | `git clone -b stable https://github.com/flutter/flutter.git` | Framework de l'application |
| Android Studio | dernière version winget | `winget install Google.AndroidStudio` | Émulateur Android, Java (JBR) |
| Android command-line tools | — | archive officielle Google dans `Sdk\cmdline-tools\latest` | Installe et met à jour le SDK Android |
| SDK Android | API 36, platform-tools 37, émulateur 37.3 | `sdkmanager` ; licences acceptées depuis Git Bash (`yes \| sdkmanager.bat --licenses`), car la saisie automatique ne passe pas depuis PowerShell | Compilation Android, émulateur |

## Configuration

**Git (global)**

```
git config --global user.name "Adjiwanou Sokpoh"
git config --global user.email "adjiwanousokpoh@gmail.com"
git config --global init.defaultBranch main
git config --global core.autocrlf true
```

**Variables d'environnement (utilisateur)**

| Variable | Valeur |
|---|---|
| `Path` (ajouts) | `C:\Users\so_ma\.local\bin` (Claude Code), `C:\Users\so_ma\dev\flutter\bin` (Flutter) |
| `JAVA_HOME` | `C:\Program Files\Android\Android Studio\jbr` |
| `ANDROID_HOME` | `C:\Users\so_ma\AppData\Local\Android\Sdk` |

Après une modification de ces variables, il faut fermer et rouvrir VS Code et les terminaux.

**Flutter** : statistiques d'usage désactivées (`flutter config --no-analytics`).

## Création du projet

```
flutter create --org tg.muscutogo --project-name musctogo --platforms android,ios,web musctogo
```

- Identifiant de l'application : `tg.musctogo.app` (renommé depuis `tg.muscutogo.musctogo` le 9 déc.) ; nom affiché : MUSC TOGO
- Plateformes : Android, iPhone (iOS), web (pour le back-office)
- Premier commit Git : « Initialisation du projet Flutter MUSCU-TOGO »

## Vérifier l'installation

Dans un nouveau terminal :

```
git --version
flutter --version
flutter doctor
```

`flutter doctor` doit afficher une coche verte pour Flutter et pour Android toolchain.

## Reste à faire

- [x] SDK Android installé et licences acceptées ; `flutter doctor` : Android OK (Visual Studio absent : inutile, il ne sert qu'aux applications Windows)
- [x] Émulateur `musctogo_pixel` créé (Pixel 6, API 36)
- [ ] Brancher un vrai téléphone Android d'entrée de gamme (mode développeur) pour les tests
- [ ] Créer un dépôt Git distant privé au nom du fan club (GitHub ou GitLab) et y pousser le code
- [x] Back-end : Firebase (décision du 9 déc., voir 00-etat-du-projet.md)
- [ ] Faire remplir par le bureau la colonne Priorité du cahier des charges pour fixer le contenu de la V1
- [x] Identifiant de l'application renommé en `tg.musctogo.app`
