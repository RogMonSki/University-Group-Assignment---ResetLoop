import Rails from "@rails/ujs";
import "bootstrap";
import { Modal } from "bootstrap";
import "@hotwired/turbo-rails"
import { faqAccordionClickTracking } from "./landing/faq";
import { addReviewModalListener } from "./landing/reviews";
import { openAdminReviewModal } from "./landing/reviews";
import { featureTracking } from "./landing/features"
import { initCheckIn } from "./dashboard/check_in"
import { initAdminCheckIns } from "./dashboard/admin"
import "chartkick/chart.js"

Rails.start();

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
