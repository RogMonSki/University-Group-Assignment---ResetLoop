import { Modal } from "bootstrap";

export function initCheckIn() {
  var overlay = document.getElementById('check-in-overlay');
  var openBtn = document.getElementById('check-in-btn');
  var closeBtn = document.getElementById('check-in-close');

  if (!overlay || !openBtn) return;

  // ─── Load More check-ins ─────────────────────────────────────────────────
  var loadMoreBtn = document.getElementById('load-more-check-ins');
  var checkInFeed = document.getElementById('check-in-feed');

  if (loadMoreBtn && checkInFeed) {
    loadMoreBtn.addEventListener('click', function () {
      var offset = parseInt(loadMoreBtn.getAttribute('data-offset'), 10);
      loadMoreBtn.disabled = true;
      loadMoreBtn.textContent = 'Loading...';

      fetch('/dashboard/customer/check_ins?offset=' + offset, {
        headers: { 'Accept': 'application/json' }
      })
        .then(function (r) { return r.json(); })
        .then(function (data) {
          data.check_ins.forEach(function (ci) {
            var item = document.createElement('div');
            item.className = 'list-group-item check-in-feed-item';
            item.innerHTML = checkInItemHtml(ci);
            checkInFeed.appendChild(item);
          });

          var newOffset = offset + data.check_ins.length;
          loadMoreBtn.setAttribute('data-offset', newOffset);

          if (!data.has_more) {
            loadMoreBtn.remove();
          } else {
            loadMoreBtn.disabled = false;
            loadMoreBtn.innerHTML = '<i class="bi-arrow-down me-2"></i>Load More';
          }
        })
        .catch(function () {
          loadMoreBtn.disabled = false;
          loadMoreBtn.innerHTML = '<i class="bi-arrow-down me-2"></i>Load More';
        });
    });
  }

  function checkInItemHtml(ci) {
    var typeIcon = '';
    switch (ci.check_in_type) {
      case 'video': typeIcon = '<i class="bi-camera-video-fill fs-4 text-primary"></i>'; break;
      case 'text': typeIcon = '<i class="bi-chat-text-fill fs-4 text-primary"></i>'; break;
      case 'photo': typeIcon = '<i class="bi-camera-fill fs-4 text-primary"></i>'; break;
      case 'voice': typeIcon = '<i class="bi-mic-fill fs-4 text-primary"></i>'; break;
    }

    var mediaHtml = '';
    if (ci.media_url) {
      if (ci.check_in_type === 'video') {
        mediaHtml = '<video class="rounded" controls preload="metadata"><source src="' + ci.media_url + '"></video>';
      } else if (ci.check_in_type === 'voice') {
        mediaHtml = '<audio class="w-100" controls preload="metadata"><source src="' + ci.media_url + '"></audio>';
      } else if (ci.check_in_type === 'photo') {
        mediaHtml = '<img class="rounded img-fluid mt-2 check-in-photo" src="' + ci.media_url + '" alt="Check-in photo">';
      }
    }

    var captionHtml = ci.caption ? '<p class="mb-2 text-muted">' + escapeHtml(ci.caption) + '</p>' : '';
    var goalsHtml = '';
    if (ci.goals && ci.goals.length > 0) {
      goalsHtml = '<div class="check-in-tagged-goals mt-2">' +
        ci.goals.map(function (g) {
          return '<span class="badge check-in-goal-tag me-1"><i class="bi-flag-fill me-1"></i>' + escapeHtml(g.title) + '</span>';
        }).join('') + '</div>';
    }

    return '<div class="check-in-type-icon">' + typeIcon + '</div>' +
      '<div class="flex-grow-1">' +
        '<div class="check-in-feed-header">' +
          '<span class="badge rounded-pill bg-amber">' + ci.check_in_type.charAt(0).toUpperCase() + ci.check_in_type.slice(1) + '</span>' +
          '<small class="text-muted">' + ci.created_at + '</small>' +
        '</div>' +
        '<p class="fw-semibold mb-1">' + escapeHtml(ci.title) + '</p>' +
        captionHtml +
        mediaHtml +
        goalsHtml +
      '</div>';
  }

  function escapeHtml(text) {
    var div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  // ─── Shared camera state ─────────────────────────────────────────────────

  var activeCameraStream = null;

  function stopCameraStream() {
    if (activeCameraStream) {
      activeCameraStream.getTracks().forEach(function (track) { track.stop(); });
      activeCameraStream = null;
    }
  }

  // ─── Overlay open/close ──────────────────────────────────────────────────

  openBtn.addEventListener('click', function () {
    overlay.classList.add('active');
  });

  closeBtn?.addEventListener('click', function () {
    overlay.classList.remove('active');
    stopCameraStream();
    resetPhotoForm();
    resetVideoForm();
    resetTextForm();
    resetVoiceForm();
    resetGoalSelection();
  });

  overlay.addEventListener('click', function (e) {
    var backdrop = overlay.querySelector('.check-in-overlay-backdrop');
    if (e.target === overlay || e.target === backdrop) {
      overlay.classList.remove('active');
      stopCameraStream();
      resetPhotoForm();
      resetVideoForm();
      resetTextForm();
      resetVoiceForm();
      resetGoalSelection();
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

      stopCameraStream();
      resetVideoForm();
      resetPhotoForm();
      resetTextForm();
      resetVoiceForm();
    });
  });

  // ─── Photo ───────────────────────────────────────────────────────────────

  var photoUploadArea = document.getElementById('photo-upload-area');
  var photoInput = document.getElementById('photo-input');
  var photoCameraBlob = null;
  var photoFacingMode = 'user';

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

  // ─── Photo mode toggle (Upload / Camera) ─────────────────────────────────

  var photoModeUploadBtn = document.getElementById('photo-mode-upload');
  var photoModeCameraBtn = document.getElementById('photo-mode-camera');

  if (photoModeUploadBtn) {
    photoModeUploadBtn.addEventListener('click', function () {
      stopCameraStream();
      photoModeUploadBtn.classList.add('active');
      if (photoModeCameraBtn) photoModeCameraBtn.classList.remove('active');
      document.getElementById('photo-upload-area')?.classList.remove('d-none');
      document.getElementById('photo-camera-area')?.classList.add('d-none');
    });
  }

  if (photoModeCameraBtn) {
    photoModeCameraBtn.addEventListener('click', function () {
      photoModeCameraBtn.classList.add('active');
      if (photoModeUploadBtn) photoModeUploadBtn.classList.remove('active');
      document.getElementById('photo-upload-area')?.classList.add('d-none');
      document.getElementById('photo-camera-area')?.classList.remove('d-none');
      startPhotoCamera();
    });
  }

  async function startPhotoCamera() {
    try {
      stopCameraStream();
      var constraints = { video: { facingMode: photoFacingMode, width: { ideal: 1280 }, height: { ideal: 720 } } };
      activeCameraStream = await navigator.mediaDevices.getUserMedia(constraints);
      var preview = document.getElementById('photo-camera-preview');
      preview.srcObject = activeCameraStream;
      if (photoFacingMode === 'environment') {
        preview.classList.add('rear-camera');
      } else {
        preview.classList.remove('rear-camera');
      }
      document.getElementById('photo-camera-error')?.classList.add('d-none');
    } catch (err) {
      var errorEl = document.getElementById('photo-camera-error');
      if (errorEl) {
        if (err.name === 'NotAllowedError') {
          errorEl.textContent = 'Camera access denied. Please allow camera access in your browser settings and try again.';
        } else if (err.name === 'NotFoundError') {
          errorEl.textContent = 'No camera found on this device.';
        } else {
          errorEl.textContent = 'Could not access camera: ' + err.message;
        }
        errorEl.classList.remove('d-none');
      }
    }
  }

  // Capture button
  var photoCaptureBtn = document.getElementById('photo-capture-btn');
  if (photoCaptureBtn) {
    photoCaptureBtn.addEventListener('click', function () {
      var video = document.getElementById('photo-camera-preview');
      if (!video || !video.srcObject) return;

      var canvas = document.createElement('canvas');
      canvas.width = video.videoWidth;
      canvas.height = video.videoHeight;
      var ctx = canvas.getContext('2d');
      if (photoFacingMode === 'user') {
        ctx.translate(canvas.width, 0);
        ctx.scale(-1, 1);
      }
      ctx.drawImage(video, 0, 0);

      canvas.toBlob(function (blob) {
        photoCameraBlob = blob;
        stopCameraStream();

        var photoPreview = document.getElementById('photo-preview');
        photoPreview.src = URL.createObjectURL(blob);

        document.getElementById('photo-camera-area')?.classList.add('d-none');
        document.getElementById('photo-preview-area')?.classList.remove('d-none');
        document.getElementById('photo-caption-area')?.classList.remove('d-none');
        document.getElementById('photo-submit-area')?.classList.remove('d-none');

        var sizeMB = (blob.size / (1024 * 1024)).toFixed(1);
        document.getElementById('photo-file-info').textContent = 'Camera photo (' + sizeMB + 'MB)';

        var changeBtn = document.getElementById('photo-change-btn');
        if (changeBtn) changeBtn.innerHTML = '<i class="bi-arrow-repeat me-1"></i>Retake Photo';
      }, 'image/jpeg', 0.92);
    });
  }

  // Flip camera (photo)
  var photoFlipBtn = document.getElementById('photo-flip-camera-btn');
  if (photoFlipBtn) {
    photoFlipBtn.addEventListener('click', function () {
      photoFacingMode = (photoFacingMode === 'user') ? 'environment' : 'user';
      startPhotoCamera();
    });
  }

  // Select other file / retake button
  var photoChangeBtn = document.getElementById('photo-change-btn');
  if (photoChangeBtn) {
    photoChangeBtn.addEventListener('click', function () {
      var wasCameraMode = photoModeCameraBtn && photoModeCameraBtn.classList.contains('active');
      resetPhotoForm();
      if (wasCameraMode) {
        photoModeCameraBtn.classList.add('active');
        photoModeUploadBtn?.classList.remove('active');
        document.getElementById('photo-camera-area')?.classList.remove('d-none');
        document.getElementById('photo-upload-area')?.classList.add('d-none');
        startPhotoCamera();
      } else {
        photoInput.click();
      }
    });
  }

  // Submit form
  var photoSubmitBtn = document.getElementById('photo-submit-btn');
  if (photoSubmitBtn) {
    photoSubmitBtn.addEventListener('click', function () {
      var photoFile = (photoInput && photoInput.files[0]) || photoCameraBlob;
      var title = document.getElementById('photo-title').value.trim();

      if (!title) {
        showPhotoError('Please enter a title before submitting.');
        return;
      }

      if (!photoFile) {
        showPhotoError('Please select or capture a photo first.');
        return;
      }

      photoSubmitBtn.disabled = true;
      photoSubmitBtn.textContent = 'Uploading...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'photo');
      formData.append('check_in[title]', title);

      if (photoCameraBlob) {
        formData.append('check_in[media]', photoCameraBlob, 'camera_photo.jpg');
      } else {
        formData.append('check_in[media]', photoInput.files[0]);
      }

      var caption = document.getElementById('photo-caption');
      if (caption && caption.value.trim()) {
        formData.append('check_in[caption]', caption.value.trim());
      }

      showConfirmModal(formData, {
        onSuccess: function () {
          document.getElementById('photo-submit-area').classList.add('d-none');
          document.getElementById('photo-success-message').classList.remove('d-none');
          setTimeout(function () {
            var overlay = document.getElementById('check-in-overlay');
            if (overlay) overlay.classList.remove('active');
            resetPhotoForm();
            Turbo.visit(window.location.href, { action: 'replace' });
          }, 1500);
        },
        onError: function (message) {
          showPhotoError(message);
          resetPhotoSubmitBtn();
        }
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

  function resetVideoSubmitBtn() {
    if (videoSubmitBtn) {
      videoSubmitBtn.disabled = false;
      videoSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
  }

  function resetTextSubmitBtn() {
    if (textSubmitBtn) {
      textSubmitBtn.disabled = false;
      textSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
  }

  function resetVoiceSubmitBtn() {
    if (voiceSubmitBtn) {
      voiceSubmitBtn.disabled = false;
      voiceSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }
  }

  function resetPhotoForm() {
    photoCameraBlob = null;
    stopCameraStream();

    var photoPreview = document.getElementById('photo-preview');
    if (photoPreview && photoPreview.src) {
      URL.revokeObjectURL(photoPreview.src);
      photoPreview.src = '';
    }

    var cameraPreview = document.getElementById('photo-camera-preview');
    if (cameraPreview) cameraPreview.srcObject = null;

    document.getElementById('photo-upload-area')?.classList.remove('d-none');
    document.getElementById('photo-preview-area')?.classList.add('d-none');
    document.getElementById('photo-caption-area')?.classList.add('d-none');
    document.getElementById('photo-submit-area')?.classList.add('d-none');
    document.getElementById('photo-success-message')?.classList.add('d-none');
    document.getElementById('photo-validation-error')?.classList.add('d-none');
    document.getElementById('photo-camera-area')?.classList.add('d-none');
    document.getElementById('photo-camera-error')?.classList.add('d-none');

    // Reset mode toggle to Upload
    document.getElementById('photo-mode-upload')?.classList.add('active');
    document.getElementById('photo-mode-camera')?.classList.remove('active');

    var titleInput = document.getElementById('photo-title');
    if (titleInput) titleInput.value = '';
    if (document.getElementById('photo-caption')) document.getElementById('photo-caption').value = '';
    if (document.getElementById('photo-input')) document.getElementById('photo-input').value = '';

    var photoChangeBtn = document.getElementById('photo-change-btn');
    if (photoChangeBtn) photoChangeBtn.innerHTML = '<i class="bi-arrow-repeat me-1"></i>Choose Different Photo';

    resetPhotoSubmitBtn();
  }


  // ─── Video ───────────────────────────────────────────────────────────────

  var videoUploadArea = document.getElementById('video-upload-area');
  var videoInput = document.getElementById('video-input');
  var videoCameraBlob = null;
  var videoChunks = [];
  var videoMediaRecorder = null;
  var videoRecordingTimer = null;
  var videoRecordingSeconds = 0;
  var videoFacingMode = 'user';
  var videoMirrorAnimFrame = null;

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

      var allowedTypes = ['video/mp4', 'video/quicktime', 'video/x-msvideo', 'video/webm'];
      if (allowedTypes.indexOf(file.type) === -1) {
        showVideoError('Please select an MP4, MOV, AVI, or WebM video file.');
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

  // ─── Video mode toggle (Upload / Camera) ──────────────────────────────────

  var videoModeUploadBtn = document.getElementById('video-mode-upload');
  var videoModeCameraBtn = document.getElementById('video-mode-camera');

  if (videoModeUploadBtn) {
    videoModeUploadBtn.addEventListener('click', function () {
      stopVideoRecording();
      stopCameraStream();
      videoModeUploadBtn.classList.add('active');
      if (videoModeCameraBtn) videoModeCameraBtn.classList.remove('active');
      document.getElementById('video-upload-area')?.classList.remove('d-none');
      document.getElementById('video-camera-area')?.classList.add('d-none');
    });
  }

  if (videoModeCameraBtn) {
    videoModeCameraBtn.addEventListener('click', function () {
      videoModeCameraBtn.classList.add('active');
      if (videoModeUploadBtn) videoModeUploadBtn.classList.remove('active');
      document.getElementById('video-upload-area')?.classList.add('d-none');
      document.getElementById('video-camera-area')?.classList.remove('d-none');
      startVideoCamera();
    });
  }

  async function startVideoCamera() {
    try {
      stopCameraStream();
      var constraints = {
        video: { facingMode: videoFacingMode, width: { ideal: 1280 }, height: { ideal: 720 } },
        audio: true
      };
      activeCameraStream = await navigator.mediaDevices.getUserMedia(constraints);
      var preview = document.getElementById('video-camera-preview');
      preview.srcObject = activeCameraStream;
      if (videoFacingMode === 'environment') {
        preview.classList.add('rear-camera');
      } else {
        preview.classList.remove('rear-camera');
      }
      document.getElementById('video-camera-error')?.classList.add('d-none');
    } catch (err) {
      var errorEl = document.getElementById('video-camera-error');
      if (errorEl) {
        if (err.name === 'NotAllowedError') {
          errorEl.textContent = 'Camera access denied. Please allow camera and microphone access in your browser settings and try again.';
        } else if (err.name === 'NotFoundError') {
          errorEl.textContent = 'No camera found on this device.';
        } else {
          errorEl.textContent = 'Could not access camera: ' + err.message;
        }
        errorEl.classList.remove('d-none');
      }
    }
  }

  // Video record button (click to start/stop)
  var videoCameraRecordBtn = document.getElementById('video-camera-record-btn');
  if (videoCameraRecordBtn) {
    videoCameraRecordBtn.addEventListener('click', function () {
      if (videoMediaRecorder && videoMediaRecorder.state === 'recording') {
        stopVideoRecording();
      } else {
        startVideoRecording();
      }
    });
  }

  function startVideoRecording() {
    if (!activeCameraStream) return;
    videoChunks = [];
    videoCameraBlob = null;

    var mimeType = '';
    if (MediaRecorder.isTypeSupported('video/webm;codecs=vp9,opus')) {
      mimeType = 'video/webm;codecs=vp9,opus';
    } else if (MediaRecorder.isTypeSupported('video/webm;codecs=vp8,opus')) {
      mimeType = 'video/webm;codecs=vp8,opus';
    } else if (MediaRecorder.isTypeSupported('video/webm')) {
      mimeType = 'video/webm';
    } else if (MediaRecorder.isTypeSupported('video/mp4')) {
      mimeType = 'video/mp4';
    }

    var recordingStream = activeCameraStream;
    if (videoFacingMode === 'user') {
      var cameraVideoEl = document.getElementById('video-camera-preview');
      var mirrorCanvas = document.createElement('canvas');
      mirrorCanvas.width = cameraVideoEl.videoWidth || 1280;
      mirrorCanvas.height = cameraVideoEl.videoHeight || 720;
      var mirrorCtx = mirrorCanvas.getContext('2d');
      function drawMirroredFrame() {
        mirrorCtx.save();
        mirrorCtx.translate(mirrorCanvas.width, 0);
        mirrorCtx.scale(-1, 1);
        mirrorCtx.drawImage(cameraVideoEl, 0, 0, mirrorCanvas.width, mirrorCanvas.height);
        mirrorCtx.restore();
        videoMirrorAnimFrame = requestAnimationFrame(drawMirroredFrame);
      }
      drawMirroredFrame();
      var canvasStream = mirrorCanvas.captureStream(30);
      activeCameraStream.getAudioTracks().forEach(function (track) {
        canvasStream.addTrack(track);
      });
      recordingStream = canvasStream;
    }

    var options = mimeType ? { mimeType: mimeType } : {};
    videoMediaRecorder = new MediaRecorder(recordingStream, options);

    videoMediaRecorder.ondataavailable = function (e) {
      if (e.data.size > 0) videoChunks.push(e.data);
    };

    videoMediaRecorder.onstop = function () {
      var actualMime = videoMediaRecorder.mimeType || mimeType || 'video/webm';
      videoCameraBlob = new Blob(videoChunks, { type: actualMime });
      stopCameraStream();
      clearInterval(videoRecordingTimer);

      // Validate size
      if (videoCameraBlob.size > 50 * 1024 * 1024) {
        showVideoError('Recorded video exceeds 50MB. Please record a shorter video.');
        videoCameraBlob = null;
        document.getElementById('video-camera-area')?.classList.remove('d-none');
        startVideoCamera();
        return;
      }

      // Show in existing preview UI
      var videoPreview = document.getElementById('video-preview');
      videoPreview.src = URL.createObjectURL(videoCameraBlob);

      document.getElementById('video-camera-area')?.classList.add('d-none');
      document.getElementById('video-preview-area')?.classList.remove('d-none');
      document.getElementById('video-caption-area')?.classList.remove('d-none');
      document.getElementById('video-submit-area')?.classList.remove('d-none');

      var sizeMB = (videoCameraBlob.size / (1024 * 1024)).toFixed(1);
      var mins = Math.floor(videoRecordingSeconds / 60);
      var secs = videoRecordingSeconds % 60;
      document.getElementById('video-file-info').textContent =
        'Camera recording (' + sizeMB + 'MB, ' + mins + ':' + (secs < 10 ? '0' : '') + secs + ')';

      var videoChangeBtn = document.getElementById('video-change-btn');
      if (videoChangeBtn) videoChangeBtn.innerHTML = '<i class="bi-arrow-repeat me-1"></i>Re-record Video';
    };

    videoMediaRecorder.start(1000);
    videoRecordingSeconds = 0;

    // UI: switch button to recording state
    if (videoCameraRecordBtn) {
      videoCameraRecordBtn.classList.add('recording');
      videoCameraRecordBtn.title = 'Stop recording';
    }

    var timerEl = document.getElementById('video-record-timer');
    if (timerEl) {
      timerEl.classList.remove('d-none');
      timerEl.textContent = '00:00';
    }

    videoRecordingTimer = setInterval(function () {
      videoRecordingSeconds++;
      var mins = Math.floor(videoRecordingSeconds / 60);
      var secs = videoRecordingSeconds % 60;
      if (timerEl) {
        timerEl.textContent = (mins < 10 ? '0' : '') + mins + ':' + (secs < 10 ? '0' : '') + secs;
      }

      // Auto-stop at 5 minutes
      if (videoRecordingSeconds >= 300) {
        stopVideoRecording();
      }
    }, 1000);
  }

  function stopVideoRecording() {
    if (videoMediaRecorder && videoMediaRecorder.state === 'recording') {
      videoMediaRecorder.stop();
    }
    if (videoMirrorAnimFrame) {
      cancelAnimationFrame(videoMirrorAnimFrame);
      videoMirrorAnimFrame = null;
    }
    if (videoCameraRecordBtn) {
      videoCameraRecordBtn.classList.remove('recording');
      videoCameraRecordBtn.title = 'Start recording';
    }
    clearInterval(videoRecordingTimer);
  }

  // Flip camera (video)
  var videoFlipBtn = document.getElementById('video-flip-camera-btn');
  if (videoFlipBtn) {
    videoFlipBtn.addEventListener('click', function () {
      videoFacingMode = (videoFacingMode === 'user') ? 'environment' : 'user';
      startVideoCamera();
    });
  }

  var changeBtn = document.getElementById('video-change-btn');
  if (changeBtn) {
    changeBtn.addEventListener('click', function () {
      var wasCameraMode = videoModeCameraBtn && videoModeCameraBtn.classList.contains('active');
      resetVideoForm();
      if (wasCameraMode) {
        videoModeCameraBtn.classList.add('active');
        videoModeUploadBtn?.classList.remove('active');
        document.getElementById('video-camera-area')?.classList.remove('d-none');
        document.getElementById('video-upload-area')?.classList.add('d-none');
        startVideoCamera();
      } else {
        videoInput.click();
      }
    });
  }

  var videoSubmitBtn = document.getElementById('video-submit-btn');
  if (videoSubmitBtn) {
    videoSubmitBtn.addEventListener('click', function () {
      var videoFile = (videoInput && videoInput.files[0]) || videoCameraBlob;
      var title = document.getElementById('video-title').value.trim();

      if (!title) {
        showVideoError('Please enter a title before submitting.');
        return;
      }

      if (!videoFile) {
        showVideoError('Please select or record a video first.');
        return;
      }

      videoSubmitBtn.disabled = true;
      videoSubmitBtn.textContent = 'Uploading...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'video');
      formData.append('check_in[title]', title);

      if (videoCameraBlob) {
        var ext = videoCameraBlob.type.includes('mp4') ? 'mp4' : 'webm';
        formData.append('check_in[media]', videoCameraBlob, 'camera_video.' + ext);
      } else {
        formData.append('check_in[media]', videoInput.files[0]);
      }

      var caption = document.getElementById('video-caption');
      if (caption && caption.value.trim()) {
        formData.append('check_in[caption]', caption.value.trim());
      }

      showConfirmModal(formData, {
        onSuccess: function () {
          document.getElementById('video-submit-area').classList.add('d-none');
          document.getElementById('video-success-message').classList.remove('d-none');
          setTimeout(function () {
            overlay.classList.remove('active');
            resetVideoForm();
            Turbo.visit(window.location.href, { action: 'replace' });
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
      var title = document.getElementById('text-title').value.trim();
      var text = document.getElementById('check-in-text').value.trim();

      if (!title) {
        showError('text-validation-error', 'Please enter a title before submitting.');
        return;
      }

      textSubmitBtn.disabled = true;
      textSubmitBtn.textContent = 'Submitting...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'text');
      formData.append('check_in[title]', title);
      if (text) formData.append('check_in[caption]', text);

      showConfirmModal(formData, {
        onSuccess: function () {
          document.getElementById('text-submit-btn').classList.add('d-none');
          document.getElementById('text-success-message').classList.remove('d-none');
          setTimeout(function () {
            overlay.classList.remove('active');
            resetTextForm();
            Turbo.visit(window.location.href, { action: 'replace' });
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
  var voiceInput = document.getElementById('voice-input');
  var voiceFile = null;

  if (voiceInput) {
    voiceInput.addEventListener('change', function () {
      var file = voiceInput.files[0];
      if (!file) return;

      var errorEl = document.getElementById('voice-validation-error');
      errorEl.classList.add('d-none');
      errorEl.textContent = '';

      var allowedTypes = ['audio/webm', 'audio/mp4', 'audio/mpeg', 'audio/wav', 'audio/ogg'];
      if (allowedTypes.indexOf(file.type) === -1) {
        showError('voice-validation-error', 'Please select a valid audio file (WEBM, MP4, MP3, WAV, or OGG).');
        voiceInput.value = '';
        return;
      }

      voiceFile = file;
      audioBlob = null;

      var audioPreview = document.getElementById('voice-preview');
      audioPreview.src = URL.createObjectURL(file);
      document.getElementById('voice-preview-area').classList.remove('d-none');
      voiceStatus.textContent = 'File selected: ' + file.name;
    });
  }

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

      } catch {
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
      var title = document.getElementById('voice-title').value.trim();

      if (!title) {
        showError('voice-validation-error', 'Please enter a title before submitting.');
        return;
      }

      if (!audioBlob && !voiceFile) {
        showError('voice-validation-error', 'Please record or upload a voice note first.');
        return;
      }

      voiceSubmitBtn.disabled = true;
      voiceSubmitBtn.textContent = 'Uploading...';

      var formData = new FormData();
      formData.append('check_in[check_in_type]', 'voice');
      formData.append('check_in[title]', title);

      if (voiceFile) {
        formData.append('check_in[media]', voiceFile);
      } else {
        var extension = audioBlob.type.includes('webm') ? 'webm' : 'mp4';
        formData.append('check_in[media]', audioBlob, 'voice_note.' + extension);
      }

      showConfirmModal(formData, {
        onSuccess: function () {
          document.getElementById('voice-submit-btn').classList.add('d-none');
          document.getElementById('voice-success-message').classList.remove('d-none');
          setTimeout(function () {
            overlay.classList.remove('active');
            resetVoiceForm();
            Turbo.visit(window.location.href, { action: 'replace' });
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

  // ─── Goal selection ──────────────────────────────────────────────────────

  var MAX_GOALS = 3;

  function updateGoalCheckboxStates() {
    var allGoalCheckboxes = document.querySelectorAll('.check-in-goal-checkbox');
    var checkedCount = document.querySelectorAll('.check-in-goal-checkbox:checked').length;

    allGoalCheckboxes.forEach(function (cb) {
      if (!cb.checked) {
        cb.disabled = checkedCount >= MAX_GOALS;
      }
    });
  }

  function resetGoalSelection() {
    document.querySelectorAll('.check-in-goal-checkbox').forEach(function (cb) {
      cb.checked = false;
      cb.disabled = false;
    });
    document.querySelectorAll('.check-in-complete-checkbox').forEach(function (cb) {
      cb.checked = false;
    });
    document.querySelectorAll('.check-in-complete-row').forEach(function (row) {
      row.classList.add('d-none');
    });
  }

  function getGoalData() {
    var goalIds = [];
    var completeGoalIds = [];

    document.querySelectorAll('.check-in-goal-checkbox:checked').forEach(function (cb) {
      goalIds.push(cb.value);
    });

    document.querySelectorAll('.check-in-complete-checkbox:checked').forEach(function (cb) {
      completeGoalIds.push(cb.value);
    });

    return { goalIds: goalIds, completeGoalIds: completeGoalIds };
  }

  document.querySelectorAll('.check-in-goal-checkbox').forEach(function (cb) {
    cb.addEventListener('change', function () {
      var completeRow = document.getElementById('complete-row-' + cb.value);
      if (completeRow) {
        if (cb.checked) {
          completeRow.classList.remove('d-none');
        } else {
          completeRow.classList.add('d-none');
          var completeCheckbox = document.getElementById('complete_' + cb.value);
          if (completeCheckbox) completeCheckbox.checked = false;
        }
      }
      updateGoalCheckboxStates();
    });
  });

  // ─── Shared helpers ───────────────────────────────────────────────────────

  function submitCheckIn(formData, callbacks) {
    var goalData = getGoalData();
    goalData.goalIds.forEach(function (id) {
      formData.append('check_in[goal_ids][]', id);
    });
    goalData.completeGoalIds.forEach(function (id) {
      formData.append('check_in[complete_goal_ids][]', id);
    });

    fetch('/dashboard/customer/check_ins', {
      method: 'POST',
      headers: { 'X-CSRF-Token': (document.querySelector('[name="csrf-token"]') || {}).content || '' },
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

  var pendingSubmission = null;
  var confirmModalInstance = null;

  function showConfirmModal(formData, callbacks) {
    pendingSubmission = { formData: formData, callbacks: callbacks };
    var confirmModalEl = document.getElementById('check-in-confirm-modal');
    if (!confirmModalEl) return;
    document.body.appendChild(confirmModalEl);
    confirmModalInstance = new Modal(confirmModalEl);
    confirmModalInstance.show();
  }

  function hideConfirmModal() {
    if (confirmModalInstance) {
      confirmModalInstance.hide();
      confirmModalInstance = null;
    }
    pendingSubmission = null;
    // Force remove the .show class in case Bootstrap's hide() doesn't work
    var confirmModalEl = document.getElementById('check-in-confirm-modal');
    if (confirmModalEl) {
      confirmModalEl.classList.remove('show');
      confirmModalEl.removeAttribute('aria-modal');
      confirmModalEl.style.display = 'none';
    }
    // Reset all submit buttons in case they were disabled
    resetPhotoSubmitBtn();
    resetVideoSubmitBtn();
    resetTextSubmitBtn();
    resetVoiceSubmitBtn();
  }

  var confirmSubmitBtn = document.getElementById('check-in-confirm-submit-btn');
  if (confirmSubmitBtn) {
    confirmSubmitBtn.addEventListener('click', function () {
      if (!pendingSubmission) return;
      var formData = pendingSubmission.formData;
      var callbacks = pendingSubmission.callbacks;
      pendingSubmission = null;
      hideConfirmModal();
      submitCheckIn(formData, callbacks);
    });
  }

  var confirmCancelBtn = document.getElementById('check-in-confirm-cancel-btn');
  if (confirmCancelBtn) {
    confirmCancelBtn.addEventListener('click', function () {
      hideConfirmModal();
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
    var titleInput = document.getElementById('text-title');
    if (titleInput) titleInput.value = '';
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
    var titleInput = document.getElementById('voice-title');
    if (titleInput) titleInput.value = '';
    audioBlob = null;
    audioChunks = [];
    voiceFile = null;
    if (voiceInput) voiceInput.value = '';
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
    stopVideoRecording();
    stopCameraStream();
    videoCameraBlob = null;
    videoChunks = [];

    var videoPreview = document.getElementById('video-preview');
    if (videoPreview && videoPreview.src) {
      URL.revokeObjectURL(videoPreview.src);
      videoPreview.src = '';
    }

    var cameraPreview = document.getElementById('video-camera-preview');
    if (cameraPreview) cameraPreview.srcObject = null;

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

    document.getElementById('video-camera-area')?.classList.add('d-none');
    document.getElementById('video-camera-error')?.classList.add('d-none');
    document.getElementById('video-record-timer')?.classList.add('d-none');

    // Reset mode toggle to Upload
    document.getElementById('video-mode-upload')?.classList.add('active');
    document.getElementById('video-mode-camera')?.classList.remove('active');

    var titleInput = document.getElementById('video-title');
    if (titleInput) titleInput.value = '';

    var captionInput = document.getElementById('video-caption');
    if (captionInput) captionInput.value = '';

    var vidInput = document.getElementById('video-input');
    if (vidInput) vidInput.value = '';

    var vidSubmitBtn = document.getElementById('video-submit-btn');
    if (vidSubmitBtn) {
      vidSubmitBtn.disabled = false;
      vidSubmitBtn.innerHTML = '<i class="bi-send me-2"></i>Submit Check-In';
    }

    var videoChangeBtn = document.getElementById('video-change-btn');
    if (videoChangeBtn) videoChangeBtn.innerHTML = '<i class="bi-arrow-repeat me-1"></i>Choose Different Video';
  }

  // ─── Navigation cleanup ──────────────────────────────────────────────────

  document.addEventListener('turbo:before-visit', stopCameraStream);
  window.addEventListener('beforeunload', stopCameraStream);
}
