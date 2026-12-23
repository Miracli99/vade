# Vade Retro Companion

Application Flutter pour téléphones et tablettes Android. Les fiches, illustrations et règles sont disponibles hors ligne. Seules la recherche et l’installation de mises à jour nécessitent Internet.

## Développement

Utiliser Flutter 3.50.4, le SDK Android et un émulateur ou un appareil Android. Depuis la racine du dépôt, lancer les commandes suivantes.

```sh
flutter pub get
flutter devices
flutter run
```

Sur ce poste Windows, si Flutter est absent du PATH, exécuter au préalable dans PowerShell `$env:Path = (Resolve-Path .\flutter-sdk\bin).Path + ";" + $env:Path`. Le SDK local est ignoré par Git.

Le mode debug conserve l’identifiant de test `fr.vaderetro.companion_preview`. La version distribuée utilise `com.vaderetro.companion`. Les deux installations ont des données séparées. Pour transférer une fiche entre elles, utiliser une archive ZIP depuis **Données et sauvegardes**.

## Données

Les contenus intégrés se trouvent dans `assets/content.json` et les dossiers d’images déclarés dans `pubspec.yaml`. Les fiches modifiées sont conservées dans SQLite. Les médias importés restent dans le stockage privé de l’application.

Avant une première mise à niveau, conserver un export ZIP. Lors de la création de la base Flutter, l’application lit l’ancienne base Android RKStorage si elle existe et copie les illustrations disponibles. Les originaux restent en place. Sélectionner à nouveau le dossier de synchronisation si nécessaire.

## Validation

```sh
dart run tool/version_check.dart
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

Les APK se trouvent dans `build/app/outputs/flutter-apk/`. Pour tester un manifeste spécifique, utiliser `flutter run --dart-define=FLUTTER_UPDATE_MANIFEST=https://exemple.org/app-update.json`.

## Publication

La ligne version de `pubspec.yaml` porte la version publique et le code Android. Le calcul conserve deux chiffres réservés en fin de code et suit la formule `majeur × 100000000 + mineur × 100000 + correctif × 100`.

1. Renseigner au moins une puce dans la section Unreleased de CHANGELOG.md. Le reste du dépôt doit être propre.
2. Exécuter `dart run tool/release.dart patch` avec au choix `patch`, `minor`, `major` ou une version stable supérieure. La commande contrôle le projet, crée un commit et un tag annoté locaux.
3. Après vérification, `git push --follow-tags` publie le tag.

Les pull requests et les push sur main ou master lancent la CI. Un tag conforme à la version déclenche la publication GitHub de l’APK et des notes du changelog. GitHub Pages doit utiliser GitHub Actions comme source. Pages distribue uniquement [app-update.json](https://miracli99.github.io/vade/app-update.json). Le manifeste v2 fournit cinq points au maximum et conserve le champ notes des clients v1.

**Signature Android** — La clé historique du dépôt est publique. Elle assure la continuité avec les APK précédents et ne constitue pas un secret de production. Une autre clé peut être configurée via VADE_UPLOAD_STORE_FILE, VADE_UPLOAD_STORE_PASSWORD, VADE_UPLOAD_KEY_ALIAS et VADE_UPLOAD_KEY_PASSWORD. Un changement de certificat nécessite un plan de migration Android.
