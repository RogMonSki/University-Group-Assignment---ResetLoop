"use strict";
(self["webpackChunkapp"] = self["webpackChunkapp"] || []).push([["landing/faq"],{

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

/***/ })

},
/******/ function(__webpack_require__) { // webpackRuntimeModules
/******/ var __webpack_exec__ = function(moduleId) { return __webpack_require__(__webpack_require__.s = moduleId); }
/******/ var __webpack_exports__ = (__webpack_exec__("./app/packs/entrypoints/landing/faq.js"));
/******/ }
]);
//# sourceMappingURL=faq.js.map