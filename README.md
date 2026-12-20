# 📍 Endroits favoris – Application Flutter

**Cours Développement Mobile – Niveau approfondi – Activité n°2**
Flutter avancé : Caméra, Riverpod v2 (NotifierProvider), Géolocalisation Google Maps

- **Réalisé par :** *(votre nom et prénom)*
- **Modalité :** individuelle
- **Plateforme de test :** ✅ **Web (Google Chrome)** uniquement
- **Compatibilité Android :** possible (voir la section « Exécution sur Android »), mais **non testée** dans ce projet

---

## Sommaire

1. [Niveau 1 – Présentation générale](#niveau-1--présentation-générale)
2. [Niveau 2 – Technologies et packages](#niveau-2--technologies-et-packages)
3. [Niveau 3 – Architecture du projet](#niveau-3--architecture-du-projet)
4. [Niveau 4 – Explication détaillée de chaque fichier](#niveau-4--explication-détaillée-de-chaque-fichier)
5. [Niveau 5 – Fonctionnement interne (flux de données)](#niveau-5--fonctionnement-interne-flux-de-données)
6. [Installation et exécution (Web)](#installation-et-exécution-web)
7. [Exécution sur Android (possible)](#exécution-sur-android-possible)
8. [Plan de test](#plan-de-test)
9. [Limites connues et choix techniques](#limites-connues-et-choix-techniques)
10. [Améliorations possibles](#améliorations-possibles)

---

## Niveau 1 – Présentation générale

### Objectif

« Endroits favoris » est une application Flutter qui permet de **garder la liste des endroits que l'on aime**. Pour chaque endroit, l'utilisateur enregistre :

- un **nom** (ex : « Ma maison », « Mon restaurant préféré ») ;
- une **photo** prise avec la caméra ;
- sa **localisation GPS**, affichée sur une **carte Google Maps**.

### Ce que fait l'utilisateur

| Étape | Action | Résultat |
|---|---|---|
| 1 | Ouvre l'application | Il voit l'écran « Mes endroits préférés » (vide au début) |
| 2 | Appuie sur le bouton **+** | Le formulaire d'ajout s'ouvre |
| 3 | Saisit un nom | Le nom est mémorisé dans le formulaire |
| 4 | Appuie sur « Prendre une photo » | La caméra s'ouvre, la photo apparaît en aperçu |
| 5 | Appuie sur « Obtenir ma localisation » | Le GPS est lu, une mini-carte avec un marqueur s'affiche |
| 6 | Appuie sur « Enregistrer l'endroit » | L'endroit est ajouté en haut de la liste |
| 7 | Appuie sur un endroit de la liste | Il voit la page de détails : grande photo, adresse, carte |

### Les écrans de l'application

1. **Écran principal** : liste des endroits (ou message « Aucun endroit favori pour le moment »).
2. **Écran d'ajout** : trois blocs (Nom, Photo, Localisation) et le bouton d'enregistrement.
3. **Écran caméra** (version web) : affiche la webcam et un bouton pour capturer la photo.
4. **Écran de détails** : photo avec le nom, adresse et carte Google Maps.

### Design

L'application utilise Material 3 avec une identité visuelle propre : dégradé vert émeraude dans les barres du haut, fond clair, cartes blanches arrondies avec ombres, couleur d'accent orange pour les icônes de lieu. Toutes les couleurs sont regroupées dans un seul fichier (`style.dart`) pour être modifiées facilement.

---

## Niveau 2 – Technologies et packages

L'application est écrite en **Dart** avec le framework **Flutter**.

| Package | Rôle dans l'application |
|---|---|
| `uuid` | Génère un identifiant unique (UUID v4) pour chaque endroit |
| `flutter_riverpod` | Gestion d'état globale (liste des endroits) avec la syntaxe Riverpod v2 |
| `image_picker` | Prise de photo avec la caméra sur mobile ; type `XFile` utilisé pour les images sur toutes les plateformes |
| `camera` | Accès à la webcam du navigateur dans la version web |
| `geolocator` | Lecture de la position GPS (demande de permission incluse) |
| `google_maps_flutter` | Affichage des cartes Google Maps et des marqueurs |
| `geocoding` | Conversion des coordonnées en adresse lisible (installé selon le sujet, **non utilisé dans la version web**, voir les limites) |

### Concepts Flutter mis en pratique

- **StatelessWidget** : widgets sans état (liste, page de détails).
- **StatefulWidget** : widgets avec état local (prise de photo, localisation).
- **ConsumerWidget / ConsumerStatefulWidget** : widgets qui accèdent à Riverpod.
- **Callbacks** (fonctions de rappel) : communication d'un widget enfant vers son parent.
- **Riverpod v2** : `Notifier` et `NotifierProvider`, qui remplacent les anciens `StateNotifier`.
- **Navigation** : `Navigator.push` et `Navigator.pop`, avec renvoi d'une valeur (la photo de la webcam).
- **Code adaptatif** : `kIsWeb` pour choisir le comportement selon la plateforme.

---

## Niveau 3 – Architecture du projet

L'application sépare les responsabilités en quatre dossiers.

```
endroits_favoris/
├── web/
│   └── index.html                  ← contient la clé Google Maps (web)
├── android/
│   └── app/src/main/AndroidManifest.xml   ← clé et permissions (Android)
├── lib/
│   ├── main.dart                   ← point d'entrée + thème
│   ├── modele/
│   │   └── endroit.dart            ← MODÈLE : la donnée
│   ├── providers/
│   │   └── endroits_provider.dart  ← ÉTAT : la liste globale
│   ├── vue/                        ← ÉCRANS complets
│   │   ├── endroits_interface.dart
│   │   ├── ajout_endroit.dart
│   │   └── endroit_detail.dart
│   └── widgets/                    ← COMPOSANTS réutilisables
│       ├── endroits_list.dart
│       ├── image_prise.dart
│       ├── camera_ecran.dart
│       ├── image_helper.dart
│       ├── localisation_prise.dart
│       └── style.dart
└── pubspec.yaml                    ← dépendances
```

### Les couches

| Couche | Dossier | Responsabilité |
|---|---|---|
| **Modèle** | `modele/` | Décrit ce qu'est un endroit (les données) |
| **État** | `providers/` | Conserve la liste des endroits et fournit les méthodes pour la modifier |
| **Vue (écrans)** | `vue/` | Les pages complètes que l'utilisateur voit |
| **Widgets** | `widgets/` | Les morceaux d'interface réutilisables et le style |

### Schéma des dépendances

```
                 main.dart
                     │  (ProviderScope + thème)
                     ▼
          EndroitsInterface  ──────────────►  AjoutEndroit
          (écran principal)   bouton +        (formulaire)
                │   │                          │      │
      ref.watch │   │ tap sur un élément       │      │
                ▼   ▼                          ▼      ▼
        endroitsProvider ◄───────────── ImagePrise   LocalisationPrise
        (liste globale)   ref.read     (photo)       (GPS + carte)
                │          ajouter()        │
                ▼                           ▼
        EndroitsList ──────►  EndroitDetail      CameraEcran (web)
        (cartes)   tap       (photo + carte)
                │
                ▼
             Endroit  (modèle, id unique par uuid)
```

---

## Niveau 4 – Explication détaillée de chaque fichier

### `lib/modele/endroit.dart` – le modèle de données

La classe `Endroit` représente un endroit favori. Elle ne contient aucune logique d'état.

| Attribut | Type | Description |
|---|---|---|
| `id` | `String` | Identifiant unique généré automatiquement par `uuid.v4()` dans le constructeur |
| `nom` | `String` | Nom saisi par l'utilisateur |
| `image` | `XFile` | Photo prise (type compatible web et mobile) |
| `latitude`, `longitude` | `double?` | Coordonnées GPS facultatives |
| `adresse` | `String?` | Texte décrivant la position |
| `aLocalisation` | `bool` (getter) | Vrai si latitude et longitude existent ; sert à décider d'afficher la carte |

Une constante globale `uuid` (instance de `Uuid`) est déclarée avant la classe. L'`id` est initialisé via la liste d'initialisation Dart (après le `:` du constructeur).

### `lib/providers/endroits_provider.dart` – la gestion d'état

- **`EndroitsNotifier`** étend `Notifier<List<Endroit>>`.
  - `build()` : retourne l'état initial, une liste vide.
  - `ajouterEndroit(...)` : crée un `Endroit` et l'ajoute **en tête** de liste en réaffectant `state`.
  - `supprimerEndroit(id)` : retire l'endroit dont l'id correspond (méthode prête pour une future fonction de suppression).
- **`endroitsProvider`** : `NotifierProvider<EndroitsNotifier, List<Endroit>>`, créé avec `EndroitsNotifier.new`.

> L'état est **immuable** : on ne modifie jamais la liste existante, on crée toujours une nouvelle liste (`[nouvel, ...state]`). C'est ce qui permet à Riverpod de détecter le changement et de reconstruire l'interface.

### `lib/main.dart` – le point d'entrée

- `main()` lance l'application dans un `ProviderScope` (obligatoire pour que Riverpod fonctionne).
- `MonApplication` (`StatelessWidget`) retourne un `MaterialApp` avec `useMaterial3: true`, le thème de couleurs, le style des boutons et `EndroitsInterface` comme page d'accueil.

### `lib/vue/endroits_interface.dart` – l'écran principal

`ConsumerWidget` sans état local. Il utilise `ref.watch(endroitsProvider)` : à chaque ajout ou suppression, l'écran se reconstruit automatiquement. Il affiche une `AppBar` « Mes endroits préférés » avec un bouton **+** qui ouvre `AjoutEndroit`, et le widget `EndroitsList` dans le corps.

### `lib/vue/ajout_endroit.dart` – le formulaire

`ConsumerStatefulWidget` : un état local (`_nomController`, `_imageSelectionnee`, `_latitude`, `_longitude`, `_adresse`) et un accès à `ref`.

- `_surPhotoSelectionnee(XFile)` : callback reçu de `ImagePrise`.
- `_surLocalisationSelectionnee(lat, lng, adresse)` : callback reçu de `LocalisationPrise`.
- `_enregistrerEndroit()` : vérifie que le nom et la photo sont renseignés (sinon un message s'affiche), appelle `ref.read(endroitsProvider.notifier).ajouterEndroit(...)`, puis ferme la page.
- `dispose()` libère le `TextEditingController`.

### `lib/vue/endroit_detail.dart` – la page de détails

`StatelessWidget` qui reçoit un `Endroit`. Elle affiche la photo (250 px de haut) avec le nom en superposition, l'adresse si elle existe, et la carte Google Maps **uniquement si** `endroit.aLocalisation` est vrai. La carte est placée dans un `Expanded` pour occuper l'espace restant.

### `lib/widgets/endroits_list.dart` – la liste

`StatelessWidget` qui reçoit la liste en paramètre.
- Liste vide : une icône dans un cercle dégradé et un message d'invitation.
- Liste non vide : un `ListView.builder` ; chaque endroit est une carte avec sa photo, son nom et son adresse. Un appui ouvre `EndroitDetail`.

### `lib/widgets/image_prise.dart` – la prise de photo

`StatefulWidget` avec la propriété `_photoSelectionnee` (nulle au départ) et le callback `onPhotoSelectionnee`.
- **Sur le web** : ouvre l'écran `CameraEcran` (webcam) et récupère la photo.
- **Sur mobile** : utilise `ImagePicker` avec `ImageSource.camera`.
- Sans photo, un bouton s'affiche. Avec photo, l'aperçu s'affiche ; un appui permet de la reprendre.

### `lib/widgets/camera_ecran.dart` – la webcam (web)

Écran qui initialise la première caméra disponible grâce au package `camera`, affiche l'aperçu en direct (`CameraPreview`) et un bouton de capture. `takePicture()` renvoie un `XFile`, retourné à l'écran précédent par `Navigator.pop`. Les erreurs (aucune caméra, accès refusé) sont affichées à l'utilisateur.

### `lib/widgets/image_helper.dart` – affichage d'image multiplateforme

La fonction `imageProviderDe(XFile)` retourne :
- `NetworkImage` sur le web (le chemin du `XFile` est une URL de type blob) ;
- `FileImage` sur mobile (le chemin est un fichier local).

Elle évite l'usage de `File` / `Image.file` qui ne fonctionnent pas dans un navigateur.

### `lib/widgets/localisation_prise.dart` – la localisation

`StatefulWidget` avec `_latitude`, `_longitude`, `_adresse`, `_chargement` et le callback `onLocalisationSelectionnee`. La méthode `_obtenirLocalisation()` :

1. vérifie que le service de localisation est actif ;
2. vérifie et demande la permission (`checkPermission` / `requestPermission`) ;
3. lit la position avec `Geolocator.getCurrentPosition()` ;
4. construit le texte d'adresse à partir des coordonnées (`Lat …, Lng …`) ;
5. met à jour l'état et appelle le callback.

Le `build()` affiche un indicateur de chargement, la mini-carte avec marqueur et l'adresse, ou le bouton « Obtenir ma localisation ».

### `lib/widgets/style.dart` – le style

Regroupe les couleurs (`couleurPrincipale`, `couleurAccent`, `couleurFond`), le dégradé et la fonction `appBarStyle(...)` utilisée par toutes les pages pour avoir des barres du haut identiques.

---

## Niveau 5 – Fonctionnement interne (flux de données)

### Scénario complet : ajouter un endroit

```
1. L'utilisateur appuie sur "+"
   EndroitsInterface ──push──► AjoutEndroit

2. L'utilisateur prend une photo
   ImagePrise (webcam) ──► XFile
   ImagePrise.setState(_photoSelectionnee)         (aperçu local)
   ImagePrise ──callback──► AjoutEndroit._surPhotoSelectionnee

3. L'utilisateur obtient sa localisation
   LocalisationPrise ──► Geolocator ──► position
   LocalisationPrise.setState(...)                 (mini-carte)
   LocalisationPrise ──callback──► AjoutEndroit._surLocalisationSelectionnee

4. L'utilisateur appuie sur "Enregistrer"
   AjoutEndroit ──ref.read(...).ajouterEndroit()──► EndroitsNotifier
   EndroitsNotifier : state = [nouvelEndroit, ...state]
   AjoutEndroit ──pop──► retour à l'écran principal

5. Mise à jour automatique de l'interface
   ref.watch(endroitsProvider) détecte le nouvel état
   EndroitsInterface se reconstruit ──► EndroitsList affiche la nouvelle carte
```

### Pourquoi `ref.watch` d'un côté et `ref.read` de l'autre ?

- **`ref.watch`** (écran principal) : l'écran *écoute* la liste et se redessine à chaque changement.
- **`ref.read`** (bouton Enregistrer) : on *déclenche une action* ponctuelle, sans écouter.

### Pourquoi des callbacks ?

`ImagePrise` et `LocalisationPrise` gèrent leur propre affichage (état local), mais le formulaire doit connaître leurs résultats pour créer l'endroit. Le widget parent leur passe une fonction à appeler dès qu'une donnée est prête. Les widgets restent ainsi indépendants et réutilisables.

---

## Installation et exécution (Web)

### Prérequis

- Flutter SDK installé (`flutter doctor` sans erreur bloquante)
- Navigateur Google Chrome
- Sous Windows : **Mode développeur activé** (commande `start ms-settings:developers`), nécessaire pour les plugins Flutter
- Une **clé API Google Maps** (voir ci-dessous)

### 1. Obtenir la clé API Google Maps

1. Aller sur **console.cloud.google.com** et se connecter.
2. Créer (ou sélectionner) un projet.
3. **APIs & Services → Library** : activer **Maps JavaScript API** (web) et, pour Android, **Maps SDK for Android**.
4. **APIs & Services → Credentials → Create Credentials → API Key** : copier la clé.
5. Lier un compte de facturation au projet (obligatoire pour que la carte s'affiche, l'usage de ce projet reste dans le quota gratuit).

### 2. Configurer la clé (web)

Dans `web/index.html`, ajouter dans la balise `<head>` :

```html
<script src="https://maps.googleapis.com/maps/api/js?key=VOTRE_CLE_API_ICI"></script>
```

> ⚠️ La clé a volontairement été retirée du dépôt remis. Remplacez `VOTRE_CLE_API_ICI` par votre clé.

### 3. Installer et lancer

```bash
flutter pub get
flutter run -d chrome
```

### 4. Autorisations dans le navigateur

Chrome demande l'autorisation d'utiliser la **localisation** et la **caméra** : cliquer sur **Autoriser**. En cas de refus, cliquer sur le cadenas à gauche de l'adresse (`localhost`) pour réactiver. Fermer les autres applications qui utilisent la webcam (Teams, Zoom…).

---

## Exécution sur Android (possible)

Ce projet a été **testé uniquement sur le web**, mais Flutter permet de le faire tourner sur Android. Le code est déjà adapté : `image_picker` sert à la caméra sur mobile et `kIsWeb` sélectionne le bon comportement. Voici les étapes à suivre.

### 1. Clé et permissions

Dans `android/app/src/main/AndroidManifest.xml` :

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>

    <application ...>
        <activity ...> ... </activity>

        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="VOTRE_CLE_API_ICI"/>
    </application>
</manifest>
```

La clé doit venir d'un projet où **Maps SDK for Android** est activé.

### 2. Version minimale d'Android

Si la compilation échoue à cause de `minSdkVersion`, ouvrir `android/app/build.gradle` (ou `build.gradle.kts`) et définir `minSdk = 23`.

### 3. Lancer

```bash
flutter clean
flutter pub get
flutter run
```

### 4. Émulateur ou téléphone

- **Téléphone réel** : activer le mode développeur et le débogage USB ; la position GPS réelle est utilisée.
- **Émulateur** : *Extended Controls (…) → Location* → saisir une ville → **Set Location**, car la position n'est pas réelle sur un émulateur.

### 5. Adresse lisible sur Android (facultatif)

Dans la version web, l'adresse affichée correspond aux coordonnées (`Lat …, Lng …`). Sur Android, le package `geocoding`, déjà installé, permet d'obtenir une adresse lisible (ex : « Abidjan, Lagunes, Côte d'Ivoire ») avec `placemarkFromCoordinates()`. Il faut pour cela isoler l'appel dans un fichier chargé uniquement sur mobile (import conditionnel `if (dart.library.io)`), car ce package n'est pas compilable pour le web.

---

## Plan de test

Tests réalisés sur **Google Chrome (web)** :

| # | Scénario | Résultat attendu |
|---|---|---|
| 1 | Ouvrir l'application | Message « Aucun endroit favori pour le moment » |
| 2 | Appuyer sur **+** | Le formulaire s'ouvre avec trois blocs |
| 3 | Enregistrer sans nom ni photo | Message d'erreur, rien n'est ajouté |
| 4 | Saisir un nom, prendre une photo avec la webcam | Aperçu de la photo dans le formulaire |
| 5 | Reprendre une photo en touchant l'aperçu | La photo est remplacée |
| 6 | Appuyer sur « Obtenir ma localisation » (autoriser) | Indicateur de chargement, puis mini-carte avec marqueur et coordonnées |
| 7 | Appuyer sur « Enregistrer l'endroit » | Retour à la liste, le nouvel endroit est en tête |
| 8 | Ajouter un second endroit | Il apparaît **avant** le premier |
| 9 | Appuyer sur un endroit | Page de détails : photo, nom, adresse, carte avec marqueur |
| 10 | Revenir en arrière | Retour à la liste |

Tests non effectués : exécution sur émulateur ou téléphone Android.

---

## Limites connues et choix techniques

| Sujet | Explication |
|---|---|
| **Test sur le web uniquement** | L'application a été testée dans Chrome. Le code prévoit Android, mais l'exécution sur Android n'a pas été vérifiée. |
| **Pas d'adresse lisible sur le web** | Le package `geocoding` ne fonctionne pas dans un navigateur et provoque une erreur de compilation. Sur le web, l'adresse affichée correspond donc aux coordonnées GPS. |
| **Caméra sur le web** | Avec `image_picker`, un navigateur de bureau ouvre l'explorateur de fichiers au lieu de la webcam. Le package `camera` est donc utilisé sur le web pour accéder à la webcam. |
| **Type `XFile`** | `File` (de `dart:io`) n'existe pas dans un navigateur. Le type `XFile` est utilisé à la place, ce qui rend le code compatible web et mobile. |
| **Données non conservées** | Les endroits sont stockés en mémoire : ils disparaissent à la fermeture ou au rechargement de la page. |
| **Clé API** | La clé n'est pas incluse dans le ZIP pour des raisons de sécurité. |
| **Facturation Google Maps** | Un compte de facturation lié au projet est nécessaire pour afficher les cartes. |

---

## Améliorations possibles

- **Persistance locale** avec SQLite (package `sqflite`) ou `shared_preferences`, pour conserver les endroits après fermeture (recommandation du sujet). Sur le web, une base compatible comme `drift` ou `hive` serait plus adaptée.
- **Suppression** d'un endroit par balayage (`Dismissible`) en utilisant la méthode `supprimerEndroit` déjà écrite dans le provider.
- **Adresse lisible sur Android** avec `geocoding` et un import conditionnel.
- **Modification** du nom ou de la photo d'un endroit existant.
- **Recherche** d'un endroit par son nom dans la liste.
- **Mode sombre** en définissant un thème sombre dans `main.dart`.

---

## Rendu

Livrable : archive **ZIP** du projet (sans les dossiers `build/` et `.dart_tool/`, et avec la clé API retirée).