# Changelog

Les changements importants de Vade Retro Companion sont documentés ici.

## [Unreleased]

### Nouveautés

### Améliorations

### Corrections

## [0.2.14] - 2026-12-23

### Nouveautés

- Au premier lancement, l’application reprend les fiches et les images de l’ancienne version Android. Avant la mise à jour, exportez une sauvegarde ZIP et gardez l’application installée.
- Application Android Flutter avec reprise du dernier personnage joué, sept modèles de création et éditeur par section.
- Accès direct aux dégâts, soins, boucliers, postures et dons depuis la fiche de jeu.
- Bibliothèque hors ligne, import d’images et consultation des usages avant suppression.
- Import des anciennes fiches JSON et ZIP, export ZIP et sauvegarde facultative dans un dossier Android.

### Améliorations

- Sur tablette, l’accueil et la fiche Flutter utilisent deux colonnes avec une navigation en bas. Les commandes de combat restent accessibles pendant la consultation de l’inventaire.

### Corrections

- La confirmation de synchronisation reste accessible après la sélection du dossier Android.

- Ouverture de l’installateur Android pour les mises à jour APK à la place du menu de partage, avec possibilité de réessayer après avoir autorisé l’installation.

## [0.2.13] - 2026-09-30

### Nouveautés

### Améliorations

- Choix d’image commun aux portraits, dons, équipements et objets, avec accès aux images personnelles de la médiathèque.
- Import d’image unifié avec indicateur de traitement et erreurs visibles, sans recadrage imposé.

### Corrections

- Actualisation des aperçus lors du chargement du catalogue et possibilité de réessayer après un échec d’import.
- Ouverture directe du sélecteur d’images Android sans bloquer sur une permission globale de galerie.

## [0.2.12] - 2026-09-26

### Nouveautés

- Compteurs d’avantage et de désavantage dans les statistiques, modifiables dans la fenêtre d’édition des stats et sauvegardés par personnage pour suivre les points de relance.

### Améliorations

- Un indicateur animé signale les imports et exports en cours et empêche les lancements en double.

### Corrections

- Correction de la préparation du SDK Android en CI et en Release après le retrait du paquet historique `tools`.
- Une erreur de chargement initial ne peut plus remplacer les personnages sauvegardés par les exemples.
- La synchronisation conserve les fiches et médias nécessaires à la restauration de l’index de secours.

## [0.2.11] - 2026-07-22

### Nouveautés

- Ajout d'une médiathèque centralisée pour gérer les images utilisées par les personnages.
- Ajout d'une synchronisation incrémentale organisée par dossiers de personnages.

### Améliorations

- Les médias partagés sont désormais mutualisés et référencés par un identifiant stable.
- Les archives ZIP sont réservées aux imports, exports et migrations ponctuelles.
- Les images embarquées et leurs miniatures utilisent WebP afin d'alléger l'application.

### Corrections

## [0.2.10] - 2026-06-21

### Nouveautés

- Ajout d'une section Buffs / Debuffs sur la fiche personnage.
- Les buffs actifs peuvent modifier l'attaque bonus, l'armure, les PV max et le bouclier.
- Les debuffs acceptent des valeurs négatives et sont pris en compte dans les statistiques affichées.
- Ajout du rang personnage de 5 à 1, avec le rang S comme rang le plus fort.
