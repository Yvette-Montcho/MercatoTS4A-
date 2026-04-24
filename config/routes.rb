# config/routes.rb — définit toutes les URLs de l'application et leur mapping vers les controllers
# Chaque route associe un chemin URL + verbe HTTP à une action de controller

Rails.application.routes.draw do
  # ─── Authentification Devise ───────────────────────────────────────────────
  # devise_for génère automatiquement toutes les routes d'auth :
  # /users/sign_in, /users/sign_up, /users/sign_out, /users/password, etc.
  devise_for :users

  # ─── Page d'accueil ────────────────────────────────────────────────────────
  # Route racine : GET "/" → PagesController#home (page d'accueil du mercato)
  root to: "pages#home"

  # ─── Projets (ressource principale) ────────────────────────────────────────
  # resources génère les 7 routes RESTful CRUD pour les projets :
  # GET    /projects          → index  (liste tous les projets)
  # GET    /projects/new      → new    (formulaire de création)
  # POST   /projects          → create (enregistrement en BDD)
  # GET    /projects/:id      → show   (détail d'un projet)
  # GET    /projects/:id/edit → edit   (formulaire d'édition)
  # PATCH  /projects/:id      → update (mise à jour en BDD)
  # DELETE /projects/:id      → destroy (suppression)
  resources :projects do
    # ─── Candidatures imbriquées dans les projets ──────────────────────────
    # /projects/:project_id/memberships → routes pour rejoindre/quitter un projet
    resources :memberships, only: [:create, :destroy]

    # ─── Actions supplémentaires sur un projet spécifique ─────────────────
    member do
      # PATCH /projects/:id/lock → verrouille le projet (équipe complète)
      patch :lock

      # PATCH /projects/:id/validate_project → valide le projet (admin)
      patch :validate_project
    end

    # ─── Actions sur la collection entière de projets ─────────────────────
    collection do
      # GET /projects/search → recherche de projets par mot-clé
      get :search
    end
  end

  # ─── Profils utilisateurs ──────────────────────────────────────────────────
  # Route pour afficher le profil public d'un utilisateur
  # GET /users/:id → UsersController#show
  resources :users, only: [:show, :edit, :update]

  # ─── Routes d'administration ───────────────────────────────────────────────
  # Namespace "admin" : préfixe toutes les routes avec /admin/
  # Accessible uniquement aux utilisateurs avec rôle admin
  namespace :admin do
    # GET /admin/dashboard → Admin::DashboardController#index
    get "dashboard", to: "dashboard#index"

    # Gestion admin des projets : /admin/projects
    resources :projects, only: [:index, :update, :destroy]
  end
end
