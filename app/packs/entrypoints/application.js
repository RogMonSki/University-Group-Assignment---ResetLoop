import Rails from "@rails/ujs";
import "bootstrap"
Rails.start();

document.addEventListener('DOMContentLoaded', function() {
  // Track FAQ accordion clicks
  const faqAccordion = document.getElementById('faqAccordion');
  
  if (faqAccordion) {
    faqAccordion.addEventListener('shown.bs.collapse', function(event) {
      // Get the FAQ ID from the accordion item
      const collapseElement = event.target;
      const accordionItem = collapseElement.closest('.accordion-item');
      const faqId = accordionItem.dataset.faqId;
      
      if (faqId) {
        // Send click tracking request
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