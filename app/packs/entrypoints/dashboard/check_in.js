export function initCheckIn() {
  const overlay = document.getElementById('check-in-overlay');
  const openBtn = document.getElementById('check-in-btn');
  const closeBtn = document.getElementById('check-in-close');

  if (!overlay || !openBtn) return;

  openBtn.addEventListener('click', function () {
    overlay.classList.add('active');
  });

  closeBtn?.addEventListener('click', function () {
    overlay.classList.remove('active');
  });

  overlay.addEventListener('click', function (e) {
    if (e.target === overlay) {
      overlay.classList.remove('active');
    }
  });

  const typeButtons = overlay.querySelectorAll('.check-in-type-btn');
  const forms = overlay.querySelectorAll('.check-in-form');

  typeButtons.forEach(function (btn) {
    btn.addEventListener('click', function () {
      typeButtons.forEach(function (b) { b.classList.remove('active'); });
      btn.classList.add('active');

      var selectedType = btn.getAttribute('data-type');
      forms.forEach(function (form) { form.classList.add('d-none'); });

      var targetForm = document.getElementById('check-in-form-' + selectedType);
      if (targetForm) {
        targetForm.classList.remove('d-none');
      }
    });
  });

  var photoUploadArea = document.getElementById('photo-upload-area');
  var photoInput = document.getElementById('photo-input');
  if (photoUploadArea && photoInput) {
    photoUploadArea.addEventListener('click', function () {
      photoInput.click();
    });
  }

  var videoUploadArea = document.getElementById('video-upload-area');
  var videoInput = document.getElementById('video-input');
  if (videoUploadArea && videoInput) {
    videoUploadArea.addEventListener('click', function () {
      videoInput.click();
    });
  }

  var recordBtn = document.getElementById('voice-record-btn');
  var voiceStatus = document.getElementById('voice-status');
  if (recordBtn && voiceStatus) {
    recordBtn.addEventListener('mousedown', function () {
      recordBtn.classList.add('recording');
      voiceStatus.textContent = 'Recording...';
    });

    recordBtn.addEventListener('mouseup', function () {
      recordBtn.classList.remove('recording');
      voiceStatus.textContent = 'Press and hold to record';
    });

    recordBtn.addEventListener('mouseleave', function () {
      recordBtn.classList.remove('recording');
      voiceStatus.textContent = 'Press and hold to record';
    });
  }
}
