# config/environments/development.rb — configuration spécifique au développement
# Ces paramètres ne s'appliquent qu'en développement local (pas en production)

Rails.application.configure do
  # ─── Rechargement automatique du code ─────────────────────────────────────
  # true → Rails recharge les classes Ruby à chaque requête sans redémarrer le serveur
  # Indispensable en développement pour voir les changements immédiatement
  config.enable_reloading = true

  # ─── Mode eager loading ────────────────────────────────────────────────────
  # false → Rails charge les classes à la demande (plus rapide au démarrage)
  # En production, c'est true pour charger tout d'un coup et détecter les erreurs
  config.eager_load = false

  # ─── Affichage des erreurs ─────────────────────────────────────────────────
  # true → Rails affiche les stack traces complètes dans le navigateur en cas d'erreur
  # En production, les erreurs affichent une page générique 500 (sécurité)
  config.consider_all_requests_local = true

  # ─── Server-Side Rendering du cache ───────────────────────────────────────
  # false → désactive le cache en développement pour éviter les données périmées
  config.action_controller.perform_caching = false

  # ─── Cache store ──────────────────────────────────────────────────────────
  # null_store → tout est recalculé à chaque requête (pas de mise en cache)
  config.cache_store = :null_store

  # ─── Emails ───────────────────────────────────────────────────────────────
  # Redirige tous les emails vers le log Rails au lieu de les envoyer vraiment
  # Utile pour tester l'envoi d'emails sans accès SMTP
  config.action_mailer.raise_delivery_errors = false

  # Affiche les emails dans les logs Rails en développement
  config.action_mailer.logger = nil

  # URL de base pour les liens dans les emails (liens de reset de mot de passe, etc.)
  config.action_mailer.default_url_options = { host: "localhost", port: 3000 }

  # ─── Asset Pipeline ───────────────────────────────────────────────────────
  # true → Rails compile les assets à la demande (un fichier à la fois, plus lent)
  # En production, tous les assets sont précompilés en une fois
  config.assets.debug = true

  # true → Rails vérifie les timestamps des assets pour les invalider
  config.assets.check_precompiled_asset = false

  # ─── Active Storage ───────────────────────────────────────────────────────
  # Utilise le service "local" défini dans config/storage.yml
  config.active_storage.service = :local

  # ─── Logs ─────────────────────────────────────────────────────────────────
  # Niveau de log : :debug → affiche tout (requêtes SQL, paramètres, etc.)
  # En production, utiliser :info ou :warn pour réduire le bruit
  config.log_level = :debug

  # Format de log lisible par un humain (pas JSON) pour la console de développement
  config.log_formatter = ::Logger::Formatter.new
end
