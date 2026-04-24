# Gemfile — liste toutes les dépendances (gems) de l'application Rails
# Ce fichier est lu par Bundler pour installer les bonnes versions des gems

# Source officielle de RubyGems pour télécharger les gems
source "https://rubygems.org"

# Version de Ruby requise pour ce projet
ruby "3.2.2"

# ─── Framework principal ───────────────────────────────────────────────────────

# Rails 7 : framework web MVC qui structure toute l'application
gem "rails", "~> 7.1.0"

# ─── Base de données ──────────────────────────────────────────────────────────

# SQLite3 : base de données légère parfaite pour le développement local
gem "sqlite3", "~> 1.4"

# ─── Serveur web ──────────────────────────────────────────────────────────────

# Puma : serveur HTTP multi-thread intégré à Rails 7 par défaut
gem "puma", ">= 5.0"

# ─── Asset Pipeline ───────────────────────────────────────────────────────────

# Sprockets-rails : intègre Sprockets (Asset Pipeline) dans Rails
# Sprockets concatène, minifie et fingerprinte CSS/JS en production
gem "sprockets-rails"

# SASS pour Rails : permet d'écrire du CSS avec variables, imbrication, mixins
gem "sass-rails", ">= 6"

# Uglifier : minifie (compresse) les fichiers JavaScript en production
gem "uglifier", ">= 1.3.0"

# Bootstrap 5 via gem : framework CSS/JS pour un design responsive professionnel
gem "bootstrap", "~> 5.3"

# Font Awesome : bibliothèque d'icônes vectorielles (via asset pipeline)
gem "font-awesome-sass", "~> 6.4"

# jQuery : bibliothèque JavaScript facilitant la manipulation du DOM
gem "jquery-rails"

# ─── Active Storage ───────────────────────────────────────────────────────────

# Image Processing : requis par Active Storage pour redimensionner les images
# Utilise libvips ou ImageMagick en arrière-plan
gem "image_processing", ">= 1.2"

# ─── Authentification ─────────────────────────────────────────────────────────

# Devise : gem d'authentification complète (inscription, connexion, mot de passe)
gem "devise"

# ─── Utilitaires ──────────────────────────────────────────────────────────────

# Jbuilder : génère des réponses JSON depuis des vues Ruby (API JSON)
gem "jbuilder"

# Bootsnap : réduit le temps de démarrage de Rails en mettant en cache les fichiers
gem "bootsnap", require: false

# Pagy : gem de pagination légère et rapide pour les listes
gem "pagy", "~> 6.0"

# Simple Form : simplifie la création de formulaires HTML avec Bootstrap
gem "simple_form"

# Ransack : gem de recherche et filtrage avancé pour ActiveRecord
gem "ransack"

# ─── Environnement de développement et test ───────────────────────────────────

group :development, :test do
  # Pry-byebug : débogueur interactif pour inspecter le code pas à pas
  gem "pry-byebug"

  # RSpec-Rails : framework de tests BDD pour Rails
  gem "rspec-rails", "~> 6.0"

  # Factory Bot : crée des objets de test facilement (fixtures alternatives)
  gem "factory_bot_rails"

  # Faker : génère des données factices réalistes pour les seeds et tests
  gem "faker"
end

group :development do
  # Web Console : console interactive dans le navigateur en cas d'erreur Rails
  gem "web-console"

  # Rubocop-Rails : analyseur de code statique pour respecter les conventions Ruby/Rails
  gem "rubocop-rails", require: false
end

group :test do
  # Capybara : simule les interactions utilisateur dans les tests d'intégration
  gem "capybara"

  # Selenium-Webdriver : pilote un vrai navigateur pour les tests système
  gem "selenium-webdriver"
end

group :production do
  # PostgreSQL : base de données robuste recommandée pour la production (Heroku, Render)
  gem "pg"
end
