# db/migrate/20240101000002_create_projects.rb — migration de création de la table projects
# Crée la table principale du mercato avec toutes les informations d'un projet final

class CreateProjects < ActiveRecord::Migration[7.1]
  def change
    # Crée la table "projects" pour stocker les projets finaux proposés au mercato
    create_table :projects do |t|
      # ─── Informations de base du projet ───
      # Titre court du projet (obligatoire, max 100 chars géré en model)
      t.string :title, null: false

      # Description longue en Markdown (obligatoire)
      t.text :description, null: false

      # Stack technique séparée par des virgules (ex: "Ruby, Rails, PostgreSQL")
      t.string :technologies

      # ─── Configuration de l'équipe ───
      # Taille de l'équipe souhaitée : 4 ou 5 personnes (contrainte TS4A)
      t.integer :team_size, null: false, default: 4

      # ─── Statut du projet dans le cycle de vie du mercato ───
      # 0 = draft, 1 = pending, 2 = validated, 3 = locked, 4 = rejected
      t.integer :status, null: false, default: 0

      # ─── Clé étrangère vers le porteur du projet ───
      # owner_id référence la colonne id de la table users
      # null: false : tout projet doit avoir un porteur
      t.references :owner, null: false, foreign_key: { to_table: :users }

      # ─── Timestamps automatiques Rails ───
      t.timestamps
    end

    # ─── Index pour les performances ───
    # Index sur le statut : accélère les requêtes de filtrage par statut
    # (ex: Project.validated, Project.pending)
    add_index :projects, :status

    # Index composite : accélère les requêtes combinant statut ET tri par date
    # Utilisé par le scope recent et les requêtes de la page d'accueil
    add_index :projects, [:status, :created_at]
  end
end
