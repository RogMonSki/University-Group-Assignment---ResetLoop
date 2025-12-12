import Rails from "@rails/ujs";
import "bootstrap";
import "@hotwired/turbo-rails"

Rails.start();

// --- FAQ Accordion click tracking ---
document.addEventListener('DOMContentLoaded', function () {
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
});

// adding this to turbo load ensures both content loaded by rails and turbo gets found
document.addEventListener("turbo:load", () => {
  addReviewModalListener();
  openAdminReviewModal();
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

function addReviewModalListener() {
  const listContainer = document.querySelector('#review-links');
  const displayContainer = document.querySelector('#main-review-display');

  if (!listContainer) return;

  listContainer.addEventListener('click', function (e) {
    const trigger = e.target.closest('[data-review-id]');

    if (trigger) {
      e.preventDefault(); // stops following the href tag
      e.stopPropagation();

      const reviewId = trigger.getAttribute('data-review-id');

      listContainer.querySelectorAll('.list-group-item').forEach(li => li.classList.remove('testimonial-highlight'));
      trigger.classList.add('testimonial-highlight');

      // disable all review items that aren't selected
      displayContainer.querySelectorAll('.full-review-card').forEach(card => {
        if (card.getAttribute('data-review-id') === reviewId) {
          card.style.display = 'block';
        } else {
          card.style.display = 'none';
        }
      });

      // don't increment if already selected
      if (trigger.classList.contains('testimonial-highlight')) return;

      // send increment view request
      fetch(`/reviews/${reviewId}/increment_views`, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
          'Content-Type': 'application/json'
        }
      });
    }
  });
}

function addAdminReviewToggleListener() {
  const table = document.getElementById('admin-reviews-table');
  if (!table) return;

  table.addEventListener('click', async (e) => {
    const btn = e.target.closest('.toggle-visibility-btn');
    if (!btn) return;

    const reviewId = btn.dataset.id;
    const url = btn.dataset.url;

    try {
      const response = await fetch(url, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        }
      });

      if (response.ok) {
        const data = await response.json();

        const badge = document.getElementById(`status-badge-${reviewId}`);
        badge.textContent = data.status_text;
        badge.className = `badge rounded-pill ${data.visibility ? 'bg-success' : 'bg-secondary'}`;

        btn.textContent = data.button_text;
        btn.className = `btn btn-sm toggle-visibility-btn ${data.visibility ? 'btn-outline-danger' : 'btn-success'}`;
      }
    } catch (error) {
      console.error("Update failed", error);
      alert("Could not update review visibility.");
    }
  });
}

function openAdminReviewModal() {
  const modal = document.getElementById('manage-review-modal');

  modal.addEventListener('show.bs.modal', function (event) {
    const button = event.relatedTarget;

    // extract data from button
    const reviewId = button.dataset.reviewId;
    const title = button.dataset.reviewTitle;
    const content = button.dataset.reviewContent;
    const author = button.dataset.reviewAuthor;
    const date = button.dataset.reviewDate;
    const views = button.dataset.reviewViews;
    const visibility = button.dataset.reviewVisibility === 'true';
    const toggleUrl = button.dataset.toggleUrl;

    // update modal content
    document.getElementById('modal-review-title').textContent = title;
    document.getElementById('modal-review-author').textContent = author;
    document.getElementById('modal-review-date').textContent = date;
    document.getElementById('modal-review-views').textContent = views;
    document.getElementById('modal-review-content').textContent = content;

    // update status badge
    const statusBadge = document.getElementById('modal-status-badge');
    statusBadge.textContent = visibility ? 'Visible' : 'Hidden';
    statusBadge.className = 'badge rounded-pill ms-2 ' + (visibility ? 'bg-success' : 'bg-secondary');

    // update toggle button
    const toggleBtn = document.getElementById('modal-toggle-btn');
    toggleBtn.className = 'btn btn-sm ' + (visibility ? 'btn-danger' : 'btn-success');
    toggleBtn.innerHTML = '<i class="bi ' + (visibility ? 'bi-eye-slash-fill' : 'bi-eye-fill') + '"></i> ' + (visibility ? 'Hide Review' : 'Show Review');

    // toggle review visibility
    toggleBtn.onclick = async function () {
      try {
        const response = await fetch(toggleUrl, {
          method: 'PATCH',
          headers: {
            'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content,
            'Content-Type': 'application/json'
          }
        })
        if (response.ok) {
          const data = await response.json();
          const rowBadge = document.getElementById('status-badge-' + reviewId);

          if (rowBadge) {
            rowBadge.textContent = data.visibility ? 'Visible' : 'Hidden';
            rowBadge.className = 'badge rounded-pill ' + (data.visibility ? 'bg-success' : 'bg-secondary');
          }

          // update modal
          statusBadge.textContent = data.visibility ? 'Visible' : 'Hidden';
          statusBadge.className = 'badge rounded-pill ms-2 ' + (data.visibility ? 'bg-success' : 'bg-secondary');

          toggleBtn.className = 'btn btn-sm ' + (data.visibility ? 'btn-danger' : 'btn-success');
          toggleBtn.innerHTML = '<i class="bi ' + (data.visibility ? 'bi-eye-slash-fill' : 'bi-eye-fill') + '"></i> ' + (data.visibility ? 'Hide Review' : 'Show Review');

          // update button data attribute for next time
          button.dataset.reviewVisibility = data.visibility;
        }
      } catch (error) {
        console.error("Update failed", error);
        alert("Could not update review visibility.");
      }
    };
  });
}