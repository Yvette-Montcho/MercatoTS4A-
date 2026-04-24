# db/migrate/20240101000004_create_active_storage_tables.rb — tables système Active Storage
# Rails génère normalement ces tables via "rails active_storage:install"
# Elles sont incluses ici pour avoir un projet complet sans avoir à lancer des commandes

class CreateActiveStorageTables < ActiveRecord::Migration[7.1]
  def change
    # ─── Table active_storage_blobs ───
    # Stocke les métadonnées de chaque fichier uploadé (nom, taille, checksum, etc.)
    # Le fichier lui-même est stocké sur disque (dev) ou S3/Cloudinary (prod)
    create_table :active_storage_blobs do |t|
      # Clé unique pour récupérer le fichier (chemin de stockage)
      t.string :key, null: false

      # Nom original du fichier tel que fourni par l'utilisateur
      t.string :filename, null: false

      # Type MIME du fichier (ex: "image/jpeg", "application/pdf")
      t.string :content_type

      # Métadonnées JSON supplémentaires (dimensions image, durée vidéo, etc.)
      t.text :metadata

      # Service de stockage utilisé (ex: "local", "amazon", "cloudinary")
      t.string :service_name, null: false

      # Taille du fichier en octets
      t.bigint :byte_size, null: false

      # Checksum MD5 pour vérifier l'intégrité du fichier uploadé
      t.string :checksum

      # Date de création du blob (quand le fichier a été uploadé)
      t.datetime :created_at, null: false
    end

    # Index unique sur la clé : chaque fichier a une clé unique
    add_index :active_storage_blobs, [:key], unique: true

    # ─── Table active_storage_attachments ───
    # Table de jointure polymorphique liant les blobs aux modèles Rails
    # Un blob peut être attaché à n'importe quel modèle (User, Project, etc.)
    create_table :active_storage_attachments do |t|
      # Nom de l'attachment (ex: "avatar", "cover_image", "documents")
      t.string :name, null: false

      # record_type : nom de la classe du modèle propriétaire (ex: "User", "Project")
      t.string :record_type, null: false

      # record_id : id de l'enregistrement propriétaire
      t.bigint :record_id, null: false

      # blob_id : référence vers le fichier dans active_storage_blobs
      t.bigint :blob_id, null: false

      # Date de création de l'attachment
      t.datetime :created_at, null: false
    end

    # Index composite unique : un même modèle ne peut avoir qu'un seul attachment du même nom
    add_index :active_storage_attachments, [:record_type, :record_id, :name, :blob_id],
              unique: true, name: "index_active_storage_attachments_uniqueness"

    # Clé étrangère vers active_storage_blobs pour l'intégrité référentielle
    add_foreign_key :active_storage_attachments, :active_storage_blobs, column: :blob_id

    # ─── Table active_storage_variant_records ───
    # Cache les variantes d'images déjà générées (miniatures redimensionnées)
    # Évite de régénérer la même variante à chaque affichage
    create_table :active_storage_variant_records do |t|
      # blob_id : référence vers l'image originale
      t.bigint :blob_id, null: false

      # variation_digest : hash des paramètres de transformation (taille, format, etc.)
      t.string :variation_digest, null: false
    end

    # Index unique : une combinaison blob + variation ne peut être stockée qu'une fois
    add_index :active_storage_variant_records, [:blob_id, :variation_digest],
              unique: true, name: "index_active_storage_variant_records_uniqueness"

    # Clé étrangère pour l'intégrité référentielle avec les blobs
    add_foreign_key :active_storage_variant_records, :active_storage_blobs, column: :blob_id
  end
end
