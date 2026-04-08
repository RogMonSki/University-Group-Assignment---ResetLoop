const TYPE_BADGE_CLASSES = {
  text: 'bg-secondary',
  photo: 'bg-primary',
  video: 'bg-danger',
  voice: 'bg-warning text-dark',
};

export function initAdminCheckIns() {
  const modal = document.getElementById('check-in-detail-modal');
  if (!modal) return;

  modal.addEventListener('show.bs.modal', (event) => {
    const btn = event.relatedTarget;
    if (!btn) return;

    const { name, email, title, type, caption, mediaUrl, mediaType } = btn.dataset;

    modal.querySelector('#modal-checkin-name').textContent = name || '—';
    modal.querySelector('#modal-checkin-email').textContent = email || '—';
    modal.querySelector('#modal-checkin-title').textContent = title || '—';

    const typeBadge = modal.querySelector('#modal-checkin-type-badge');
    typeBadge.textContent = type ? type.charAt(0).toUpperCase() + type.slice(1) : '';
    typeBadge.className = `badge ${TYPE_BADGE_CLASSES[type] || 'bg-secondary'}`;

    const captionSection = modal.querySelector('#modal-checkin-caption-section');
    const captionEl = modal.querySelector('#modal-checkin-caption');
    if (caption) {
      captionSection.classList.remove('d-none');
      captionEl.textContent = caption;
    } else {
      captionSection.classList.add('d-none');
    }

    const mediaSection = modal.querySelector('#modal-checkin-media-section');
    const mediaContainer = modal.querySelector('#modal-checkin-media-container');
    mediaContainer.replaceChildren();

    if (mediaUrl) {
      mediaSection.classList.remove('d-none');
      let mediaEl;
      if (mediaType === 'photo') {
        mediaEl = document.createElement('img');
        mediaEl.src = mediaUrl;
        mediaEl.className = 'img-fluid rounded';
        mediaEl.alt = 'Check-in photo';
      } else if (mediaType === 'video') {
        mediaEl = document.createElement('video');
        mediaEl.src = mediaUrl;
        mediaEl.controls = true;
        mediaEl.className = 'w-100 rounded';
      } else if (mediaType === 'voice') {
        mediaEl = document.createElement('audio');
        mediaEl.src = mediaUrl;
        mediaEl.controls = true;
        mediaEl.className = 'w-100';
      }
      if (mediaEl) mediaContainer.appendChild(mediaEl);
    } else {
      mediaSection.classList.add('d-none');
    }
  });
}
