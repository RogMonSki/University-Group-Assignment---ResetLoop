<<<<<<< HEAD
document.addEventListener('change', function(e) {
=======
document.addEventListener('change', function() {
>>>>>>> 3dd2021491a170f9c4fb3d243e4f1a43891a8f88
  const freqSelect = document.getElementById('freq-select');
  const customDays = document.getElementById('custom-days-input');
  const saveBtn = document.getElementById('save-btn');

  // All transition logic
  if (freqSelect && customDays) {
    customDays.style.display = freqSelect.value === 'custom' ? 'block' : 'none';
  }

  // Detected change of save settings, highlight
  if (saveBtn) {
    saveBtn.classList.add('btn-highlight');
  }
});