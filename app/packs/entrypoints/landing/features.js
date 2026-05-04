export function featureTracking() {
  // Hover tracking using mouseenter/mouseleave to avoid bubbling issues
  document.querySelectorAll("[data-feature]").forEach((card) => {
    let hoverStart = null;
    const featureName = card.dataset.feature;

    card.addEventListener("mouseenter", () => {
      hoverStart = Date.now();
    });

    card.addEventListener("mouseleave", () => {
      if (!hoverStart) return;

      const hoverDuration = Date.now() - hoverStart;
      hoverStart = null;

      if (hoverDuration > 2000) {
        fetch("/feature_events", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
          },
          keepalive: true,
          body: JSON.stringify({
            feature_name: featureName,
            event_type: "hover",
            duration: hoverDuration
          })
        }).catch((err) => console.error("Error tracking hover:", err));
      }
    });
  });

  // Social share click tracking
  document.querySelectorAll(".feature-share a").forEach((link) => {
    link.addEventListener("click", (e) => {
      const card = e.target.closest("[data-feature]");
      if (!card) return;

      const platform = link.title; // e.g., 'Share on X', 'Share on LinkedIn'
      const featureName = card.dataset.feature;

      const payload = JSON.stringify({
        feature_name: featureName,
        event_type: "share",
        platform: platform
      });

      // Use sendBeacon when available (more reliable during navigation)
      const url = "/feature_events";
      const blob = new Blob([payload], { type: "application/json" });
      if (navigator.sendBeacon) {
        navigator.sendBeacon(url, blob);
      } else {
        fetch(url, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
          },
          keepalive: true,
          body: payload
        }).catch((err) => console.error("Error tracking share:", err));
      }
    });
  });
}

