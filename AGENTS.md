# Vade Retro Companion

Ces instructions s’appliquent au dépôt entier. Répondre en français et utiliser des identifiants anglais. Préserver les modifications locales et les données utilisateur.

## Développement Flutter

- Travailler à la racine avec Flutter 3.50.4 et Dart. Conserver pubspec.lock.
- Organiser lib/features par fonctionnalité, un composant par fichier. Les écrans délèguent stockage, médias, synchronisation et archives aux services dédiés.
- Garder les quatre espaces Accueil, Personnages, Histoire et Médiathèque, les modes Jouer et Gérer et les opérations de transfert dans Données et sauvegardes.
- Préserver le fonctionnement hors ligne, le thème sombre et doré, la navigation basse et les deux colonnes sur tablette. Vérifier les changements visuels sur téléphone et tablette dans les deux orientations.
- Conserver les médias globaux dédupliqués par hash et référencés par imageId. Afficher les usages et empêcher la suppression des images utilisées. Conserver les miniatures de 320 px et les originaux WebP normalisés à 1600 px maximum.
- Préserver la lecture JSON v1/v2 et ZIP v3/v4 et les exports ZIP v4. Ne supprimer aucune archive lors des migrations.
- Synchroniser par identifiant stable. Vérifier fiches et médias avant publication de index.json, conserver index.previous.json et reconstruire sans suppression en cas de panne. Tester les renommages, écritures ciblées, interruptions, reconstructions et médias partagés.

## Contrôles et publication

- Ajouter les tests ciblés sous test puis exécuter dart run tool/version_check.dart, flutter analyze et flutter test. Vérifier les APK Android quand la compilation est concernée. Signaler les contrôles impossibles.
- Documenter les changements utilisateur sous Unreleased dans CHANGELOG.md. Utiliser uniquement dart run tool/release.dart pour modifier la version de pubspec.yaml. Conserver le calcul du code Android, les manifestes v1 et v2, les cinq points maximum et le champ notes.
- Aucun commit, tag, push ou publication sans demande explicite. Seul un tag vX.Y.Z conforme publie une version. Ne pas supprimer d’anciennes versions ni de tags sans accord spécifique.
