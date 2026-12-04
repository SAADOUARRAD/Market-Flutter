
# MARKET — Intelligent Fashion Marketplace

## 1. Présentation du projet

Market est une application de marketplace intelligente dédiée
à la consultation, à l'achat simulé et à l'ajout de vêtements.

Ce projet a été réalisé dans le cadre du TP2 de développement
mobile MIAGE – EMSI.

L'application combine le développement multiplateforme,
les services cloud et l'intelligence artificielle afin
d'offrir une expérience utilisateur moderne, intuitive
et sécurisée.

Sa particularité est l'intégration d'un modèle de vision
par ordinateur capable de déterminer automatiquement
la catégorie d'un vêtement à partir de son image.

## 2. Auteur

- Étudiant : Saad OUARRAD
- Établissement : EMSI Casablanca
- Projet : TP2 – Développement mobile
- Année universitaire : 2026-2027

## 3. Fonctionnalités réalisées

| User Story | Fonctionnalité | Statut |
|---|---|---|
| US1 | Authentification utilisateur | Réalisée |
| US2 | Consultation du catalogue | Réalisée |
| US3 | Consultation du détail et ajout au panier | Réalisée |
| US4 | Consultation et suppression des articles du panier | Réalisée |
| US5 | Consultation et modification du profil | Réalisée |
| US6 | Ajout intelligent de vêtements avec classification IA | Réalisée |

### US1 — Authentification

- Connexion avec identifiant et mot de passe.
- Authentification via Firebase Authentication.
- Validation des champs obligatoires.
- Gestion des identifiants incorrects.
- Masquage et affichage du mot de passe.

### US2 — Catalogue de vêtements

- Affichage dynamique des vêtements depuis Cloud Firestore.
- Affichage des images, titres, tailles et prix.
- Recherche de vêtements.
- Filtrage par catégorie.
- Navigation entre Acheter, Panier et Profil.
- Interface responsive.

### US3 — Détail d'un vêtement

- Affichage de l'image du vêtement.
- Affichage du titre, de la catégorie, de la marque,
  de la taille et du prix.
- Ajout au panier de l'utilisateur connecté.
- Confirmation visuelle après ajout.
- Retour au catalogue.

### US4 — Panier

- Panier individuel pour chaque utilisateur.
- Affichage des articles ajoutés.
- Calcul automatique du montant total.
- Suppression d'un article.
- Actualisation dynamique des données.

### US5 — Profil utilisateur

- Consultation des informations personnelles.
- Identifiant non modifiable.
- Modification sécurisée du mot de passe.
- Modification de la date de naissance.
- Modification de l'adresse, du code postal et de la ville.
- Validation et sauvegarde dans Firestore.
- Déconnexion.

### US6 — Ajout intelligent de vêtements

- Sélection d'une image depuis la galerie.
- Prévisualisation de l'image.
- Classification automatique par intelligence artificielle.
- Affichage de la catégorie prédite.
- Affichage du score de confiance du modèle.
- Catégorie non modifiable manuellement.
- Saisie du titre, de la marque, de la taille et du prix.
- Compression de l'image avant sauvegarde.
- Enregistrement dans Cloud Firestore.
- Actualisation du catalogue.

## 4. Technologies utilisées

### Frontend

- Flutter 3.47.6
- Dart 3.13.5
- Material Design 3
- Google Fonts
- Flutter Animate
- Shimmer
- Image Picker

### Backend

- Python 3.12.10
- FastAPI 0.165.1
- Uvicorn 0.55.0
- API REST

### Base de données et authentification

- Firebase Authentication
- Cloud Firestore
- Firebase Security Rules

### Intelligence artificielle

- CLIP — Contrastive Language-Image Pre-training
- Modèle : openai/clip-vit-base-patch32
- PyTorch 2.15.0 CPU
- Torchvision 0.29.2 CPU
- Hugging Face Transformers 5.26.0
- Pillow 13.0.0

## 5. Architecture générale

L'application repose sur une architecture modulaire
séparant la présentation, la logique applicative,
l'accès aux données et le service d'intelligence artificielle.

```mermaid
flowchart TD
    U[Utilisateur] --> F[Application Flutter]

    F --> UI[Écrans et Widgets]
    UI --> S[Couche Services]

    S --> A[Firebase Authentication]
    S --> D[Cloud Firestore]
    S --> I[Service IA]

    I -->|HTTP REST - Image| API[Backend FastAPI]
    API --> C[Modèle CLIP]
    C -->|Catégorie et score| API
    API -->|Réponse JSON| I
```

Firebase Authentication assure l'identification des
utilisateurs.

Cloud Firestore assure la persistance des vêtements,
des profils et des paniers.

Le backend FastAPI expose un service de classification
d'images indépendant de l'interface Flutter.

## 6. Structure du projet

```text
market/
|
|-- lib/
|   |-- main.dart
|   |-- firebase_options.dart
|   |
|   |-- models/
|   |   |-- clothing.dart
|   |   |-- cart_item.dart
|   |   |-- user_profile.dart
|   |
|   |-- screens/
|   |   |-- login_screen.dart
|   |   |-- main_screen.dart
|   |   |-- shop_screen.dart
|   |   |-- clothing_detail_screen.dart
|   |   |-- cart_screen.dart
|   |   |-- profile_screen.dart
|   |   |-- add_clothing_screen.dart
|   |
|   |-- services/
|   |   |-- auth_service.dart
|   |   |-- clothing_service.dart
|   |   |-- cart_service.dart
|   |   |-- profile_service.dart
|   |   |-- ai_service.dart
|   |   |-- image_service.dart
|   |
|   |-- theme/
|   |   |-- app_theme.dart
|   |
|   |-- widgets/
|       |-- clothing_card.dart
|       |-- clothing_image.dart
|
|-- backend/
|   |-- main.py
|   |-- classifier.py
|   |-- requirements.txt
|
|-- android/
|-- ios/
|-- web/
|-- linux/
|-- macos/
|-- windows/
|-- firebase.json
|-- pubspec.yaml
|-- pubspec.lock
|-- .gitignore
|-- README.md
```

### Responsabilités des différentes couches

- Models : représentation des données métier.
- Screens : interfaces utilisateur.
- Services : logique applicative et communication externe.
- Widgets : composants graphiques réutilisables.
- Theme : centralisation de l'identité visuelle.
- Backend : traitement des images et classification IA.

## 7. Modèle de données Firestore

```text
Cloud Firestore
|
|-- users/
|   |-- {userId}/
|       |-- login
|       |-- email
|       |-- birthday
|       |-- address
|       |-- postalCode
|       |-- city
|       |
|       |-- cart/
|           |-- {itemId}/
|               |-- clothingId
|               |-- title
|               |-- category
|               |-- brand
|               |-- size
|               |-- price
|               |-- imageUrl
|               |-- quantity
|
|-- clothes/
    |-- {clothingId}/
        |-- title
        |-- category
        |-- brand
        |-- size
        |-- price
        |-- imageUrl
        |-- createdBy
        |-- createdAt
```

Les paniers sont stockés dans des sous-collections propres
à chaque utilisateur, ce qui permet d'isoler leurs données.

Les nouvelles images sont compressées puis enregistrées
sous forme de données JPEG encodées en Base64.

## 8. Intelligence artificielle

### 8.1. Présentation du modèle

Le modèle utilisé est CLIP, un modèle multimodal pré-entraîné
capable d'associer des images à des descriptions textuelles.

Le projet utilise une approche de classification zero-shot,
sans entraînement supplémentaire sur un jeu de données
spécifique au projet.

Le modèle compare l'image fournie avec plusieurs descriptions
textuelles correspondant aux catégories de vêtements.

### 8.2. Catégories disponibles

- Haut
- Pantalon
- Short
- Veste
- Robe
- Jupe
- Chaussures
- Accessoire

### 8.3. Processus de classification

```mermaid
flowchart TD
    A[Sélection de l'image] --> B[Envoi au backend FastAPI]
    B --> C[Prétraitement de l'image]
    C --> D[Analyse par CLIP]
    D --> E[Comparaison avec les 8 catégories]
    E --> F[Calcul des scores]
    F --> G[Sélection de la meilleure catégorie]
    G --> H[Réponse JSON]
    H --> I[Affichage automatique dans Flutter]
    I --> J[Validation par utilisateur]
    J --> K[Enregistrement dans Firestore]
```

### 8.4. API REST

| Méthode | Endpoint | Description |
|---|---|---|
| GET | / | Informations sur le service |
| GET | /health | Vérification de la disponibilité du modèle |
| POST | /classify | Classification d'une image |

Documentation interactive Swagger :

http://127.0.0.1:8000/docs

### 8.5. Résultats expérimentaux

| Image testée | Catégorie prédite | Score de confiance | Résultat |
|---|---|---|---|
| Pantalon | Pantalon | 99,12 % | Correct |
| Sac à main | Accessoire | 99,48 % | Correct |
| Baskets | Chaussures | 98,56 % | Correct |
| Veste en cuir | Veste | 99,75 % | Correct |

Bilan :

- Nombre d'images testées : 4
- Nombre de classifications correctes : 4
- Score moyen de confiance : 99,23 %

Ces résultats illustrent le fonctionnement du modèle
sur quatre exemples. Ils ne constituent pas une mesure
de précision globale sur un jeu de données représentatif.

## 9. Installation et exécution

### 9.1. Prérequis

- Git
- Flutter SDK 3.47.6
- Dart SDK 3.13.5
- Python 3.12
- Microsoft Edge pour la version Web
- Connexion Internet

### 9.2. Récupération du projet

Cloner le dépôt GitHub, puis ouvrir un terminal
dans le dossier market.

### 9.3. Installation des dépendances Flutter

```powershell
flutter pub get
```

### 9.4. Configuration du backend IA

Depuis la racine du projet :

```powershell
cd backend
py -3.12 -m venv .venv
```

Installation des dépendances :

```powershell
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

### 9.5. Démarrage du backend

Depuis le dossier backend :

```powershell
.\.venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8000
```

Lors du premier démarrage, le modèle CLIP est téléchargé
automatiquement depuis Hugging Face.

Cette opération nécessite une connexion Internet et peut
prendre plusieurs minutes.

Attendre le chargement complet du modèle avant de lancer
la classification depuis Flutter.

Vérification du serveur :

http://127.0.0.1:8000/health

### 9.6. Démarrage de Flutter

Ouvrir un deuxième terminal à la racine du projet :

```powershell
flutter run -d edge
```

Laisser le serveur FastAPI actif pendant l'utilisation
de la fonctionnalité de classification.

### 9.7. Configuration Firebase

Le projet utilise Firebase Authentication et Cloud Firestore.

Le fichier firebase_options.dart contient la configuration
cliente du projet Firebase market-tp2.

L'utilisation de l'environnement de démonstration nécessite
que les services Firebase et les comptes de test restent actifs.

Aucune clé privée de compte de service Firebase ne doit
être publiée dans le dépôt.

## 10. Comptes utilisateurs de démonstration

Les deux comptes suivants permettent de tester l'application.

| Identifiant | Mot de passe |
|---|---|
| user1 | Market2026Test1! |
| user2 | Market2026Test2! |

Ces comptes sont exclusivement destinés à la démonstration
académique.

Les deux utilisateurs possèdent les mêmes fonctionnalités,
mais disposent de profils et de paniers indépendants.

## 11. Sécurité

Les mécanismes suivants ont été mis en place :

- Authentification via Firebase Authentication.
- Contrôle des accès avec Firebase Security Rules.
- Accès au profil limité à son propriétaire.
- Isolation des paniers entre les utilisateurs.
- Catalogue accessible aux utilisateurs authentifiés.
- Validation des données avant enregistrement.
- Contrôle du type et de la taille des images.
- Exclusion des environnements virtuels et fichiers sensibles
  du dépôt Git.

Le backend IA est destiné à une utilisation locale dans
le cadre de ce projet académique.

## 12. Interface utilisateur et expérience utilisateur

Une identité visuelle cohérente a été développée autour
d'un design moderne et élégant.

### Palette graphique

| Couleur | Code |
|---|---|
| Vert profond | #183C32 |
| Ivoire | #F5F3EE |
| Doré | #8A7860 |
| Champagne | #D4C4A5 |

### Éléments graphiques

- Interface responsive.
- Animations de transition.
- Cartes de vêtements personnalisées.
- Indicateurs de chargement.
- Messages de confirmation et d'erreur.
- Navigation intuitive.
- Composants graphiques réutilisables.
- Typographies Playfair Display et Manrope.

## 13. Tests et validation

Les tests fonctionnels manuels suivants ont été réalisés
sur la version Web de l'application.

| Test | Résultat |
|---|---|
| Connexion avec un compte valide | Validé |
| Connexion avec un compte inexistant | Validé |
| Validation des champs vides | Validé |
| Consultation du catalogue | Validé |
| Consultation du détail | Validé |
| Ajout au panier | Validé |
| Suppression du panier | Validé |
| Calcul du montant total | Validé |
| Modification du profil | Validé |
| Isolation des deux utilisateurs | Validé |
| Déconnexion | Validé |
| Classification automatique | Validé |
| Enregistrement d'un vêtement | Validé |
| Affichage du nouveau vêtement | Validé |

### Analyse statique Flutter

Commande :

```powershell
flutter analyze
```

Résultat :

```text
No issues found!
```

### Vérification des dépendances Python

Commande :

```powershell
python -m pip check
```

Résultat :

```text
No broken requirements found.
```

## 14. Fonctionnalités non réalisées et limites

Les six User Stories prévues ont été implémentées.

Les fonctionnalités suivantes ne font pas partie
du périmètre actuel :

- Paiement en ligne.
- Gestion des commandes et livraisons.
- Tableau de bord administrateur.
- Publication du backend IA sur un serveur distant.

La validation fonctionnelle a principalement été réalisée
sur Microsoft Edge. L'exécution Android reste à valider.

La classification IA a été testée sur quatre catégories.
Une évaluation sur un jeu de données plus important serait
nécessaire pour mesurer ses performances globales.

L'utilisation du stockage Base64 constitue un choix adapté
à cette démonstration académique. Un stockage d'objets dédié
serait préférable pour une application en production.

Les tests réalisés sont manuels. Une suite de tests
automatisés constitue une perspective d'amélioration.

## 15. Perspectives d'amélioration

- Déploiement du backend IA dans le cloud.
- Stockage des images dans un service dédié.
- Recommandation personnalisée de vêtements.
- Recherche visuelle par similarité d'images.
- Ajout de tests automatisés.
- Évaluation approfondie du modèle IA.

## 16. Conclusion

Market démontre l'intégration de Flutter, Firebase et
de l'intelligence artificielle au sein d'une application
multiplateforme.

Le projet couvre les six User Stories prévues, depuis
l'authentification jusqu'à l'ajout intelligent de vêtements.

L'architecture modulaire facilite la maintenance,
l'évolution et la compréhension du code.

L'intégration du modèle CLIP apporte une valeur ajoutée
en automatisant la catégorisation des vêtements.

---

**MARKET — TP2 MIAGE – EMSI | 2026-2027**
