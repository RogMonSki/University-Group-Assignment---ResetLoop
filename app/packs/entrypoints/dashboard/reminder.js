document.addEventListener('DOMContentLoaded', function() {
  // Auto-fill a default time when any day checkbox is checked in a section,
  // but only if the corresponding time field is empty.
  const sections = [
    { daysSelector: 'input[type="checkbox"][name*="reminder_days"]',
      timeSelector: 'input[type="time"][name*="reminder_time"]',
      defaultTime: '09:00' },
    { daysSelector: 'input[type="checkbox"][name*="charter_reminder_days"]',
      timeSelector: 'input[type="time"][name*="charter_reminder_time"]',
      defaultTime: '09:00' }
  ];

  sections.forEach(function(section) {
    const timeInput = document.querySelector(section.timeSelector);
    const dayInputs = document.querySelectorAll(section.daysSelector);

    if (!timeInput) return;

    dayInputs.forEach(function(dayInput) {
      dayInput.addEventListener('change', function() {
        const anyChecked = Array.from(dayInputs).some(function(cb) {
          return cb.checked;
        });
        if (anyChecked && !timeInput.value) {
          timeInput.value = section.defaultTime;
        }
      });
    });
  });
});
