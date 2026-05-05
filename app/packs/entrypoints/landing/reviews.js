export function addReviewModalListener() {
  const listContainer = document.querySelector('#review-links');
  const displayContainer = document.querySelector('#main-review-display');

  if (listContainer) {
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
          card.classList.remove('d-none');
        } else {
          card.classList.add('d-none');
        }
      });

        // update mobile counter
        updateMobileReviewCounter();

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

  // Mobile review navigation
  setupMobileReviewNavigation();
}

function getVisibleReviewIndex(cards) {
  for (let i = 0; i < cards.length; i++) {
    if (!cards[i].classList.contains('d-none')) return i;
  }
  return 0;
}

function updateReviewNavigation(cards, index) {
  const prevBtn = document.getElementById('mobile-prev-review');
  const nextBtn = document.getElementById('mobile-next-review');
  const counter = document.getElementById('mobile-review-counter');

  if (prevBtn) prevBtn.disabled = index === 0;
  if (nextBtn) nextBtn.disabled = index === cards.length - 1;
  if (counter) {
    counter.textContent = `${index + 1} / ${cards.length}`;
  }
}

function showReview(cards, index) {
  cards.forEach((card, i) => {
    if (i === index) {
      card.classList.remove('d-none');
    } else {
      card.classList.add('d-none');
    }
  });

  updateReviewNavigation(cards, index);

  const reviewId = cards[index].getAttribute('data-review-id');
  if (reviewId) {
    fetch(`/reviews/${reviewId}/increment_views`, {
      method: 'PATCH',
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Content-Type': 'application/json'
      }
    });
  }
}

function setupMobileReviewNavigation() {
  const prevBtn = document.getElementById('mobile-prev-review');
  const nextBtn = document.getElementById('mobile-next-review');
  const displayContainer = document.querySelector('#main-review-display');

  if (!prevBtn || !nextBtn || !displayContainer) return;

  const cards = displayContainer.querySelectorAll('.full-review-card');
  if (cards.length === 0) return;

  prevBtn.addEventListener('click', () => {
    const currentIndex = getVisibleReviewIndex(cards);
    if (currentIndex > 0) {
      showReview(cards, currentIndex - 1);
    }
  });

  nextBtn.addEventListener('click', () => {
    const currentIndex = getVisibleReviewIndex(cards);
    if (currentIndex < cards.length - 1) {
      showReview(cards, currentIndex + 1);
    }
  });

  // Ensure first review is visible on init
  showReview(cards, 0);
}

function updateMobileReviewCounter() {
  const displayContainer = document.querySelector('#main-review-display');
  if (!displayContainer) return;

  const cards = displayContainer.querySelectorAll('.full-review-card');
  if (cards.length === 0) return;

  const visibleIndex = getVisibleReviewIndex(cards);
  updateReviewNavigation(cards, visibleIndex);
}

function getReviewOrderFromPriority(priority){
  switch (priority) {
    case 1:
      return "First"
    case 2:
      return "Second"
    case 3:
      return "Third"
    default:
      return "Not featured"
  }
}


function updateReviewPriorityDisplay(priority, priorityButtons){
  const priorityBadge = document.getElementById('modal-priority-badge')
  const priorityNote = document.getElementById('modal-priority-badge')
  
  if (priority == 0){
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
    if (btnPriority === priority){
       btn.classList.remove('btn-outline-secondary', 'btn-outline-primary');
          btn.classList.add(btnPriority === 0 ? 'btn-secondary' : 'btn-primary');
        } else {
          btn.classList.remove('btn-secondary', 'btn-primary');
          btn.classList.add(btnPriority === 0 ? 'btn-outline-secondary' : 'btn-outline-primary');
    }
  });
}

export function openAdminReviewModal() {
  const modal = document.getElementById('manage-review-modal');
  if (!modal) return;

  // these are dynamically populated by the event listener
  // outside the event listener so they persist
  let currentReviewPriority = 0;
  let updatePriorityUrl = null;

  // query priority buttons once — they are static DOM elements in the modal
  const priorityButtons = document.querySelectorAll('[id^="priority-btn-"]');

  // attach priority button listeners ONCE to prevent accumulation on repeated modal opens
  priorityButtons.forEach(btn => {
    btn.addEventListener('click', function() {
      const newPriority = parseInt(this.dataset.priority);
      updateReviewPriority(newPriority, currentReviewPriority, updatePriorityUrl, priorityButtons);
    });
  });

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
            'X-CSRF-Token': document.querySelector('[name="csrf-token"]')?.content,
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

  // handle priority update events — defined once at module scope, not redefined on every modal open
  function updateReviewPriority(newPriority, oldPriority, url, buttons) {
    fetch(url, {
      method: 'PATCH',
      headers: {
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]')?.content,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ priority: newPriority })
    })
    .then(response => {
      if (!response.ok) throw new Error('Network response was not ok');
      return response.json();
    })
    .then(data => {
      if (data.success) {
        currentReviewPriority = newPriority;
        updateReviewPriorityDisplay(newPriority, buttons);

        const noteElement = document.getElementById('modal-priority-note');
        noteElement.textContent = 'Priority updated!';
        noteElement.className = 'small text-success';

        // reload page to update tables
        if ((oldPriority === 0 && newPriority > 0) || (oldPriority > 0 && newPriority === 0)) {
          location.reload();
        }
      } else if (data.error) {
        alert('Error: ' + data.error);
      }
    })
    .catch(error => {
      console.error('Error updating priority:', error);
      alert('Failed to update priority. Please try again.');
    });
  }
}