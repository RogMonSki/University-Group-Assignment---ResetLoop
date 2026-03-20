import Rails from "@rails/ujs";
import "bootstrap";
import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import CharterFormController from "../controllers/charter_form_controller"
import { faqAccordionClickTracking } from "./landing/faq";
import { addReviewModalListener } from "./landing/reviews";
import { openAdminReviewModal } from "./landing/reviews";
import { featureTracking } from "./landing/features"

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
});
