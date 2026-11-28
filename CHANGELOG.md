# Journal des modifications

## 1.0.0 — 2026-11-28

Première version publiée.

### Nouveautés
- Installation en application (PWA) : manifeste, service worker hors ligne, icônes Android, iOS et ordinateur, raccourcis « Ajouter » et « Documents », bouton d'installation dans les réglages.
- Verrouillage par code PIN à 4 chiffres (blocage progressif, verrouillage automatique réglable).
- Sauvegarde chiffrée par mot de passe (AES-256-GCM, fichier `.mcbak`). Les anciennes sauvegardes `.json` restent restaurables.
- Nouvelle introduction illustrée en 4 pages, avec balayage tactile.
- Nouvelle présentation des documents : cartes avec miniature ou tuile colorée, badges d'échéance à 4 niveaux, filtre « À renouveler ».
- Nouvel écran de détail : carte de validité avec progression, actions rapides, partage natif du fichier, sections Détails, Notes, Fichier et Suivi.
- Accueil : vraie recherche, salutation selon l'heure, tuile « Expirés ».
- Réglages en sections repliables, changement de mot de passe, mode développeur (5 appuis sur la version) pour afficher le SQL.
- Connexion : affichage du mot de passe, confirmation à l'inscription, erreurs en français.

### Corrections
- Les données d'un compte ne sont plus visibles par un autre compte sur le même appareil ; les documents créés en mode invité sont rattachés au compte à la connexion.
- La déconnexion efface les copies locales (après contrôle des envois en attente) et ne ferme plus les sessions des autres appareils.
- Le lien « mot de passe oublié » n'est plus ignoré avant le chargement du compte ; les e-mails renvoient vers l'adresse de l'application.
- La perte de réseau n'affiche plus « Session expirée ».
- Noms de fichiers nettoyés avant l'envoi au stockage ; limite de 20 Mo et réduction automatique des grosses photos.
- Corbeille purgée automatiquement après 30 jours.
- Sections repliables des réglages réellement masquées, modales fermables avec Échap, recherche de l'accueil fonctionnelle.
