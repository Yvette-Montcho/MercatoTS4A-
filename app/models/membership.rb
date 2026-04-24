# app/models/membership.rb — table de jointure entre User et Project
# Représente la candidature/appartenance d'un participant à un projet du mercato

class Membership < ApplicationRecord
  # ─── Relations (Associations) ─────────────────────────────────────────────
  # Une membership appartient à un utilisateur (le membre qui rejoint)
  belongs_to :user

  # Une membership appartient à un projet (le projet rejoint)
  belongs_to :project

  # ─── Enums ────────────────────────────────────────────────────────────────
  # Statut de la candidature dans le workflow :
  # pending  → candidature envoyée, en attente de réponse du porteur
  # accepted → porteur a accepté le membre dans son équipe
  # declined → porteur a refusé la candidature
  enum membership_status: {
    pending: 0,
    accepted: 1,
    declined: 2
  }

  # ─── Validations ──────────────────────────────────────────────────────────
  # Un utilisateur ne peut candidater qu'une seule fois par projet
  # scope: :project → unicité vérifiée dans le contexte du projet
  validates :user_id, uniqueness: {
    scope: :project_id,
    message: "est déjà membre ou candidat de ce projet"
  }

  # ─── Callbacks ────────────────────────────────────────────────────────────
  # after_create → notifie le porteur du projet d'une nouvelle candidature
  after_create :notify_project_owner

  # after_update → notifie le candidat du changement de statut de sa candidature
  after_update :notify_member_of_status_change, if: :saved_change_to_membership_status?

  private

  # Notifie le porteur du projet qu'un nouveau candidat a postulé
  # Appelé automatiquement après chaque création de membership
  def notify_project_owner
    # TODO: Intégrer ActionMailer pour envoyer l'email au porteur
    Rails.logger.info "#{user.full_name} a rejoint le projet #{project.title}"
  end

  # Notifie le membre que le statut de sa candidature a changé (accepté/refusé)
  # Appelé uniquement si le champ membership_status a été modifié
  def notify_member_of_status_change
    # TODO: Envoyer email différent selon accepted? ou declined?
    Rails.logger.info "Statut de #{user.full_name} sur #{project.title}: #{membership_status}"
  end
end
