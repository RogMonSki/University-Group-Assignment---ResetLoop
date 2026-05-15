import Rails from "@rails/ujs";
import "bootstrap";
import { Modal } from "bootstrap";
import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import CharterFormController from "../controllers/charter_form_controller"
import TutorialController from "../controllers/tutorial_controller"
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
application.register("tutorial", TutorialController)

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

  const celebrationModal = document.getElementById('reset-celebration-modal');
  if (celebrationModal && dashboard && dashboard.dataset.showResetCelebration === 'true') {
    new Modal(celebrationModal).show();
    import('canvas-confetti').then((module) => {
      const confetti = module.default;
      confetti({ particleCount: 150, spread: 80, origin: { y: 0.6 } });
    });
  }

  const tutorialModal = document.getElementById('tutorial-modal');
  if (tutorialModal && dashboard && dashboard.dataset.showTutorial === 'true') {
    const modal = new Modal(tutorialModal, { backdrop: 'static', keyboard: false });
    modal.show();

    const steps = tutorialModal.querySelectorAll('.tutorial-step');
    const totalSteps = steps.length;
    const prevBtn = document.getElementById('tutorial-prev');
    const nextBtn = document.getElementById('tutorial-next');
    const dismissForm = tutorialModal.querySelector('form[data-testid="dismiss-tutorial"]');

    let currentStep = 0;

    function showStep(step) {
      for (let i = 0; i < totalSteps; i++) {
        if (steps[i]) steps[i].style.display = (i === step) ? '' : 'none';
      }
      if (prevBtn) prevBtn.style.display = (step === 0) ? 'none' : '';
      if (nextBtn) {
        nextBtn.innerHTML = (step === totalSteps - 1)
          ? 'Get Started'
          : 'Next <i class="bi-arrow-right ms-1"></i>';
      }
    }

    showStep(0);

    function dismiss() {
      if (dismissForm) dismissForm.requestSubmit();
    }

    if (prevBtn) {
      prevBtn.addEventListener('click', () => {
        if (currentStep > 0) { currentStep--; showStep(currentStep); }
      });
    }

    if (nextBtn) {
      nextBtn.addEventListener('click', () => {
        if (currentStep < totalSteps - 1) { currentStep++; showStep(currentStep); }
        else { dismiss(); }
      });
    }

    tutorialModal.addEventListener('click', (e) => {
      if (e.target.hasAttribute('data-tutorial-dismiss') || e.target.closest('[data-tutorial-dismiss]')) {
        dismiss();
      }
    });
  }
});
