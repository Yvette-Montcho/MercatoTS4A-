# app/controllers/pages_controller.rb — gère les pages statiques de l'application
# Page d'accueil, mentions légales, à propos, etc.

class PagesController < ApplicationController
  # ─── Filtres (before_action) ──────────────────────────────────────────────
  # La page d'accueil est accessible sans être connecté (override du before_action global)
  skip_before_action :authenticate_user!, only: [:home]

  # ─── GET / ────────────────────────────────────────────────────────────────
  # Page d'accueil du mercato : présente le concept et les projets en vedette
  def home
    # Charge les 6 projets validés les plus récents pour la section "À la une"
    # includes évite les requêtes N+1 en chargeant owner et members en une seule requête
    @featured_projects = Project.public_projects.recent.limit(6).includes(:owner, :members)

    # Compte le nombre total de projets disponibles (pour l'affichage statistique)
    @total_projects = Project.public_projects.count

    # Compte le nombre total de participants inscrits sur la plateforme
    @total_participants = User.count

    # Compte le nombre de projets avec des places encore disponibles
    @open_projects_count = Project.open.count
  end
end
