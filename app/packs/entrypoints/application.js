import Rails from "@rails/ujs";
import "bootstrap";

Rails.start();

// --- FAQ Accordion click tracking ---
document.addEventListener('DOMContentLoaded', function() {
  const faqAccordion = document.getElementById('faqAccordion');
  
  if (faqAccordion) {
    faqAccordion.addEventListener('shown.bs.collapse', function(event) {
      const collapseElement = event.target;
      const accordionItem = collapseElement.closest('.accordion-item');
      const faqId = accordionItem.dataset.faqId;
      
      if (faqId) {
        fetch(`/faqs/${faqId}/increment_click`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
          }
        }).catch(error => console.error('Error tracking click:', error));
      }
    });
  }
});

// --- Feature hover and share tracking ---
document.addEventListener("DOMContentLoaded", () => {
  // Hover tracking
  const hoverStart = {};

  document.addEventListener("mouseover", (e) => {
    const card = e.target.closest("[data-feature]");
    if (!card) return;
    hoverStart[card.dataset.feature] = Date.now();
  });

  document.addEventListener("mouseout", (e) => {
    const card = e.target.closest("[data-feature]");
    if (!card) return;

    const start = hoverStart[card.dataset.feature];
    if (!start) return;

    const hoverDuration = Date.now() - start;

    if (hoverDuration > 1000) {
      fetch("/feature_events", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
        },
        body: JSON.stringify({
          feature_name: card.dataset.feature,
          event_type: "hover",
          duration: hoverDuration
        })
      }).catch((err) => console.error("Error tracking hover:", err));
    }

    delete hoverStart[card.dataset.feature];
  });

  // Social share click tracking
  document.querySelectorAll(".feature-share a").forEach((link) => {
    link.addEventListener("click", (e) => {
      const card = e.target.closest("[data-feature]");
      if (!card) return;

      const platform = link.title; // e.g., 'Share on X', 'Share on LinkedIn'
      const featureName = card.dataset.feature;

      fetch("/feature_events", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
        },
        body: JSON.stringify({
          feature_name: featureName,
          event_type: "share",
          platform: platform
        })
      }).catch((err) => console.error("Error tracking share:", err));
    });
  });
});
