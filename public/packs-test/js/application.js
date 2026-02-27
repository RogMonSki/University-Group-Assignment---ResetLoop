"use strict";
(self["webpackChunkapp"] = self["webpackChunkapp"] || []).push([["application"],{

/***/ "./app/packs/entrypoints/application.js":
/*!**********************************************!*\
  !*** ./app/packs/entrypoints/application.js ***!
  \**********************************************/
/***/ (function(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony import */ var _rails_ujs__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @rails/ujs */ "./node_modules/@rails/ujs/lib/assets/compiled/rails-ujs.js");
/* harmony import */ var _rails_ujs__WEBPACK_IMPORTED_MODULE_0___default = /*#__PURE__*/__webpack_require__.n(_rails_ujs__WEBPACK_IMPORTED_MODULE_0__);
/* harmony import */ var bootstrap__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! bootstrap */ "./node_modules/bootstrap/dist/js/bootstrap.esm.js");
/* harmony import */ var _hotwired_turbo_rails__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @hotwired/turbo-rails */ "./node_modules/@hotwired/turbo-rails/app/javascript/turbo/index.js");
/* harmony import */ var _landing_faq__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ./landing/faq */ "./app/packs/entrypoints/landing/faq.js");
/* harmony import */ var _landing_reviews__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ./landing/reviews */ "./app/packs/entrypoints/landing/reviews.js");
/* harmony import */ var _landing_features__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ./landing/features */ "./app/packs/entrypoints/landing/features.js");







_rails_ujs__WEBPACK_IMPORTED_MODULE_0___default().start();
document.addEventListener("DOMContentLoaded", () => {
  (0,_landing_faq__WEBPACK_IMPORTED_MODULE_3__.faqAccordionClickTracking)();
  (0,_landing_features__WEBPACK_IMPORTED_MODULE_5__.featureTracking)();
});

// adding this to turbo load ensures both content loaded by rails and turbo gets found
document.addEventListener("turbo:load", () => {
  (0,_landing_reviews__WEBPACK_IMPORTED_MODULE_4__.addReviewModalListener)();
  (0,_landing_reviews__WEBPACK_IMPORTED_MODULE_4__.openAdminReviewModal)();
});

/***/ }),

/***/ "./app/packs/entrypoints/landing/faq.js":
/*!**********************************************!*\
  !*** ./app/packs/entrypoints/landing/faq.js ***!
  \**********************************************/
/***/ (function(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   faqAccordionClickTracking: function() { return /* binding */ faqAccordionClickTracking; }
/* harmony export */ });
// FAQ accordion click tracking
function faqAccordionClickTracking() {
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

/***/ }),

/***/ "./app/packs/entrypoints/landing/features.js":
/*!***************************************************!*\
  !*** ./app/packs/entrypoints/landing/features.js ***!
  \***************************************************/
/***/ (function(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   featureTracking: function() { return /* binding */ featureTracking; }
/* harmony export */ });
function featureTracking() {
  // Hover tracking
  const hoverStart = {};
  document.addEventListener("mouseover", e => {
    const card = e.target.closest("[data-feature]");
    if (!card) return;
    hoverStart[card.dataset.feature] = Date.now();
  });
  document.addEventListener("mouseout", e => {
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
      }).catch(err => console.error("Error tracking hover:", err));
    }
    delete hoverStart[card.dataset.feature];
  });

  // Social share click tracking
  document.querySelectorAll(".feature-share a").forEach(link => {
    link.addEventListener("click", e => {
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
      }).catch(err => console.error("Error tracking share:", err));
    });
  });
}

/***/ }),

/***/ "./app/packs/entrypoints/landing/reviews.js":
/*!**************************************************!*\
  !*** ./app/packs/entrypoints/landing/reviews.js ***!
  \**************************************************/
/***/ (function(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   addReviewModalListener: function() { return /* binding */ addReviewModalListener; },
/* harmony export */   openAdminReviewModal: function() { return /* binding */ openAdminReviewModal; }
/* harmony export */ });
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
function getReviewOrderFromPriority(priority) {
  switch (priority) {
    case 1:
      return "First";
    case 2:
      return "Second";
    case 3:
      return "Third";
    default:
      return "Not featured";
  }
}
function updateReviewPriorityDisplay(priority, priorityButtons) {
  const priorityBadge = document.getElementById('modal-priority-badge');
  const priorityNote = document.getElementById('modal-priority-badge');
  if (priority == 0) {
    priorityBadge.textContent = 'Not Featured';
    priorityBadge.className = 'badge ms-2 bg-secondary';
  } else {
    priorityBadge.textContent = 'Priority' + priority;
    priorityBadge.className = 'badge ms-2 bg-primary';
  }
  priorityNote.textContent = 'Featured on home page as: ' + getReviewOrderFromPriority(priority);

  // update state of the buttons depending on the priority
  priorityButtons.forEach(btn => {
    const btnPriority = parseInt(btn.dataset.priority);
    if (btnPriority === priority) {
      btn.classList.remove('btn-outline-secondary', 'btn-outline-primary');
      btn.classList.add(btnPriority === 0 ? 'btn-secondary' : 'btn-primary');
    } else {
      btn.classList.remove('btn-secondary', 'btn-primary');
      btn.classList.add(btnPriority === 0 ? 'btn-outline-secondary' : 'btn-outline-primary');
    }
  });
}
function openAdminReviewModal() {
  const modal = document.getElementById('manage-review-modal');

  // these are dynamically populated by the event listener
  // outside the event listener so they persist   
  let currentReviewPriority = 0;
  let updatePriorityUrl = null;

  // modal? ensures event listener is only attached if the modal exists (admin page)
  modal?.addEventListener('show.bs.modal', function (event) {
    const button = event.relatedTarget;

    // extract data from button
    const reviewId = button.dataset.reviewId;
    const title = button.dataset.reviewTitle;
    const content = button.dataset.reviewContent;
    const author = button.dataset.reviewAuthor;
    const date = button.dataset.reviewDate;
    const views = button.dataset.reviewViews;
    const visibility = button.dataset.reviewVisibility === 'true';
    const priority = parseInt(button.dataset.reviewPriority) || 0;
    const toggleUrl = button.dataset.toggleUrl;
    currentReviewPriority = priority;
    updatePriorityUrl = button.dataset.updatePriorityUrl;

    // update modal content
    document.getElementById('modal-review-title').textContent = title;
    document.getElementById('modal-review-author').textContent = author;
    document.getElementById('modal-review-date').textContent = date;
    document.getElementById('modal-review-views').textContent = views;
    document.getElementById('modal-review-content').textContent = content;

    // add event listeners to listen for priority changes
    const priorityButtons = document.querySelectorAll('[id^="priority-btn-"]');
    priorityButtons.forEach(btn => {
      btn.addEventListener('click', function () {
        const newPriority = parseInt(this.dataset.priority);
        updateReviewPriority(newPriority);
      });
    });
    updateReviewPriorityDisplay(priority, priorityButtons);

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
        });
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

    // handle priority update events 
    function updateReviewPriority(newPriority) {
      fetch(updatePriorityUrl, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          priority: newPriority
        })
      }).then(response => response.json()).then(data => {
        if (data.success) {
          currentReviewPriority = newPriority;
          updateReviewPriorityDisplay(newPriority, priorityButtons);
          const noteElement = document.getElementById('modal-priority-note');
          noteElement.textContent = 'Priority updated!';
          noteElement.className = 'small text-success';

          // reload page to update tables
          if (currentReviewPriority === 0 && newPriority > 0 || currentReviewPriority > 0 && newPriority === 0) {
            location.reload();
          }
        } else if (data.error) {
          alert('Error: ' + data.error);
        }
      }).catch(error => {
        console.error('Error updating priority:', error);
        alert('Failed to update priority. Please try again.');
      });
    }
  });
}

/***/ })

},
/******/ function(__webpack_require__) { // webpackRuntimeModules
/******/ var __webpack_exec__ = function(moduleId) { return __webpack_require__(__webpack_require__.s = moduleId); }
/******/ __webpack_require__.O(0, ["vendors-node_modules_hotwired_turbo-rails_app_javascript_turbo_index_js-node_modules_rails_uj-04be99"], function() { return __webpack_exec__("./app/packs/entrypoints/application.js"); });
/******/ var __webpack_exports__ = __webpack_require__.O();
/******/ }
]);
//# sourceMappingURL=application.js.map