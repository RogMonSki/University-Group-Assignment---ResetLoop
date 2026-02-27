"use strict";
(self["webpackChunkapp"] = self["webpackChunkapp"] || []).push([["landing/features"],{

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

/***/ })

},
/******/ function(__webpack_require__) { // webpackRuntimeModules
/******/ var __webpack_exec__ = function(moduleId) { return __webpack_require__(__webpack_require__.s = moduleId); }
/******/ var __webpack_exports__ = (__webpack_exec__("./app/packs/entrypoints/landing/features.js"));
/******/ }
]);
//# sourceMappingURL=features.js.map