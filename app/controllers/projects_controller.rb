# app/controllers/projects_controller.rb — gère toutes les actions CRUD sur les projets
# Contrôle l'affichage, la création, l'édition et la suppression des projets du mercato

class ProjectsController < ApplicationController
  # ─── Filtres (before_action) ──────────────────────────────────────────────
  # Charge le projet depuis la BDD avant les actions qui en ont besoin
  # Évite de dupliquer @project = Project.find(params[:id]) dans chaque action
  before_action :set_project, only: [:show, :edit, :update, :destroy, :lock, :validate_project]

  # Vérifie que l'utilisateur connecté est bien le porteur du projet
  # Uniquement pour les actions de modification et suppression
  before_action :require_owner!, only: [:edit, :update, :destroy, :lock]

  # Autorise les utilisateurs non connectés à voir la liste et le détail des projets
  skip_before_action :authenticate_user!, only: [:index, :show, :search]

  # ─── GET /projects ────────────────────────────────────────────────────────
  # Affiche la liste paginée de tous les projets validés du mercato
  def index
    # q → objet Ransack pour la recherche et le filtrage
    @q = Project.public_projects.ransack(params[:q])

    # Exécute la requête de recherche et tri par date décroissante
    projects = @q.result(distinct: true).recent.includes(:owner, :members)

    # pagy pagine la collection : @pagy contient les métadonnées de pagination
    # @projects contient uniquement les projets de la page courante (12 par page)
    @pagy, @projects = pagy(projects, items: 12)
  end

  # ─── GET /projects/:id ────────────────────────────────────────────────────
  # Affiche le détail complet d'un projet (description, équipe, documents)
  def show
    # @project est déjà chargé par set_project (before_action)
    # Charge les membres avec eager loading pour éviter les requêtes N+1
    @members = @project.members.includes(:owned_projects)

    # Vérifie si l'utilisateur connecté est déjà candidat/membre du projet
    @user_membership = current_user&.memberships&.find_by(project: @project)
  end

  # ─── GET /projects/new ────────────────────────────────────────────────────
  # Affiche le formulaire de création d'un nouveau projet
  def new
    # Initialise un projet vide pour le formulaire (nécessaire pour form_with)
    @project = Project.new

    # Valeur par défaut : équipe de 4 personnes
    @project.team_size = 4
  end

  # ─── POST /projects ───────────────────────────────────────────────────────
  # Enregistre le nouveau projet en BDD après soumission du formulaire
  def create
    # Initialise le projet avec les paramètres filtrés (strong parameters)
    @project = Project.new(project_params)

    # Associe automatiquement le projet à l'utilisateur connecté
    @project.owner = current_user

    # Statut initial : brouillon (le porteur peut encore modifier avant soumission)
    @project.status = :draft

    if @project.save
      # Message de succès affiché une seule fois après la redirection
      flash[:notice] = "Projet créé avec succès ! Vous pouvez maintenant soumettre votre projet."

      # Redirige vers la page de détail du projet fraîchement créé
      redirect_to @project
    else
      # En cas d'erreur de validation, réaffiche le formulaire avec les messages d'erreur
      # render :new recharge le formulaire sans perdre les données saisies
      render :new, status: :unprocessable_entity
    end
  end

  # ─── GET /projects/:id/edit ───────────────────────────────────────────────
  # Affiche le formulaire d'édition du projet (pré-rempli avec les données actuelles)
  def edit
    # @project est déjà chargé par set_project (before_action)
    # Rien d'autre à faire, la vue utilise @project directement
  end

  # ─── PATCH /projects/:id ──────────────────────────────────────────────────
  # Met à jour le projet en BDD avec les nouvelles données du formulaire
  def update
    if @project.update(project_params)
      # Notifie l'utilisateur que les modifications ont bien été enregistrées
      flash[:notice] = "Projet mis à jour avec succès !"

      # Redirige vers la page de détail du projet mis à jour
      redirect_to @project
    else
      # Réaffiche le formulaire d'édition avec les erreurs de validation
      render :edit, status: :unprocessable_entity
    end
  end

  # ─── DELETE /projects/:id ─────────────────────────────────────────────────
  # Supprime définitivement le projet et tous ses éléments associés
  def destroy
    # destroy supprime le projet ET toutes ses memberships (dependent: :destroy)
    @project.destroy

    # Informe l'utilisateur que le projet a bien été supprimé
    flash[:notice] = "Projet supprimé."

    # Redirige vers la liste des projets après suppression
    redirect_to projects_path
  end

  # ─── PATCH /projects/:id/lock ─────────────────────────────────────────────
  # Verrouille le projet : équipe complète et confirmée, prêt pour la production
  def lock
    # Vérifie que le projet est bien validé avant de le verrouiller
    unless @project.validated?
      flash[:alert] = "Vous ne pouvez verrouiller qu'un projet validé par l'équipe TS4A."
      return redirect_to @project
    end

    # Change le statut du projet de :validated à :locked
    if @project.update(status: :locked)
      flash[:notice] = "Projet verrouillé ! Votre équipe est confirmée."
      redirect_to @project
    else
      flash[:alert] = "Impossible de verrouiller le projet. Vérifiez que votre équipe est complète."
      redirect_to @project
    end
  end

  # ─── PATCH /projects/:id/validate_project ─────────────────────────────────
  # Valide un projet (accessible uniquement aux admins TS4A)
  def validate_project
    # Vérifie que l'utilisateur connecté est bien un administrateur TS4A
    unless current_user.admin?
      flash[:alert] = "Seule l'équipe TS4A peut valider un projet."
      return redirect_to @project
    end

    # Change le statut du projet de :pending à :validated
    if @project.update(status: :validated)
      flash[:notice] = "Projet validé ! Le porteur a été notifié."
      redirect_to @project
    else
      render :show, status: :unprocessable_entity
    end
  end

  # ─── GET /projects/search ─────────────────────────────────────────────────
  # Recherche des projets par mots-clés (titre, description, technologies)
  def search
    # Récupère le terme de recherche depuis les paramètres URL (?q=...)
    @query = params[:q].to_s.strip

    # Effectue la recherche via Ransack (insensible à la casse, cherche dans titre ET description)
    @projects = Project.public_projects
                       .where("title ILIKE :q OR description ILIKE :q", q: "%#{@query}%")
                       .recent

    # Pagine les résultats de recherche
    @pagy, @projects = pagy(@projects, items: 12)

    # Réutilise la vue index pour afficher les résultats
    render :index
  end

  private

  # ─── Méthodes privées ─────────────────────────────────────────────────────

  # Charge le projet depuis la BDD grâce à l'ID dans l'URL
  # raises ActiveRecord::RecordNotFound → géré par ApplicationController#record_not_found
  def set_project
    # find() lève une exception si l'ID n'existe pas → page 404 automatique
    @project = Project.find(params[:id])
  end

  # Vérifie que l'utilisateur connecté est bien le porteur du projet
  # Empêche un utilisateur de modifier le projet d'un autre
  def require_owner!
    # Redirige avec une erreur si ce n'est pas le porteur ni un admin
    unless @project.owner == current_user || current_user.admin?
      flash[:alert] = "Vous n'êtes pas autorisé à modifier ce projet."
      redirect_to @project
    end
  end

  # Strong Parameters : filtre les paramètres autorisés du formulaire
  # Protège contre l'injection de paramètres malveillants (mass assignment)
  def project_params
    # permit → liste explicitement les champs autorisés (whitelist)
    params.require(:project).permit(
      :title,          # Titre du projet
      :description,    # Description complète en Markdown
      :team_size,      # Nombre de membres souhaités (4 ou 5)
      :technologies,   # Stack technique utilisée
      :cover_image,    # Image de couverture (Active Storage)
      documents: []    # Tableau de fichiers (Active Storage has_many_attached)
    )
  end
end
