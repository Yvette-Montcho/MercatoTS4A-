# db/seeds.rb — données initiales pour peupler la base de données de développement
# Commande pour exécuter : rails db:seed
# Ces données sont pour le développement et les tests, pas pour la production

# Nettoie la BDD dans l'ordre inverse des dépendances (évite les erreurs de FK)
puts "🧹 Nettoyage de la base de données..."

# Supprime d'abord les memberships (référencent users et projects)
Membership.destroy_all

# Supprime ensuite les projets (référencent users)
Project.destroy_all

# Supprime enfin les utilisateurs
User.destroy_all

puts "✅ Base de données nettoyée."

# ─── Création des utilisateurs ────────────────────────────────────────────────
puts "👤 Création des utilisateurs..."

# Crée un compte administrateur TS4A
admin = User.create!(
  email: "admin@ts4a.com",       # Email de l'admin
  password: "password123",        # Mot de passe (bcrypt en BDD)
  password_confirmation: "password123",
  first_name: "Admin",            # Prénom
  last_name: "TS4A",              # Nom
  bio: "L'équipe administrative de TS4A.",  # Biographie
  role: :admin                    # Rôle administrateur
)

puts "  ✓ Admin créé : #{admin.email}"

# Crée 8 participants fictifs avec des données réalistes (Faker)
participants = []

# Génère 8 comptes participants avec des noms et emails uniques
8.times do |i|
  # Génère un prénom et nom uniques via Faker
  first_name = Faker::Name.first_name
  last_name = Faker::Name.last_name

  # Crée le compte participant
  user = User.create!(
    email: "#{first_name.downcase}.#{last_name.downcase}#{i}@ts4a.com",
    password: "password123",
    password_confirmation: "password123",
    first_name: first_name,
    last_name: last_name,
    bio: Faker::Lorem.sentence(word_count: 15),  # Biographie aléatoire
    role: :participant
  )

  # Ajoute le participant à la liste pour créer les projets
  participants << user
  puts "  ✓ Participant créé : #{user.full_name} (#{user.email})"
end

# ─── Création des projets ──────────────────────────────────────────────────────
puts "📁 Création des projets..."

# Projets exemples représentatifs des projets TS4A valides
project_examples = [
  {
    title: "DogWalk — Le Airbnb des promenades de chiens",
    description: <<~MD,
      ## 1. Présentation
      DogWalk répond au besoin des propriétaires de chiens qui manquent de temps
      pour promener leur animal. Notre plateforme met en relation propriétaires et promeneurs.

      ## 2. Parcours utilisateur
      L'utilisateur crée un compte, publie une annonce de promenade avec lieu et horaires.
      Les promeneurs voient les annonces sur une carte et postulent. Le propriétaire choisit.

      ## 3. Stack technique
      Rails + PostgreSQL + Mapbox API + Stripe pour les paiements + Bootstrap 5.

      ## 4. MVP (Semaine 1)
      - Inscription/connexion
      - Publication d'annonces
      - Liste des annonces avec filtres basiques

      ## 5. Version finale (Semaine 2)
      - Carte interactive Mapbox
      - Système de paiement Stripe
      - Système d'évaluation et avis
    MD
    technologies: "Ruby on Rails, PostgreSQL, Mapbox, Stripe, Bootstrap 5",
    team_size: 4,
    status: :validated
  },
  {
    title: "BarMap — Découvrez les bars sympas autour de vous",
    description: <<~MD,
      ## 1. Présentation
      BarMap est une application mobile-first qui affiche sur une carte interactive
      les bars et lieux de vie sympas recommandés par la communauté.

      ## 2. Parcours utilisateur
      L'utilisateur ouvre l'app, voit sa position sur une carte avec des pins de bars.
      Il peut filtrer par ambiance, noter les bars et ajouter ses découvertes.

      ## 3. Stack technique
      Rails + Leaflet.js + PostgreSQL/PostGIS + Stimulus.js

      ## 4. MVP (Semaine 1)
      - Carte interactive avec des bars de la BDD
      - Géolocalisation de l'utilisateur
      - Fiche détail de chaque bar

      ## 5. Version finale
      - Ajout de bars par les utilisateurs
      - Filtres avancés (ambiance, prix, ouvert maintenant)
      - Système de notes et commentaires
    MD
    technologies: "Ruby on Rails, Leaflet.js, Stimulus.js, PostgreSQL, PostGIS",
    team_size: 5,
    status: :validated
  },
  {
    title: "CompareIt — Comparateur de prix en temps réel",
    description: <<~MD,
      ## 1. Présentation
      CompareIt est un comparateur de prix qui agrège les offres de plusieurs e-shops
      pour permettre à l'utilisateur de trouver le meilleur prix en un clic.

      ## 2. Parcours utilisateur
      L'utilisateur saisit le nom d'un produit, reçoit la liste des offres triées par prix.
      Il peut sauvegarder des recherches et recevoir des alertes de baisse de prix.

      ## 3. Stack technique
      Rails + API scraping (Nokogiri) + Redis pour le cache + Sidekiq pour les jobs

      ## 4. MVP
      - Scraping de 2-3 sites e-commerce
      - Affichage des résultats triés par prix
      - Recherche simple par nom de produit

      ## 5. Version finale
      - Alertes email de baisse de prix
      - Historique des prix en graphique
      - 10+ sources de prix
    MD
    technologies: "Ruby on Rails, Nokogiri, Redis, Sidekiq, Chart.js",
    team_size: 4,
    status: :pending
  }
]

# Crée chaque projet exemple en l'associant à un participant aléatoire
project_examples.each_with_index do |project_data, index|
  # Associe le projet à un participant différent (rotation sur la liste)
  owner = participants[index % participants.length]

  # Crée le projet avec les données de l'exemple
  project = Project.create!(
    title: project_data[:title],
    description: project_data[:description],
    technologies: project_data[:technologies],
    team_size: project_data[:team_size],
    status: project_data[:status],
    owner: owner
  )

  puts "  ✓ Projet créé : #{project.title} (porteur : #{owner.full_name})"

  # Ajoute 2-3 membres au projet si celui-ci est validé
  if project.validated?
    # Sélectionne des participants différents du porteur pour les membres
    members = participants.reject { |p| p == owner }.sample(2)

    members.each do |member|
      # Crée une membership acceptée pour chaque membre
      Membership.create!(
        user: member,
        project: project,
        membership_status: :accepted
      )
      puts "    ✓ #{member.full_name} rejoint #{project.title}"
    end
  end
end

# ─── Résumé final ─────────────────────────────────────────────────────────────
puts ""
puts "🎉 Seeds terminées avec succès !"
puts "  📊 Résumé :"
puts "     - #{User.count} utilisateurs créés"
puts "     - #{Project.count} projets créés"
puts "     - #{Membership.count} memberships créées"
puts ""
puts "  🔑 Connexion admin : admin@ts4a.com / password123"
puts "  🔑 Connexion participant : #{participants.first.email} / password123"
