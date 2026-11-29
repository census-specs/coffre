<div align="center">

<img src="icons/icon-192.png" alt="Icône MON COFFRE" width="96" height="96">

# MON COFFRE

**Vos documents essentiels, classés, protégés par code et synchronisés.**

Application web installable (PWA) pour garder sous la main vos pièces d'identité, diplômes, contrats,
assurances… avec leurs dates d'expiration. Elle fonctionne hors ligne et se synchronise avec un compte.

`Version 1.0.0` · `HTML / CSS / JavaScript sans dépendance` · `Supabase (facultatif)`

</div>

<p align="center">
  <img src="docs/screenshots/01-introduction.png" alt="Introduction" width="150">
  <img src="docs/screenshots/02-accueil.png" alt="Accueil" width="150">
  <img src="docs/screenshots/03-documents.png" alt="Documents" width="150">
  <img src="docs/screenshots/04-detail.png" alt="Détail d'un document" width="150">
  <img src="docs/screenshots/05-reglages.png" alt="Réglages" width="150">
  <img src="docs/screenshots/06-verrouillage.png" alt="Verrouillage par code" width="150">
  <img src="docs/screenshots/07-scanner-recadrage.png" alt="Scanner : recadrage" width="150">
  <img src="docs/screenshots/08-scanner-filtres.png" alt="Scanner : filtres" width="150">
</p>

## Fonctionnalités

**Documents**
- Ajout de PDF et d'images (20 Mo maximum, grosses photos réduites automatiquement), avec aperçu avant enregistrement.
- **Dossiers et sous-dossiers** sans limite de profondeur (seuls les dossiers principaux apparaissent à l'accueil), fil d'Ariane, déplacement, synchronisés entre appareils.
- **Scanner intégré** : caméra avec détection automatique du document, recadrage des 4 coins, correction de perspective, filtres (couleur nette, gris, noir et blanc, éclaircir), rotation, taille, **plusieurs pages en un seul PDF**, puis saisie des informations avant l'enregistrement. Tout est traité sur l'appareil.
- **Lecteur PDF intégré** (PDF.js embarqué, fonctionne aussi sur Android et iPhone), miniatures de première page, zoom, mode hors ligne.
- Catégories par défaut et catégories personnalisées, recherche (titre, notes, nom du fichier, catégorie), tri et filtre « À renouveler ».
- Affichage en cartes ou en liste, avec miniature ou tuile colorée selon le type de fichier.
- Écran de détail : carte de validité (jours restants, barre de progression), actions rapides (Ouvrir, Partager, Enregistrer, Modifier), lecteur plein écran.
- Suivi des échéances : expiré, moins de 7 jours, moins de 30 jours, moins de 90 jours.
- Corbeille avec suppression définitive automatique après 30 jours.

**Sécurité et données**
- Verrouillage par **code PIN** à 4 chiffres (empreinte PBKDF2, blocage progressif après 5 erreurs, verrouillage automatique réglable).
- **Sauvegarde chiffrée** (AES-256-GCM, mot de passe de votre choix, fichier `.mcbak`) et restauration.
- Mode invité : tout reste sur l'appareil, sans compte.
- Isolation des comptes : les données d'un compte ne sont jamais mélangées avec celles d'un autre sur le même appareil.

**Synchronisation (facultative)**
- Compte Supabase : connexion, inscription, mot de passe oublié, changement de mot de passe.
- Local d'abord : tout fonctionne hors ligne, les modifications partent dès que la connexion revient.
- Détection des conflits entre appareils, avec choix de la version à garder.
- Fichiers dans un espace de stockage **privé**, accès limité à chaque propriétaire (RLS).

**Application**
- Installable sur Android, iPhone et ordinateur, icône dédiée, fonctionne hors ligne.
- Introduction illustrée, palettes d'apparence, interface en français.

## Démarrage rapide

1. **Publier le site** : poussez ce dépôt sur GitHub, puis *Settings → Pages → Source : GitHub Actions*.
   Le workflow `.github/workflows/pages.yml` déploie l'application à chaque envoi sur `main`.
2. **Préparer Supabase** (uniquement pour la synchronisation) : créez un projet, exécutez
   [`supabase/setup.sql`](supabase/setup.sql) dans le *SQL Editor*, puis renseignez l'adresse du site dans
   *Authentication → URL Configuration*.
3. **Brancher l'application** : dans `index.html`, remplacez `SUPABASE_URL` et `SUPABASE_PUBLISHABLE_KEY`
   (lignes 696 et 697) par ceux de **votre** projet.

Le pas-à-pas détaillé, l'installation sur téléphone et le dépannage sont dans
[`docs/INSTALLATION.md`](docs/INSTALLATION.md).

> Sans Supabase, l'application reste utilisable en mode invité : documents, PIN et sauvegardes fonctionnent, seule la synchronisation est absente.

### Essayer en local

```bash
python3 -m http.server 8000
# puis ouvrir http://localhost:8000
```

Le service worker et le mode hors ligne exigent `https` ou `localhost` ; ouvrir `index.html` directement
(`file://`) fonctionne, mais sans installation ni hors-ligne.

## Sécurité : ce qu'il faut savoir

- La **clé publishable** de Supabase est publique par conception : elle figure dans le code de toute application web.
  La protection repose sur les politiques RLS du fichier SQL (chaque compte ne voit que ses lignes et ses fichiers) et sur le bucket privé.
- Si le dépôt est public et pointe vers votre projet Supabase, **n'importe qui peut y créer un compte**. Utilisez votre propre projet,
  ou désactivez les inscriptions dans *Authentication → Sign In / Providers* une fois vos comptes créés.
- Le **code PIN** bloque l'accès à l'interface, mais ne chiffre pas les fichiers stockés dans le navigateur (IndexedDB).
  Gardez aussi le verrouillage de votre téléphone ou ordinateur.
- Les fichiers envoyés au cloud ne sont **pas chiffrés de bout en bout** : l'administrateur du projet Supabase peut y accéder.
- Une sauvegarde **sans mot de passe** contient vos pièces en clair. Choisissez toujours le chiffrement, et notez le mot de passe :
  il ne peut pas être récupéré.

## Limites connues de la 1.1

- Un seul fichier par document (le scanner regroupe les pages d'un même document en un PDF).
- Le scanner n'a pas de reconnaissance de texte (OCR) : les documents scannés ne sont pas cherchables par leur contenu.
- La caméra exige https (ou localhost) et l'autorisation du navigateur ; sans caméra, on peut importer des photos.
- Pas de notifications d'expiration : les échéances s'affichent à l'ouverture de l'application.
- Le code PIN est à 4 chiffres, non biométrique.

## Structure du dépôt

```
index.html                 l'application complète (HTML, CSS et JavaScript)
manifest.webmanifest       informations d'installation (nom, icônes, raccourcis)
sw.js                      service worker : fonctionnement hors ligne
favicon.svg / favicon.ico  icône d'onglet
icons/                     icônes 192, 512, maskable, iOS, 32 px
vendor/pdfjs/              lecteur PDF.js (Apache-2.0), embarqué : aucun CDN
supabase/setup.sql         tables, politiques RLS et bucket privé
docs/                      guide d'installation et captures d'écran
.github/workflows/         déploiement automatique sur GitHub Pages
```

## Publier une mise à jour

1. Modifiez `index.html`.
2. Incrémentez le numéro de version à **deux endroits** : `APP.version` dans `index.html` et `VERSION` dans `sw.js`.
   Sans changer `VERSION`, les appareils déjà installés peuvent garder l'ancienne copie en cache.
3. Notez le changement dans `CHANGELOG.md`, puis poussez sur `main`.

## Licence

Tous droits réservés © 2026 Pierre Valdeze MBOM. Voir [`LICENSE`](LICENSE).
Le dossier `vendor/pdfjs/` contient PDF.js (© Mozilla, licence Apache-2.0, texte fourni).
