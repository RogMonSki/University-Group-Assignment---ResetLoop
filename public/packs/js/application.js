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


_rails_ujs__WEBPACK_IMPORTED_MODULE_0___default().start();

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

// --- Feature hover and share tracking ---
document.addEventListener("DOMContentLoaded", () => {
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
});

/***/ })

},
/******/ function(__webpack_require__) { // webpackRuntimeModules
/******/ var __webpack_exec__ = function(moduleId) { return __webpack_require__(__webpack_require__.s = moduleId); }
/******/ __webpack_require__.O(0, ["vendors-node_modules_rails_ujs_lib_assets_compiled_rails-ujs_js-node_modules_bootstrap_dist_j-562a5e"], function() { return __webpack_exec__("./app/packs/entrypoints/application.js"); });
/******/ var __webpack_exports__ = __webpack_require__.O();
/******/ }
]);
//# sourceMappingURL=application.js.map