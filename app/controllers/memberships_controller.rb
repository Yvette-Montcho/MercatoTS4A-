# app/controllers/memberships_controller.rb — gère les candidatures aux projets du mercato
# Permet à un participant de rejoindre ou quitter un projet

class MembershipsController < ApplicationController
  # ─── Filtres (before_action) ──────────────────────────────────────────────
  # Charge le projet parent depuis l'URL (imbrication : /projects/:project_id/memberships)
  # Utilisé par toutes les actions car memberships est une ressource imbriquée
  before_action :set_project

  # ─── POST /projects/:project_id/memberships ───────────────────────────────
  # Crée une nouvelle candidature : l'utilisateur connecté rejoint le projet
  def create
    # Vérifie que le projet accepte encore des candidatures
    unless @project.open_for_applications?
      flash[:alert] = "Ce projet n'accepte plus de candidatures (équipe complète ou non validé)."
      return redirect_to @project
    end

    # Vérifie que l'utilisateur n'est pas déjà membre ou candidat
    if current_user.member_of?(@project)
      flash[:alert] = "Vous êtes déjà membre ou candidat de ce projet."
      return redirect_to @project
    end

    # Vérifie que le porteur du projet ne peut pas candidater à son propre projet
    if @project.owner == current_user
      flash[:alert] = "Vous êtes déjà le porteur de ce projet."
      return redirect_to @project
    end

    # Crée la membership avec l'utilisateur connecté et le projet parent
    @membership = Membership.new(
      user: current_user,    # L'utilisateur qui candidate
      project: @project,     # Le projet visé
      membership_status: :pending  # Statut initial : en attente d'acceptation
    )

    if @membership.save
      # Notifie l'utilisateur que sa candidature a bien été envoyée
      flash[:notice] = "Votre candidature a été envoyée à #{@project.owner.full_name} !"
      redirect_to @project
    else
      # Affiche les erreurs de validation si la candidature échoue
      flash[:alert] = @membership.errors.full_messages.join(", ")
      redirect_to @project
    end
  end

  # ─── DELETE /projects/:project_id/memberships/:id ─────────────────────────
  # Supprime une candidature : l'utilisateur quitte le projet ou retire sa candidature
  def destroy
    # Cherche la membership à supprimer parmi celles du projet
    @membership = @project.memberships.find(params[:id])

    # Vérifie que seul le concerné (membre) ou le porteur peut supprimer la membership
    unless @membership.user == current_user || @project.owner == current_user || current_user.admin?
      flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
      return redirect_to @project
    end

    # Supprime définitivement la membership de la BDD
    @membership.destroy

    # Message différent selon qui a supprimé la membership
    if @membership.user == current_user
      # L'utilisateur lui-même a quitté le projet
      flash[:notice] = "Vous avez quitté le projet #{@project.title}."
    else
      # Le porteur a retiré un membre de son équipe
      flash[:notice] = "#{@membership.user.full_name} a été retiré de l'équipe."
    end

    # Redirige vers la page de détail du projet après la suppression
    redirect_to @project
  end

  private

  # ─── Méthodes privées ─────────────────────────────────────────────────────

  # Charge le projet parent depuis l'URL imbriquée (/projects/:project_id/...)
  # Garantit qu'on travaille toujours dans le contexte du bon projet
  def set_project
    # Utilise project_id (et non id) car memberships est imbriqué dans projects
    @project = Project.find(params[:project_id])
  end
end
