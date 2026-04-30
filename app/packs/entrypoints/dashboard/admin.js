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

export function initAdminGroups() {
  const modal = document.getElementById('group-members-modal');
  if (!modal) return;

  modal.addEventListener('show.bs.modal', (event) => {
    const btn = event.relatedTarget;
    if (!btn) return;

    const groupName = btn.dataset.groupName;
    const warnUrl = btn.dataset.warnUrl;
    const leader = JSON.parse(btn.dataset.leader || '{}');
    const members = JSON.parse(btn.dataset.members || '[]');
    const warningsThreshold = 1;

    modal.querySelector('#modal-group-name').textContent = groupName || 'Group';

    const list = modal.querySelector('#modal-members-list');
    list.replaceChildren();

    function buildMemberRow(member, isLeader) {
      const item = document.createElement('div');
      item.className = 'list-group-item d-flex justify-content-between align-items-center';

      const info = document.createElement('div');

      const nameSpan = document.createElement('span');
      nameSpan.className = 'fw-bold';
      nameSpan.textContent = member.name || 'Unknown';
      info.appendChild(nameSpan);

      if (isLeader) {
        const badge = document.createElement('span');
        badge.className = 'badge bg-primary ms-2';
        badge.textContent = 'Leader';
        info.appendChild(badge);
      }

      const warningsSmall = document.createElement('small');
      warningsSmall.className = 'text-muted d-block';
      warningsSmall.textContent = `Warnings: ${member.warnings_count || 0}`;
      info.appendChild(warningsSmall);

      item.appendChild(info);

      if ((member.warnings_count || 0) < warningsThreshold) {
        const warnBtn = document.createElement('button');
        warnBtn.className = 'btn btn-sm btn-outline-warning';
        warnBtn.innerHTML = '<i class="bi bi-exclamation-triangle me-1"></i> Warn';
        warnBtn.addEventListener('click', () => {
          if (!confirm(`Are you sure you want to warn ${member.name}?`)) return;

          fetch(warnUrl, {
            method: 'POST',
            headers: {
              'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.content || '',
              'Content-Type': 'application/json',
              'Accept': 'text/html'
            },
            body: JSON.stringify({ user_id: member.id })
          })
            .then((response) => {
              if (response.redirected || response.ok) {
                location.reload();
              } else {
                alert('Failed to issue warning. Please try again.');
              }
            })
            .catch((error) => {
              console.error('Warning failed:', error);
              alert('Failed to issue warning. Please try again.');
            });
        });
        item.appendChild(warnBtn);
      }

      return item;
    }

    list.appendChild(buildMemberRow(leader, true));

    members.forEach((member) => {
      list.appendChild(buildMemberRow(member, false));
    });
  });
}
