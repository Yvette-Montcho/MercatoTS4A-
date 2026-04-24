// app/assets/javascripts/application.js — fichier JavaScript principal de l'application
// L'Asset Pipeline compile et minifie ce fichier avec tous ses requires en production

// ─── Directives Sprockets (Asset Pipeline) ────────────────────────────────────
// Les commentaires //= require sont lus par Sprockets pour concaténer les fichiers JS
// Cela génère un seul fichier application.js optimisé en production

// require Rails.js UJS (Unobtrusive JavaScript) : gère les requêtes AJAX Rails
// Responsable de data-method, data-confirm, data-remote sur les liens et formulaires
//= require rails-ujs

// require jQuery : bibliothèque JavaScript pour la manipulation DOM
// Nécessaire pour Bootstrap 5 (composants modaux, tooltips, etc.)
//= require jquery3

// require Bootstrap : composants JavaScript Bootstrap 5 (modaux, dropdowns, tooltips)
//= require bootstrap

// require_tree . → inclut tous les fichiers JS du répertoire courant
// Sprockets scanne app/assets/javascripts/ et inclut tous les .js trouvés
//= require_tree .

// ─── Initialisation de l'application ──────────────────────────────────────────

// Attend que le DOM soit entièrement chargé avant d'exécuter le code JavaScript
// Évite les erreurs "element not found" si le script s'exécute avant le HTML
document.addEventListener("DOMContentLoaded", function () {

  // ─── Initialisation des tooltips Bootstrap ───
  // Sélectionne tous les éléments avec l'attribut data-bs-toggle="tooltip"
  var tooltipTriggerList = [].slice.call(
    document.querySelectorAll('[data-bs-toggle="tooltip"]')
  );

  // Instancie un tooltip Bootstrap pour chaque élément trouvé
  tooltipTriggerList.map(function (tooltipTriggerEl) {
    // Crée l'instance Bootstrap Tooltip avec options par défaut
    return new bootstrap.Tooltip(tooltipTriggerEl);
  });

  // ─── Initialisation des popovers Bootstrap ───
  // Sélectionne tous les éléments avec l'attribut data-bs-toggle="popover"
  var popoverTriggerList = [].slice.call(
    document.querySelectorAll('[data-bs-toggle="popover"]')
  );

  // Instancie un popover Bootstrap pour chaque élément trouvé
  popoverTriggerList.map(function (popoverTriggerEl) {
    // Crée l'instance Bootstrap Popover
    return new bootstrap.Popover(popoverTriggerEl);
  });

  // ─── Fermeture automatique des alertes flash ───
  // Les messages flash (succès, erreur) disparaissent automatiquement après 5 secondes
  var flashAlerts = document.querySelectorAll(".alert.alert-dismissible");

  // Pour chaque alerte trouvée dans la page
  flashAlerts.forEach(function (alert) {
    // Déclenche la fermeture Bootstrap après 5000ms (5 secondes)
    setTimeout(function () {
      // Utilise l'API Bootstrap pour fermer l'alerte avec animation
      var bsAlert = new bootstrap.Alert(alert);

      // close() déclenche l'animation de disparition puis retire l'élément du DOM
      bsAlert.close();
    }, 5000); // 5 secondes avant la disparition automatique
  });

  // ─── Prévisualisation des images uploadées ───
  // Affiche l'aperçu de l'image sélectionnée AVANT l'envoi du formulaire
  initImagePreview();

  // ─── Compteur de caractères pour le titre ───
  // Affiche en temps réel le nombre de caractères restants dans le champ titre
  initCharacterCounter();
});

// ─── Fonction : Prévisualisation des images uploadées ─────────────────────────

// Affiche l'image sélectionnée dans le champ file avant l'upload
// Améliore l'UX en montrant ce qui va être uploadé
function initImagePreview() {
  // Sélectionne tous les inputs de type file pour les images
  var imageInputs = document.querySelectorAll('input[type="file"][accept*="image"]');

  // Ajoute un écouteur d'événement sur chaque input de type file
  imageInputs.forEach(function (input) {
    // "change" est déclenché quand l'utilisateur sélectionne un fichier
    input.addEventListener("change", function (event) {
      // Récupère le premier fichier sélectionné
      var file = event.target.files[0];

      // Vérifie que l'utilisateur a bien sélectionné un fichier image
      if (file && file.type.startsWith("image/")) {
        // FileReader lit le contenu du fichier localement (sans upload)
        var reader = new FileReader();

        // Callback exécuté quand FileReader a terminé de lire le fichier
        reader.onload = function (e) {
          // Cherche un container de prévisualisation existant à côté de l'input
          var previewContainer = input.parentElement.querySelector(".image-preview");

          // Si un container de prévisualisation existe, met à jour l'image
          if (previewContainer) {
            // Met à jour le src de l'image avec les données base64 du fichier
            previewContainer.src = e.target.result;
          }
        };

        // Démarre la lecture du fichier en base64 (URL data)
        reader.readAsDataURL(file);
      }
    });
  });
}

// ─── Fonction : Compteur de caractères ────────────────────────────────────────

// Affiche le nombre de caractères restants sous un champ de formulaire
// Feedback visuel immédiat pour respecter les limites de caractères
function initCharacterCounter() {
  // Sélectionne tous les champs avec un attribut maxlength
  var limitedFields = document.querySelectorAll("input[maxlength], textarea[maxlength]");

  // Ajoute le compteur sous chaque champ limité
  limitedFields.forEach(function (field) {
    // Récupère la limite maximale de caractères définie en HTML
    var maxLength = parseInt(field.getAttribute("maxlength"));

    // Trouve le message d'aide existant (form-text) pour insérer le compteur
    var helpText = field.parentElement.querySelector(".form-text");

    // Crée un élément span pour afficher le compteur
    var counter = document.createElement("span");

    // Classe CSS pour styler le compteur (petite taille, gris)
    counter.className = "char-counter float-end text-muted small";

    // Texte initial du compteur (0 caractères utilisés sur maxLength)
    counter.textContent = "0/" + maxLength + " caractères";

    // Insère le compteur avant le texte d'aide ou à la fin du parent
    if (helpText) {
      // Insère le compteur AVANT le texte d'aide existant
      field.parentElement.insertBefore(counter, helpText);
    } else {
      // Ajoute le compteur à la fin du container du champ
      field.parentElement.appendChild(counter);
    }

    // Écoute les changements dans le champ pour mettre à jour le compteur en temps réel
    field.addEventListener("input", function () {
      // Nombre de caractères actuellement dans le champ
      var currentLength = field.value.length;

      // Met à jour le texte du compteur
      counter.textContent = currentLength + "/" + maxLength + " caractères";

      // Change la couleur du compteur si proche de la limite (80% = avertissement)
      if (currentLength >= maxLength * 0.8) {
        // Orange : proche de la limite
        counter.style.color = "#f59e0b";
      } else {
        // Gris normal
        counter.style.color = "";
      }

      // Rouge : limite atteinte ou dépassée
      if (currentLength >= maxLength) {
        counter.style.color = "#e02424";
      }
    });
  });
}
