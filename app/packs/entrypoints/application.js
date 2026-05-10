import Rails from "@rails/ujs";
import "bootstrap";
import { Modal } from "bootstrap";
import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import CharterFormController from "../controllers/charter_form_controller"
import { faqAccordionClickTracking } from "./landing/faq";
import { addReviewModalListener } from "./landing/reviews";
import { openAdminReviewModal } from "./landing/reviews";
import { featureTracking } from "./landing/features"
import { initCheckIn } from "./dashboard/check_in"
import { initAdminCheckIns, initAdminGroups } from "./dashboard/admin"
import "chartkick/chart.js"

Rails.start();

// Initialize Stimulus
const application = Application.start()
application.register("charter-form", CharterFormController)

document.addEventListener("DOMContentLoaded", () => {
  faqAccordionClickTracking();
});

// adding this to turbo load ensures both content loaded by rails and turbo gets found
document.addEventListener("turbo:load", () => {
  featureTracking();
  addReviewModalListener();
  openAdminReviewModal();
  initCheckIn();
  initAdminCheckIns();
  initAdminGroups();

  const flaggedModal = document.getElementById('flagged-check-ins-modal');
  if (flaggedModal) new Modal(flaggedModal).show();

  const resetModal = document.getElementById('reset-popup-modal');
  const dashboard = document.querySelector('.customer-dashboard');
  if (resetModal && dashboard && dashboard.dataset.showResetPopup === 'true') {
    new Modal(resetModal, { backdrop: 'static', keyboard: false }).show();
  }
});
