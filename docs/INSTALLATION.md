# Guide d'installation de MON COFFRE

Ce guide couvre trois choses : mettre l'application en ligne, activer la synchronisation, puis l'installer sur un appareil.
Comptez une vingtaine de minutes la première fois.

## 1. Mettre l'application en ligne (GitHub Pages)

1. Créez un dépôt GitHub (par exemple `mon-coffre`) et envoyez-y **tout le contenu de ce dossier**, y compris le dossier caché `.github`.
2. Dans le dépôt : **Settings → Pages → Build and deployment → Source : GitHub Actions**.
3. Allez dans l'onglet **Actions** : le workflow « Déploiement GitHub Pages » démarre tout seul (ou lancez-le avec *Run workflow*).
4. Une fois terminé en vert, l'adresse apparaît dans *Settings → Pages* :
   `https://VOTRE-COMPTE.github.io/mon-coffre/`

**Autres hébergeurs** : Netlify, Cloudflare Pages ou n'importe quel hébergement statique conviennent.
Il suffit de publier ces fichiers à la racine : `index.html`, `manifest.webmanifest`, `sw.js`, `favicon.svg`, `favicon.ico` et le dossier `icons/`.
L'adresse doit être en **https**.

## 2. Activer la synchronisation (Supabase)

Cette étape est facultative : sans elle, l'application fonctionne en mode invité (données sur l'appareil uniquement).

1. Créez un projet sur [supabase.com](https://supabase.com).
2. Ouvrez **SQL Editor → New query**, collez le contenu de [`supabase/setup.sql`](../supabase/setup.sql) et cliquez sur **Run**.
   Le script crée la table `documents`, les règles de sécurité (RLS) et le bucket privé `mon-coffre-documents`. Il peut être relancé sans danger.
3. Ouvrez **Project Settings → API** et copiez l'**URL du projet** et la clé **publishable** (anciennement « anon »).
4. Dans `index.html`, remplacez les deux lignes suivantes par vos valeurs :
   ```js
   const SUPABASE_URL = 'https://VOTRE-PROJET.supabase.co';
   const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_...';
   ```
5. Ouvrez **Authentication → URL Configuration** :
   - **Site URL** : l'adresse de votre application (celle de l'étape 1) ;
   - **Redirect URLs** : ajoutez la même adresse.

   Sans cela, les liens des e-mails « confirmer mon compte » et « mot de passe oublié » renvoient vers la mauvaise page.
6. Facultatif, **Authentication → Sign In / Providers → Email** : désactivez « Confirm email » si vous voulez que les comptes soient utilisables immédiatement.
   Laissez-le activé si vous préférez vérifier les adresses.
7. Poussez la modification sur GitHub, attendez le redéploiement, puis créez un compte dans l'application.

**Test de sécurité recommandé** : créez deux comptes et vérifiez que chacun ne voit que ses propres documents.

## 3. Installer sur un appareil

Ouvrez l'adresse de l'application dans le navigateur, puis :

| Appareil | Marche à suivre |
|---|---|
| **Android (Chrome)** | Menu ⋮ → **Installer l'application** (ou bouton *Installer* dans Réglages → Application). |
| **iPhone / iPad (Safari)** | Bouton Partager → **Sur l'écran d'accueil**. Il faut utiliser Safari. |
| **Ordinateur (Chrome, Edge)** | Icône d'installation à droite de la barre d'adresse, ou bouton *Installer* dans Réglages → Application. |

L'icône MON COFFRE apparaît alors avec les autres applications, et l'application s'ouvre sans barre de navigateur, même hors connexion.

## 4. Premiers réglages conseillés

1. **Réglages → Sécurité** : activez un code PIN.
2. **Réglages → Données** : faites une première **sauvegarde chiffrée** et rangez le fichier `.mcbak` hors de l'appareil.
3. Notez le mot de passe de sauvegarde ailleurs : il ne peut pas être récupéré.

## Dépannage

| Problème | Piste |
|---|---|
| Le bouton « Installer » n'apparaît pas | L'adresse doit être en https, et l'application ne doit pas être déjà installée. Sur iPhone, utilisez le menu Partager de Safari. |
| Je ne vois pas la dernière version | Fermez complètement l'application et rouvrez-la. Si besoin, incrémentez `VERSION` dans `sw.js` et redéployez. |
| « Hors ligne » alors que j'ai du réseau | Rechargez la page. Vérifiez que `SUPABASE_URL` est correcte et que le projet Supabase n'est pas en pause (offre gratuite). |
| « E-mail ou mot de passe incorrect » | Si la confirmation par e-mail est activée, cliquez d'abord sur le lien reçu. |
| Le lien « mot de passe oublié » ouvre une mauvaise page | Vérifiez *Authentication → URL Configuration* (étape 2.5). |
| Erreur à l'envoi d'un fichier | Relancez `supabase/setup.sql` (politiques du bucket) et vérifiez que le fichier fait moins de 20 Mo. |
| J'ai oublié mon code PIN | Sur l'écran de verrouillage, « Code oublié ? » efface les données de l'appareil. Les documents synchronisés reviennent à la reconnexion. |
| Code PIN indisponible | Le verrouillage exige `https` (ou `localhost`). |
