# db/migrate/20240101000003_create_memberships.rb — migration de la table de jointure memberships
# Représente la relation Many-to-Many entre users et projects (candidatures)

class CreateMemberships < ActiveRecord::Migration[7.1]
  def change
    # Crée la table "memberships" qui lie les utilisateurs aux projets
    create_table :memberships do |t|
      # ─── Clés étrangères (relations) ───
      # user_id : référence l'utilisateur qui candidate/rejoint le projet
      # null: false : une membership doit toujours avoir un utilisateur
      t.references :user, null: false, foreign_key: true

      # project_id : référence le projet rejoint/postulé
      # null: false : une membership doit toujours être liée à un projet
      t.references :project, null: false, foreign_key: true

      # ─── Statut de la candidature ───
      # 0 = pending (en attente), 1 = accepted (accepté), 2 = declined (refusé)
      t.integer :membership_status, null: false, default: 0

      # Message optionnel de motivation du candidat lors de la candidature
      t.text :motivation_message

      # ─── Timestamps automatiques Rails ───
      t.timestamps
    end

    # ─── Index pour les performances et contraintes ───
    # Index unique composite : un user ne peut être membre qu'une fois par projet
    # Empêche les doublons même si la validation Rails est contournée (double protection)
    add_index :memberships, [:user_id, :project_id], unique: true

    # Index sur le statut : accélère les requêtes de filtrage (candidatures pending, etc.)
    add_index :memberships, :membership_status
  end
end
