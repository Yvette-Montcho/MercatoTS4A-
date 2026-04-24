# db/migrate/20240101000001_create_users.rb — migration de création de la table users
# Ajoute la table users avec les colonnes Devise + champs personnalisés

class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    # Crée la table "users" avec id auto-incrémenté et timestamps (created_at, updated_at)
    create_table :users do |t|
      # ─── Colonnes Devise (authentification) ───
      # Colonne email : obligatoire, doit être unique dans toute la table
      t.string :email, null: false, default: ""

      # Colonne encrypted_password : mot de passe hashé par Devise (bcrypt)
      t.string :encrypted_password, null: false, default: ""

      # Token de réinitialisation du mot de passe (envoyé par email)
      t.string :reset_password_token

      # Date d'envoi du dernier email de réinitialisation (anti-spam)
      t.datetime :reset_password_sent_at

      # Date de dernière connexion avec l'option "remember me"
      t.datetime :remember_created_at

      # ─── Colonnes personnalisées du profil utilisateur ───
      # Prénom du participant TS4A
      t.string :first_name, null: false, default: ""

      # Nom de famille du participant
      t.string :last_name, null: false, default: ""

      # Biographie courte affichée sur le profil
      t.text :bio

      # Rôle de l'utilisateur : 0 = participant (défaut), 1 = admin
      t.integer :role, default: 0, null: false

      # ─── Timestamps automatiques Rails ───
      # created_at : date de création du compte
      # updated_at : date de dernière modification du profil
      t.timestamps
    end

    # ─── Index pour les performances ───
    # Index unique sur l'email : accélère la recherche et garantit l'unicité
    add_index :users, :email, unique: true

    # Index unique sur le token de reset : accélère la vérification du token
    add_index :users, :reset_password_token, unique: true
  end
end
