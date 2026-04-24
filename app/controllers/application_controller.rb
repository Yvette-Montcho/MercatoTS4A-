# app/controllers/application_controller.rb — controller parent de toute l'application
# Tous les autres controllers héritent de celui-ci → les méthodes ici sont disponibles partout

class ApplicationController < ActionController::Base
  # ─── Sécurité CSRF ────────────────────────────────────────────────────────
  # Protège tous les formulaires contre les attaques CSRF (Cross-Site Request Forgery)
  # Rails génère un token unique par session et le vérifie à chaque requête POST/PATCH/DELETE
  protect_from_forgery with: :exception

  # ─── Authentification globale ──────────────────────────────────────────────
  # before_action → exécute authenticate_user! avant chaque action de chaque controller
  # Redirige vers la page de connexion si l'utilisateur n'est pas connecté
  # :except → exclut les pages publiques qui n'ont pas besoin d'authentification
  before_action :authenticate_user!, except: [:home]

  # ─── Configuration Devise ─────────────────────────────────────────────────
  # before_action → configure les paramètres autorisés par Devise pour les formulaires
  # Devise par défaut n'accepte que email/password, on ajoute nos champs personnalisés
  before_action :configure_permitted_parameters, if: :devise_controller?

  # ─── Paramètres Pagy (pagination) ─────────────────────────────────────────
  # Inclut le helper Pagy dans tous les controllers pour paginer les collections
  include Pagy::Backend

  # ─── Gestion des erreurs globales ─────────────────────────────────────────
  # rescue_from → intercepte les erreurs de type "ressource non trouvée" (404)
  # ActiveRecord::RecordNotFound est levée quand find() ne trouve rien en BDD
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  # rescue_from → intercepte les erreurs d'autorisation (403 Forbidden)
  rescue_from ActionPolicy::Unauthorized, with: :not_authorized if defined?(ActionPolicy)

  private

  # ─── Méthodes privées (disponibles dans tous les controllers via héritage) ─

  # Configure les paramètres autorisés lors de l'inscription (sign_up) Devise
  # Sans ça, Rails bloquerait les champs personnalisés (first_name, last_name) par sécurité
  def configure_permitted_parameters
    # Paramètres autorisés à la création du compte (inscription)
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :bio])

    # Paramètres autorisés lors de la mise à jour du compte (profil)
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name, :bio, :avatar])
  end

  # Affiche une page 404 propre quand une ressource n'est pas trouvée
  # Plus convivial que la page d'erreur Rails par défaut
  def record_not_found
    # Retourne le status HTTP 404 avec un message clair
    render file: Rails.root.join("public/404.html"), status: :not_found, layout: false
  end

  # Redirige vers l'accueil avec un message d'erreur si l'action est interdite
  # Appelé quand ActionPolicy lève une erreur d'autorisation
  def not_authorized
    # flash[:alert] → message temporaire affiché une seule fois à l'utilisateur
    flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."

    # Redirige vers la page précédente ou l'accueil si pas d'historique
    redirect_back(fallback_location: root_path)
  end
end
