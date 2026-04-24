# config/initializers/active_storage.rb — configuration d'Active Storage
# Définit les restrictions globales sur les fichiers uploadés

# ─── Types MIME autorisés pour les images ─────────────────────────────────────
# Liste blanche des types d'images acceptés dans toute l'application
# Protège contre l'upload de fichiers malveillants déguisés en images
ALLOWED_IMAGE_TYPES = %w[
  image/jpeg    # Images JPG/JPEG (photos)
  image/png     # Images PNG (logos, captures d'écran avec transparence)
  image/webp    # Images WebP (format moderne, meilleure compression)
  image/gif     # Images GIF (animations simples)
].freeze

# ─── Types MIME autorisés pour les documents ──────────────────────────────────
# Liste blanche des types de documents acceptés pour les pièces jointes projet
ALLOWED_DOCUMENT_TYPES = %w[
  application/pdf                          # Documents PDF (cahier des charges)
  application/msword                       # Documents Word .doc (vieux format)
  application/vnd.openxmlformats-officedocument.wordprocessingml.document  # Word .docx
  image/jpeg                               # Images JPG (maquettes)
  image/png                                # Images PNG (wireframes)
].freeze

# ─── Taille maximale des fichiers ─────────────────────────────────────────────
# Limite globale pour éviter les uploads de fichiers trop volumineux
MAX_FILE_SIZE = 10.megabytes   # 10 Mo maximum par fichier
MAX_IMAGE_SIZE = 5.megabytes   # 5 Mo maximum pour les images
