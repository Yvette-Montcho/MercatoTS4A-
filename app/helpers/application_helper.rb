# app/helpers/application_helper.rb — méthodes d'aide disponibles dans toutes les vues
# Les helpers évitent la duplication de logique dans les templates ERB

module ApplicationHelper
  # ─── Helper : Lien de navigation actif ──────────────────────────────────────

  # Retourne la classe CSS "active-nav" si l'URL courante correspond au chemin donné
  # Paramètre : path (String) — chemin à comparer avec l'URL actuelle
  # Retourne : "active-nav" si la page est active, "" sinon
  # Utilisé dans la navbar pour souligner le lien de la page courante
  def active_link?(path)
    # current_page? est une méthode Rails qui compare l'URL actuelle avec path
    current_page?(path) ? "active-nav" : ""
  end

  # ─── Helper : Classe Bootstrap pour le badge de statut d'un projet ──────────

  # Retourne la classe CSS Bootstrap appropriée selon le statut du projet
  # Paramètre : project (objet Project)
  # Retourne : String — classe CSS Bootstrap (ex: "bg-success", "bg-warning")
  # Utilisé dans les cards et la page de détail pour colorer les badges
  def project_status_badge_class(project)
    # Correspondance entre statut et classe CSS Bootstrap
    case project.status
    when "draft"      then "badge-draft"        # Gris : brouillon non soumis
    when "pending"    then "badge-pending"       # Orange : en attente de validation
    when "validated"  then "badge-validated"     # Vert : validé, ouvert aux candidatures
    when "locked"     then "badge-locked"        # Bleu foncé : équipe verrouillée
    when "rejected"   then "badge-rejected"      # Rouge : refusé par l'équipe TS4A
    else "bg-secondary"                          # Gris par défaut si statut inconnu
    end
  end

  # ─── Helper : Label en français pour le statut d'un projet ──────────────────

  # Retourne le libellé français du statut d'un projet
  # Paramètre : project (objet Project)
  # Retourne : String — label en français
  # Utilisé dans les badges pour afficher un texte compréhensible
  def project_status_label(project)
    # Dictionnaire de traduction statut → libellé français
    labels = {
      "draft"     => "Brouillon",             # Le porteur rédige encore la description
      "pending"   => "En attente",            # Soumis, validation TS4A en cours
      "validated" => "Validé ✓",              # Approuvé par TS4A, candidatures ouvertes
      "locked"    => "Équipe confirmée 🔒",   # Équipe complète, prêt pour le projet
      "rejected"  => "Refusé ✗"              # Non validé par TS4A
    }

    # Retourne le libellé français ou le statut brut si non trouvé
    labels[project.status] || project.status.humanize
  end

  # ─── Helper : Formatage de la taille d'un fichier ───────────────────────────

  # Formate la taille d'un fichier Active Storage en unité lisible
  # Paramètre : size (Integer) — taille en octets
  # Retourne : String — taille formatée (ex: "1.5 Mo", "250 Ko")
  def format_file_size(size)
    # number_to_human_size est un helper Rails intégré
    number_to_human_size(size, precision: 1, locale: :fr)
  end

  # ─── Helper : Temps relatif en français ─────────────────────────────────────

  # Retourne une expression relative du temps en français
  # Paramètre : time (DateTime) — date à formater
  # Retourne : String — expression relative (ex: "il y a 3 jours", "hier")
  def time_ago_in_words_fr(time)
    # time_ago_in_words est un helper Rails (utilise i18n pour la langue)
    "il y a #{time_ago_in_words(time)}"
  end
end
