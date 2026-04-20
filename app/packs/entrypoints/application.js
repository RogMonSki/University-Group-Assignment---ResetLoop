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
import { initAdminCheckIns } from "./dashboard/admin"
<<<<<<< HEAD
import "chartkick/chart.js"
=======
>>>>>>> 3dd2021491a170f9c4fb3d243e4f1a43891a8f88

Rails.start();

// Initialize Stimulus
const application = Application.start()
application.register("charter-form", CharterFormController)

document.addEventListener("DOMContentLoaded", () => {
  faqAccordionClickTracking();
  featureTracking();
});

// adding this to turbo load ensures both content loaded by rails and turbo gets found
document.addEventListener("turbo:load", () => {
  addReviewModalListener();
  openAdminReviewModal();
  initCheckIn();
  initAdminCheckIns();

  const flaggedModal = document.getElementById('flagged-check-ins-modal');
  if (flaggedModal) new Modal(flaggedModal).show();
});
