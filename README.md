# MercatoTS4A

**La plateforme de formation d'équipes pour les projets finaux TS4A.**

MercatoTS4A est une application Ruby on Rails qui permet aux participants de la formation TS4A de proposer des projets finaux, de constituer leurs équipes et de gérer le cycle de vie complet du mercato — de la soumission à la validation, jusqu'au verrouillage de l'équipe.

---

## Fonctionnalités

- **Authentification complète** via Devise (inscription, connexion, réinitialisation de mot de passe)
- **Gestion des projets** : créer, éditer, soumettre, valider et verrouiller un projet
- **Système de candidatures** : rejoindre ou quitter un projet, accepter/refuser des candidats
- **Asset Pipeline** : CSS/JS compilés, minifiés et fingerprints en production via Sprockets
- **Active Storage** : upload d'images de couverture et de documents (redimensionnement à la volée)
- **Recherche & Filtres** via Ransack
- **Pagination** via Pagy
- **Design responsive** Bootstrap 5 + Font Awesome 6

---

## Stack technique

| Couche | Technologie |
|---|---|
| Framework | Ruby on Rails 7.1 |
| Base de données | SQLite3 (dev) / PostgreSQL (prod) |
| Authentification | Devise |
| Assets | Sprockets / Asset Pipeline + SCSS |
| Fichiers | Active Storage + ImageProcessing (libvips) |
| Frontend | Bootstrap 5, Font Awesome 6, jQuery |
| Recherche | Ransack |
| Pagination | Pagy |
| Tests | RSpec + FactoryBot + Faker |

---

## Structure du projet

```
mercato-ts4a/
├── app/
│   ├── assets/
│   │   ├── javascripts/
│   │   │   └── application.js          # Point d'entrée JS (Asset Pipeline)
│   │   └── stylesheets/
│   │       ├── application.scss        # Point d'entrée CSS (importe tout)
│   │       ├── _variables.scss         # Variables Bootstrap & custom
│   │       ├── components/             # Styles des composants réutilisables
│   │       └── pages/                  # Styles spécifiques aux pages
│   ├── controllers/
│   │   ├── application_controller.rb   # Controller parent (auth, erreurs)
│   │   ├── projects_controller.rb      # CRUD projets + lock/validate
│   │   ├── memberships_controller.rb   # Candidatures (rejoindre/quitter)
│   │   └── pages_controller.rb         # Page d'accueil
│   ├── models/
│   │   ├── user.rb                     # Modèle utilisateur (Devise + Active Storage)
│   │   ├── project.rb                  # Modèle projet (Active Storage, enums, scopes)
│   │   └── membership.rb               # Table de jointure users ↔ projects
│   └── views/
│       ├── layouts/application.html.erb
│       ├── pages/home.html.erb
│       ├── projects/                   # Vues CRUD + partiel _form + _project_card
│       └── shared/                     # Navbar, footer, flash messages
├── config/
│   ├── routes.rb                       # Toutes les routes de l'application
│   ├── database.yml                    # Config BDD par environnement
│   ├── storage.yml                     # Config Active Storage (local/S3/Cloudinary)
│   └── environments/development.rb     # Config développement
├── db/
│   ├── migrate/                        # Migrations de BDD
│   └── seeds.rb                        # Données de test
└── Gemfile                             # Dépendances Ruby
```

---

## Prérequis

Avant de commencer, assurez-vous d'avoir installé :

- **Ruby** `>= 3.2.2` — [rbenv](https://github.com/rbenv/rbenv) ou [RVM](https://rvm.io/) recommandé
- **Bundler** `>= 2.4` — `gem install bundler`
- **Node.js** `>= 18` (requis par Sprockets/Asset Pipeline)
- **libvips** ou **ImageMagick** (requis par Active Storage pour le redimensionnement)
  - macOS : `brew install vips`
  - Ubuntu/Debian : `sudo apt-get install libvips-dev`
  - Windows : installez [libvips pour Windows](https://www.libvips.org/install.html)

---

## Installation et démarrage avec VS Code

### 1. Cloner le repository

```bash
git clone https://github.com/VOTRE-USERNAME/mercato-ts4a.git
cd mercato-ts4a
```

### 2. Ouvrir dans VS Code

```bash
code .
```

### 3. Ouvrir un terminal intégré VS Code

`Ctrl + `` ` ` (backtick) ou via le menu **Terminal → Nouveau terminal**

### 4. Installer les dépendances Ruby

```bash
bundle install
```

> Si vous n'avez pas Bundler : `gem install bundler` puis relancez `bundle install`

### 5. Créer et migrer la base de données

```bash
# Crée la BDD SQLite, exécute toutes les migrations et insère les données de test
rails db:create db:migrate db:seed
```

### 6. Démarrer le serveur de développement

```bash
rails server
# ou raccourci :
rails s
```

### 7. Ouvrir l'application dans le navigateur

Rendez-vous sur **[http://localhost:3000](http://localhost:3000)**

Comptes de test disponibles après `db:seed` :
- **Admin** : `admin@ts4a.com` / `password123`
- **Participant** : voir la sortie console après `db:seed`

---

## Extensions VS Code recommandées

Installez ces extensions pour une expérience de développement Rails optimale :

### Indispensables

| Extension | ID | Utilité |
|---|---|---|
| **Ruby LSP** | `Shopify.ruby-lsp` | Autocomplétion, navigation et diagnostics Ruby (officiel Shopify) |
| **ERB Formatter/Beautify** | `aliariff.vscode-erb-beautify` | Formatte automatiquement les fichiers `.html.erb` |
| **Rails** | `bung87.rails` | Navigation rapide entre models/controllers/views (`Alt+M`, `Alt+C`, `Alt+V`) |
| **endwise** | `kaiwood.endwise` | Ajoute automatiquement `end` en Ruby |

### Fortement recommandées

| Extension | ID | Utilité |
|---|---|---|
| **GitLens** | `eamodio.gitlens` | Historique Git inline, blame, comparaison de branches |
| **Prettier** | `esbenp.prettier-vscode` | Formatage automatique CSS/SCSS/JS/JSON |
| **SCSS IntelliSense** | `mrmlnc.vscode-scss` | Autocomplétion et navigation dans les fichiers SCSS |
| **Auto Rename Tag** | `formulahendry.auto-rename-tag` | Renomme automatiquement la balise HTML fermante |
| **DotENV** | `mikestead.dotenv` | Coloration syntaxique des fichiers `.env` |
| **SQLite Viewer** | `qwtel.sqlite-viewer` | Visualise le contenu des fichiers `.sqlite3` directement dans VS Code |
| **Thunder Client** | `rangav.vscode-thunder-client` | Client HTTP intégré pour tester les routes de l'API |

### Installation rapide (toutes en une commande)

Copiez-collez cette commande dans votre terminal VS Code :

```bash
code --install-extension Shopify.ruby-lsp && \
code --install-extension aliariff.vscode-erb-beautify && \
code --install-extension bung87.rails && \
code --install-extension kaiwood.endwise && \
code --install-extension eamodio.gitlens && \
code --install-extension esbenp.prettier-vscode && \
code --install-extension mrmlnc.vscode-scss && \
code --install-extension formulahendry.auto-rename-tag && \
code --install-extension mikestead.dotenv && \
code --install-extension qwtel.sqlite-viewer
```

---

## Commandes Rails utiles

```bash
# Lancer les tests
bundle exec rspec

# Créer une nouvelle migration
rails generate migration NomDeLaMigration

# Appliquer les migrations en attente
rails db:migrate

# Remettre la BDD à zéro et repeupler
rails db:reset db:seed

# Ouvrir la console Rails (REPL avec accès aux modèles)
rails console
# ou
rails c

# Voir toutes les routes de l'application
rails routes

# Précompiler les assets (simulation production)
RAILS_ENV=production rails assets:precompile

# Supprimer les assets compilés
rails assets:clobber
```

---

## Asset Pipeline — Concepts clés

Ce projet utilise l'**Asset Pipeline** de Rails (Sprockets) pour gérer les fichiers CSS et JavaScript :

- **Développement** : chaque fichier est servi séparément (débogage facile)
- **Production** : tous les fichiers sont concaténés, minifiés et fingerprints (`application-abc123.css`)
- **Fingerprinting** : le hash MD5 dans le nom de fichier invalide le cache navigateur automatiquement
- **Point d'entrée** : `app/assets/stylesheets/application.scss` et `app/assets/javascripts/application.js`

## Active Storage — Concepts clés

Active Storage gère les uploads de fichiers sans plugin externe :

- **Config** : `config/storage.yml` définit le service (local en dev, S3 en prod)
- **Modèle** : `has_one_attached :avatar` ou `has_many_attached :documents`
- **Variantes** : `cover_image.variant(resize_to_fill: [300, 200])` redimensionne à la volée
- **Stockage local** : fichiers dans `storage/` (dev) ou `tmp/storage/` (test)

---

## Déploiement en production

### Sur Render (recommandé)

```bash
# 1. Créer un compte sur render.com
# 2. Créer un nouveau Web Service
# 3. Connecter votre repository GitHub
# 4. Configurer :
#    - Build Command : bundle install && rails assets:precompile && rails db:migrate
#    - Start Command : bundle exec puma -C config/puma.rb
# 5. Ajouter les variables d'environnement :
#    - DATABASE_URL (fourni par Render PostgreSQL)
#    - RAILS_MASTER_KEY (contenu de config/master.key)
#    - RAILS_ENV=production
```

---

## Contribution

1. Forkez le projet
2. Créez une branche (`git checkout -b feature/ma-fonctionnalite`)
3. Committez vos changements (`git commit -m 'feat: ajouter ma fonctionnalité'`)
4. Poussez la branche (`git push origin feature/ma-fonctionnalite`)
5. Ouvrez une Pull Request

---

## Licence

Ce projet est réalisé dans le cadre de la formation **ETP4A** Semaine 7, Jour 4.
