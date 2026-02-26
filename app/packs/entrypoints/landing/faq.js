// FAQ accordion click tracking
export function faqAccordionClickTracking() {
  const faqAccordion = document.getElementById('faqAccordion');

  if (faqAccordion) {
    faqAccordion.addEventListener('shown.bs.collapse', function (event) {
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
}
