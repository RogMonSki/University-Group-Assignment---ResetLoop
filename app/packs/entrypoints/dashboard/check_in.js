export function initCheckIn() {
  var overlay = document.getElementById('check-in-overlay');
  var openBtn = document.getElementById('check-in-btn');
  var closeBtn = document.getElementById('check-in-close');

  if (!overlay || !openBtn) return;

  openBtn.addEventListener('click', function () {
    overlay.classList.add('active');
  });

  closeBtn?.addEventListener('click', function () {
    overlay.classList.remove('active');
    resetVideoForm();
    resetTextForm();
    resetVoiceForm();
  });

  overlay.addEventListener('click', function (e) {
    if (e.target === overlay) {
      overlay.classList.remove('active');
      resetVideoForm();
      resetTextForm();
      resetVoiceForm();
    }
  });

  var typeButtons = overlay.querySelectorAll('.check-in-type-btn');
  var forms = overlay.querySelectorAll('.check-in-form');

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

      resetVideoForm();
      var targetForm = document.getElementById('check-in-form-' + selectedType);
      if (targetForm) {
        targetForm.classList.remove('d-none');
      }

      resetVideoForm();
      resetPhotoForm();
      resetTextForm();
      resetVoiceForm(); 
  });
  // ─── Photo ───────────────────────────────────────────────────────────────

  var photoUploadArea = document.getElementById('photo-upload-area');
  var photoInput = document.getElementById('photo-input');
  if (photoUploadArea && photoInput) {
    // Click - file select
    photoUploadArea.addEventListener('click', function (e) {
      if (e.target !== photoInput) {
        photoInput.click();
      }
    });
    // Drag and drop
    photoUploadArea.addEventListener('dragover', function (e) {
      e.preventDefault();
      photoUploadArea.classList.add('drag-over');
    });
    photoUploadArea.addEventListener('dragleave', function () {
      photoUploadArea.classList.remove('drag-over');
    });
    photoUploadArea.addEventListener('drop', function (e) {
      e.preventDefault();
      photoUploadArea.classList.remove('drag-over');
      if (e.dataTransfer.files.length > 0) {
        photoInput.files = e.dataTransfer.files;
        photoInput.dispatchEvent(new Event('change'));
      }
    });
    // Change file, preview and validation check
    photoInput.addEventListener('change', function () {
      var file = photoInput.files[0];
      if (!file) return;

      var errorEl = document.getElementById('photo-validation-error');
      errorEl.classList.add('d-none');
      errorEl.textContent = '';

      var allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
      if (allowedTypes.indexOf(file.type) === -1) {
        showPhotoError('Please select a JPG, PNG, GIF, or WEBP image.');
        photoInput.value = '';
        return;
      }
      // Validate 10MB
      if (file.size > 10 * 1024 * 1024) { 
        showPhotoError('Photo must be less than 10MB.');
        photoInput.value = '';
        return;
      }
      
      var photoPreview = document.getElementById('photo-preview');
      photoPreview.src = URL.createObjectURL(file);

      document.getElementById('photo-upload-area').classList.add('d-none');
      document.getElementById('photo-preview-area').classList.remove('d-none');
      document.getElementById('photo-caption-area').classList.remove('d-none');
      document.getElementById('photo-submit-area').classList.remove('d-none');

      var sizeMB = (file.size / (1024 * 1024)).toFixed(1);
      document.getElementById('photo-file-info').textContent = file.name + ' (' + sizeMB + 'MB)';
    });
  }
  // Select other file button
  var photoChangeBtn = document.getElementById('photo-change-btn');
  if (photoChangeBtn) {
    photoChangeBtn.addEventListener('click', function () {
      resetPhotoForm();
      photoInput.click();
    });
  }
  // Submit form
  var photoSubmitBtn = document.getElementById('photo-submit-btn');
  if (photoSubmitBtn) {
    photoSubmitBtn.addEventListener('click', function () {
      if (!photoInput.files[0]) {
        showPhotoError('Please select a photo first.');
        return;
      }

      photoSubmitBtn.disabled = true;
      photoSubmitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Uploading...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'photo');
      formData.append('check_in[media]', photoInput.files[0]);

      var caption = document.getElementById('photo-caption');
      if (caption && caption.value.trim()) {
        formData.append('check_in[caption]', caption.value.trim());
      }

      var tagsInput = document.getElementById('global-check-in-tags');
      if (tagsInput && tagsInput.value.trim()) {
        formData.append('check_in[tags]', tagsInput.value.trim());
      }

      fetch('/dashboard/check_ins', {
        method: 'POST',
        headers: {
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
        },
        body: formData
      })
      .then(function (response) {
        return response.json().then(function (data) {
          return { ok: response.ok, data: data };
        });
      })
      .then(function (result) {
        if (result.ok && result.data.success) {
          document.getElementById('photo-submit-area').classList.add('d-none');
          document.getElementById('photo-success-message').classList.remove('d-none');
          setTimeout(function () {
            var overlay = document.getElementById('check-in-overlay');
            if (overlay) overlay.classList.remove('active');
            resetPhotoForm();
            window.location.reload();
          }, 1500);
        } else {
          var errors = result.data.errors ? result.data.errors.join(', ') : 'Something went wrong.';
          showPhotoError(errors);
          resetPhotoSubmitBtn();
        }
      })
      .catch(function () {
        showPhotoError('Network error. Please try again.');
        resetPhotoSubmitBtn();
      });
    });
  }
  // Helper function
  function showPhotoError(message) {
    var errorEl = document.getElementById('photo-validation-error');
    errorEl.textContent = message;
    errorEl.classList.remove('d-none');
  }
  function resetPhotoSubmitBtn() {
    if (photoSubmitBtn) {
      photoSubmitBtn.disabled = false;
      photoSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
  }

  function resetPhotoForm() {
    var photoPreview = document.getElementById('photo-preview');
    if (photoPreview && photoPreview.src) {
      URL.revokeObjectURL(photoPreview.src);
      photoPreview.src = '';
    }
    document.getElementById('photo-upload-area')?.classList.remove('d-none');
    document.getElementById('photo-preview-area')?.classList.add('d-none');
    document.getElementById('photo-caption-area')?.classList.add('d-none');
    document.getElementById('photo-submit-area')?.classList.add('d-none');
    document.getElementById('photo-success-message')?.classList.add('d-none');
    document.getElementById('photo-validation-error')?.classList.add('d-none');
    
    if (document.getElementById('photo-caption')) document.getElementById('photo-caption').value = '';
    if (document.getElementById('photo-input')) document.getElementById('photo-input').value = '';
    
    resetPhotoSubmitBtn();
  }


  // ─── Video ───────────────────────────────────────────────────────────────

  var videoUploadArea = document.getElementById('video-upload-area');
  var videoInput = document.getElementById('video-input');
  if (videoUploadArea && videoInput) {
    videoUploadArea.addEventListener('click', function (e) {
      if (e.target !== videoInput) {
        videoInput.click();
      }
    });

    videoUploadArea.addEventListener('dragover', function (e) {
      e.preventDefault();
      videoUploadArea.classList.add('drag-over');
    });
    videoUploadArea.addEventListener('dragleave', function () {
      videoUploadArea.classList.remove('drag-over');
    });
    videoUploadArea.addEventListener('drop', function (e) {
      e.preventDefault();
      videoUploadArea.classList.remove('drag-over');
      if (e.dataTransfer.files.length > 0) {
        videoInput.files = e.dataTransfer.files;
        videoInput.dispatchEvent(new Event('change'));
      }
    });
  }

  if (videoInput) {
    videoInput.addEventListener('change', function () {
      var file = videoInput.files[0];
      if (!file) return;

      var errorEl = document.getElementById('video-validation-error');
      errorEl.classList.add('d-none');
      errorEl.textContent = '';

      var allowedTypes = ['video/mp4', 'video/quicktime', 'video/x-msvideo'];
      if (allowedTypes.indexOf(file.type) === -1) {
        showVideoError('Please select an MP4, MOV, or AVI video file.');
        videoInput.value = '';
        return;
      }

      if (file.size > 50 * 1024 * 1024) {
        showVideoError('Video must be less than 50MB. Your file is ' + (file.size / (1024 * 1024)).toFixed(1) + 'MB.');
        videoInput.value = '';
        return;
      }

      var videoPreview = document.getElementById('video-preview');
      var objectUrl = URL.createObjectURL(file);
      videoPreview.src = objectUrl;

      videoPreview.addEventListener('loadedmetadata', function onMeta() {
        videoPreview.removeEventListener('loadedmetadata', onMeta);
        if (videoPreview.duration > 300) {
          showVideoError('Video must be 5 minutes or less. Your video is ' + Math.ceil(videoPreview.duration / 60) + ' minutes.');
          URL.revokeObjectURL(objectUrl);
          videoPreview.src = '';
          videoInput.value = '';
          return;
        }

        document.getElementById('video-upload-area').classList.add('d-none');
        document.getElementById('video-preview-area').classList.remove('d-none');
        document.getElementById('video-caption-area').classList.remove('d-none');
        document.getElementById('video-submit-area').classList.remove('d-none');

        var sizeMB = (file.size / (1024 * 1024)).toFixed(1);
        var durationMin = Math.floor(videoPreview.duration / 60);
        var durationSec = Math.floor(videoPreview.duration % 60);
        document.getElementById('video-file-info').textContent =
          file.name + ' (' + sizeMB + 'MB, ' + durationMin + ':' + (durationSec < 10 ? '0' : '') + durationSec + ')';
      });
    });
  }

  var changeBtn = document.getElementById('video-change-btn');
  if (changeBtn) {
    changeBtn.addEventListener('click', function () {
      resetVideoForm();
      videoInput.click();
    });
  }

  var videoSubmitBtn = document.getElementById('video-submit-btn');
  if (videoSubmitBtn) {
    videoSubmitBtn.addEventListener('click', function () {
      if (!videoInput.files[0]) {
        showVideoError('Please select a video first.');
        return;
      }

      videoSubmitBtn.disabled = true;
      videoSubmitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Uploading...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'video');
      formData.append('check_in[media]', videoInput.files[0]);

      var caption = document.getElementById('video-caption');
      if (caption && caption.value.trim()) {
        formData.append('check_in[caption]', caption.value.trim());
      }

      submitCheckIn(formData, {
        onSuccess: function () {
          document.getElementById('video-submit-area').classList.add('d-none');
          document.getElementById('video-success-message').classList.remove('d-none');
          setTimeout(function () {
            overlay.classList.remove('active');
            resetVideoForm();
            window.location.reload();
          }, 1500);
        },
        onError: function (message) {
          showVideoError(message);
          videoSubmitBtn.disabled = false;
          videoSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
        }
      });
    });
  }

  // ─── Text ─────────────────────────────────────────────────────────────────

  var textSubmitBtn = document.getElementById('text-submit-btn');
  if (textSubmitBtn) {
    textSubmitBtn.addEventListener('click', function () {
      var text = document.getElementById('check-in-text').value.trim();

      if (!text) {
        showError('text-validation-error', 'Please write something before submitting.');
        return;
      }

      textSubmitBtn.disabled = true;
      textSubmitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Submitting...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'text');
      formData.append('check_in[caption]', text);

      submitCheckIn(formData, {
        onSuccess: function () {
          document.getElementById('text-submit-btn').classList.add('d-none');
          document.getElementById('text-success-message').classList.remove('d-none');
          setTimeout(function () {
            overlay.classList.remove('active');
            resetTextForm();
            window.location.reload();
          }, 1500);
        },
        onError: function (message) {
          showError('text-validation-error', message);
          textSubmitBtn.disabled = false;
          textSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
        }
      });
    });
  }

  // ─── Voice ───────────────────────────────────────────────────────────────

  var recordBtn = document.getElementById('voice-record-btn');
  var voiceStatus = document.getElementById('voice-status');
  var mediaRecorder, audioChunks = [], audioBlob = null;

  if (recordBtn && voiceStatus) {
    recordBtn.addEventListener('mousedown', async function () {
      try {
        var stream = await navigator.mediaDevices.getUserMedia({ audio: true });
        audioChunks = [];

        var mimeType = MediaRecorder.isTypeSupported('audio/webm') ? 'audio/webm' : 'audio/mp4';
        mediaRecorder = new MediaRecorder(stream, { mimeType: mimeType });

        mediaRecorder.ondataavailable = function (e) {
          if (e.data.size > 0) audioChunks.push(e.data);
        };

        mediaRecorder.onstop = function () {
          audioBlob = new Blob(audioChunks, { type: mimeType });
          var audioUrl = URL.createObjectURL(audioBlob);
          var audioPreview = document.getElementById('voice-preview');
          audioPreview.src = audioUrl;

          document.getElementById('voice-preview-area').classList.remove('d-none');
          voiceStatus.textContent = 'Recording complete. Preview below.';

          stream.getTracks().forEach(function (track) { track.stop(); });
        };

        mediaRecorder.start();
        recordBtn.classList.add('recording');
        voiceStatus.textContent = 'Recording...';

      } catch (err) {
        showError('voice-validation-error', 'Microphone access denied. Please allow microphone access and try again.');
      }
    });

    recordBtn.addEventListener('mouseup', function () {
      if (mediaRecorder && mediaRecorder.state === 'recording') {
        mediaRecorder.stop();
        recordBtn.classList.remove('recording');
      }
    });

    recordBtn.addEventListener('mouseleave', function () {
      if (mediaRecorder && mediaRecorder.state === 'recording') {
        mediaRecorder.stop();
        recordBtn.classList.remove('recording');
      }
    });
  }

  var voiceSubmitBtn = document.getElementById('voice-submit-btn');
  if (voiceSubmitBtn) {
    voiceSubmitBtn.addEventListener('click', function () {
      if (!audioBlob) {
        showError('voice-validation-error', 'Please record a voice note first.');
        return;
      }

      voiceSubmitBtn.disabled = true;
      voiceSubmitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Uploading...';

      var extension = audioBlob.type.includes('webm') ? 'webm' : 'mp4';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'voice');
      formData.append('check_in[media]', audioBlob, 'voice_note.' + extension);

      submitCheckIn(formData, {
        onSuccess: function () {
          document.getElementById('voice-submit-btn').classList.add('d-none');
          document.getElementById('voice-success-message').classList.remove('d-none');
          setTimeout(function () {
            overlay.classList.remove('active');
            resetVoiceForm();
            window.location.reload();
          }, 1500);
        },
        onError: function (message) {
          showError('voice-validation-error', message);
          voiceSubmitBtn.disabled = false;
          voiceSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
        }
      });
    });
  }

  var voiceRerecordBtn = document.getElementById('voice-rerecord-btn');
  if (voiceRerecordBtn) {
    voiceRerecordBtn.addEventListener('click', resetVoiceForm);
  }

  // ─── Shared helpers ───────────────────────────────────────────────────────

  function submitCheckIn(formData, callbacks) {
    fetch('/dashboard/check_ins', {
      method: 'POST',
      headers: { 'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content },
      body: formData
    })
    .then(function (response) {
      return response.json().then(function (data) {
        return { ok: response.ok, data: data };
      });
    })
    .then(function (result) {
      if (result.ok && result.data.success) {
        callbacks.onSuccess();
      } else {
        var message = result.data.errors ? result.data.errors.join(', ') : 'Something went wrong.';
        callbacks.onError(message);
      }
    })
    .catch(function () {
      callbacks.onError('Network error. Please try again.');
    });
  }

  function showError(elementId, message) {
    var el = document.getElementById(elementId);
    if (el) {
      el.textContent = message;
      el.classList.remove('d-none');
    }
  }

  function showVideoError(message) {
    showError('video-validation-error', message);
  }

  function resetTextForm() {
    var textArea = document.getElementById('check-in-text');
    if (textArea) textArea.value = '';
    var btn = document.getElementById('text-submit-btn');
    if (btn) {
      btn.disabled = false;
      btn.classList.remove('d-none');
      btn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
    var successMsg = document.getElementById('text-success-message');
    if (successMsg) successMsg.classList.add('d-none');
    var errorMsg = document.getElementById('text-validation-error');
    if (errorMsg) errorMsg.classList.add('d-none');
  }

  function resetVoiceForm() {
    audioBlob = null;
    audioChunks = [];
    var preview = document.getElementById('voice-preview');
    if (preview) { URL.revokeObjectURL(preview.src); preview.src = ''; }
    var previewArea = document.getElementById('voice-preview-area');
    if (previewArea) previewArea.classList.add('d-none');
    var btn = document.getElementById('voice-submit-btn');
    if (btn) {
      btn.disabled = false;
      btn.classList.remove('d-none');
      btn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
    var successMsg = document.getElementById('voice-success-message');
    if (successMsg) successMsg.classList.add('d-none');
    var errorMsg = document.getElementById('voice-validation-error');
    if (errorMsg) errorMsg.classList.add('d-none');
    if (voiceStatus) voiceStatus.textContent = 'Press and hold to record';
  }

  function resetVideoForm() {
    var videoPreview = document.getElementById('video-preview');
    if (videoPreview && videoPreview.src) {
      URL.revokeObjectURL(videoPreview.src);
      videoPreview.src = '';
    }

    var uploadArea = document.getElementById('video-upload-area');
    if (uploadArea) uploadArea.classList.remove('d-none');

    var previewArea = document.getElementById('video-preview-area');
    if (previewArea) previewArea.classList.add('d-none');

    var captionArea = document.getElementById('video-caption-area');
    if (captionArea) captionArea.classList.add('d-none');

    var submitArea = document.getElementById('video-submit-area');
    if (submitArea) submitArea.classList.add('d-none');

    var successMsg = document.getElementById('video-success-message');
    if (successMsg) successMsg.classList.add('d-none');

    var errorMsg = document.getElementById('video-validation-error');
    if (errorMsg) errorMsg.classList.add('d-none');

    var captionInput = document.getElementById('video-caption');
    if (captionInput) captionInput.value = '';

    var vidInput = document.getElementById('video-input');
    if (vidInput) vidInput.value = '';

    var vidSubmitBtn = document.getElementById('video-submit-btn');
    if (vidSubmitBtn) {
      vidSubmitBtn.disabled = false;
      vidSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
  }
}