# app/models/user.rb — modèle représentant un participant de TS4A
# Gère l'authentification via Devise et les relations avec les projets

class User < ApplicationRecord
  # ─── Modules Devise ──────────────────────────────────────────────────────────
  # :database_authenticatable → stocke et vérifie le mot de passe en BDD
  # :registerable            → permet l'inscription (sign_up)
  # :recoverable             → permet la réinitialisation du mot de passe
  # :rememberable            → option "se souvenir de moi" (cookie)
  # :validatable             → valide email et mot de passe automatiquement
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # ─── Active Storage ──────────────────────────────────────────────────────────
  # has_one_attached → associe UNE photo de profil à l'utilisateur
  # Stocke le fichier via Active Storage (local en dev, S3 en production)
  has_one_attached :avatar

  # ─── Relations (Associations) ─────────────────────────────────────────────
  # Un utilisateur peut créer plusieurs projets (il en est le porteur)
  has_many :owned_projects, class_name: "Project", foreign_key: :owner_id, dependent: :destroy

  # Un utilisateur peut être membre de plusieurs projets via la table memberships
  has_many :memberships, dependent: :destroy

  # Accès direct aux projets rejoints (via la table de jointure memberships)
  has_many :joined_projects, through: :memberships, source: :project

  # ─── Validations ──────────────────────────────────────────────────────────
  # Le prénom est obligatoire
  validates :first_name, presence: true

  # Le nom de famille est obligatoire
  validates :last_name, presence: true

  # La biographie ne peut pas dépasser 500 caractères
  validates :bio, length: { maximum: 500 }

  # ─── Callbacks ────────────────────────────────────────────────────────────
  # before_save → normalise l'email en minuscules avant chaque sauvegarde
  before_save :downcase_email

  # ─── Enums ────────────────────────────────────────────────────────────────
  # Définit les rôles possibles pour un utilisateur
  # 0 = participant (rôle par défaut), 1 = admin (équipe TS4A)
  enum role: { participant: 0, admin: 1 }

  # ─── Méthodes d'instance ─────────────────────────────────────────────────

  # Retourne le nom complet de l'utilisateur (prénom + nom)
  # Utilisé dans les vues pour afficher l'identité de l'utilisateur
  def full_name
    # Concatène prénom et nom avec un espace
    "#{first_name} #{last_name}"
  end

  # Retourne tous les projets liés à l'utilisateur (possédés ET rejoints)
  # Utilisé sur la page de profil pour afficher l'activité complète
  def all_projects
    # Fusionne les projets créés et les projets rejoints sans doublons
    (owned_projects + joined_projects).uniq
  end

  # Vérifie si l'utilisateur est membre d'un projet donné
  # Paramètre : project (objet Project)
  # Retourne : true si l'utilisateur est déjà membre, false sinon
  def member_of?(project)
    # Cherche une membership existante pour cet utilisateur et ce projet
    memberships.exists?(project: project)
  end

  private

  # Normalise l'email en minuscules pour éviter les doublons insensibles à la casse
  def downcase_email
    # Modifie l'email directement sur l'objet avant sauvegarde en BDD
    self.email = email.downcase
  end
end
