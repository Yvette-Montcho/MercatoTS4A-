# app/models/project.rb — modèle représentant un projet final proposé au mercato
# Contient toute la logique métier d'un projet (validation, statut, équipe)

class Project < ApplicationRecord
  # ─── Active Storage ──────────────────────────────────────────────────────────
  # has_one_attached → associe UNE image de couverture au projet
  # Active Storage gère le stockage et la mise en cache du fichier
  has_one_attached :cover_image

  # has_many_attached → associe PLUSIEURS documents au projet (cahier des charges, maquettes)
  # Permet d'uploader plusieurs fichiers PDF/images en une seule fois
  has_many_attached :documents

  # ─── Relations (Associations) ─────────────────────────────────────────────
  # Chaque projet appartient à un porteur (owner) qui l'a créé
  # foreign_key indique la colonne BDD utilisée pour la clé étrangère
  belongs_to :owner, class_name: "User", foreign_key: :owner_id

  # Un projet a plusieurs candidatures (memberships) de participants
  # dependent: :destroy → supprime automatiquement les memberships si le projet est supprimé
  has_many :memberships, dependent: :destroy

  # Accès direct aux membres du projet (via la table de jointure memberships)
  has_many :members, through: :memberships, source: :user

  # ─── Enums ────────────────────────────────────────────────────────────────
  # Statut du projet dans le cycle de vie du mercato :
  # draft     → en cours de rédaction (non soumis à validation)
  # pending   → soumis, en attente de validation par l'équipe TS4A
  # validated → validé par l'équipe, ouvert aux candidatures
  # locked    → équipe complète et confirmée, prêt pour le projet final
  # rejected  → refusé par l'équipe TS4A
  enum status: {
    draft: 0,
    pending: 1,
    validated: 2,
    locked: 3,
    rejected: 4
  }

  # ─── Validations ──────────────────────────────────────────────────────────
  # Le titre du projet est obligatoire
  validates :title, presence: true

  # Le titre ne peut pas dépasser 100 caractères
  validates :title, length: { maximum: 100 }

  # La description est obligatoire pour soumettre un projet
  validates :description, presence: true

  # La taille de l'équipe doit être entre 4 et 5 personnes (règle TS4A)
  validates :team_size, inclusion: { in: 4..5, message: "doit être entre 4 et 5 personnes" }

  # Si une cover_image est attachée, elle doit être une image (PNG, JPG, WebP)
  validates :cover_image, content_type: { in: ["image/png", "image/jpeg", "image/webp"],
                                          message: "doit être une image PNG, JPG ou WebP" },
                          size: { less_than: 5.megabytes, message: "ne doit pas dépasser 5 Mo" },
                          if: :cover_image_attached?

  # ─── Scopes ───────────────────────────────────────────────────────────────
  # scope → requêtes BDD prédéfinies et réutilisables dans les controllers/vues

  # Projets visibles publiquement (validés ou verrouillés)
  scope :public_projects, -> { where(status: [:validated, :locked]) }

  # Projets récents en premier (pour la page d'accueil)
  scope :recent, -> { order(created_at: :desc) }

  # Projets avec des places disponibles (équipe non complète)
  scope :open, -> { validated.where("members_count < team_size") }

  # ─── Callbacks ────────────────────────────────────────────────────────────
  # after_create → envoie une notification après la création d'un projet
  after_create :notify_admin_of_new_project

  # ─── Méthodes d'instance ─────────────────────────────────────────────────

  # Retourne le nombre de places encore disponibles dans l'équipe
  # Utilisé dans la vue pour afficher "X places restantes"
  def available_spots
    # Soustrait le nombre de membres actuels de la taille d'équipe souhaitée
    # +1 pour inclure le porteur (owner) dans le compte
    team_size - (members.count + 1)
  end

  # Vérifie si le projet peut encore accepter des membres
  # Retourne : true s'il reste des places, false si l'équipe est complète
  def open_for_applications?
    # Un projet validé avec des places disponibles accepte les candidatures
    validated? && available_spots > 0
  end

  # Retourne un résumé court de la description (150 premiers caractères)
  # Utilisé dans les cards de la liste des projets
  def summary
    # truncate coupe la chaîne proprement sans couper un mot en deux
    description&.truncate(150)
  end

  # Retourne l'URL de la cover_image redimensionnée pour les miniatures
  # Active Storage transforme l'image à la volée avec image_processing
  def thumbnail
    # variant crée une version redimensionnée de l'image (300x200px, centré)
    cover_image.variant(resize_to_fill: [300, 200]) if cover_image.attached?
  end

  private

  # Notifie l'équipe admin qu'un nouveau projet a été soumis
  # Appelé automatiquement après chaque création (callback after_create)
  def notify_admin_of_new_project
    # TODO: Envoyer un email via ActionMailer quand le projet passe en pending
    Rails.logger.info "Nouveau projet créé: #{title} par #{owner.full_name}"
  end

  # Vérifie si une image de couverture est jointe (pour la validation conditionnelle)
  def cover_image_attached?
    # Retourne true seulement si un fichier est réellement attaché au projet
    cover_image.attached?
  end
end
