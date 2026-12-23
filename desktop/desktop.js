// Loads the Flutter web app. Stall plan (founder, 2026-12-04): app.heymey.app is the no-install path for iPhone and for
// laptops, so every device loads the app; the earlier phone-only gate that showed a QR panel on computers is retired.
// The #hm-desktop panel in index.html stays hidden and is kept only until the markup is cleaned up. Lives in its own
// file because the CSP blocks inline scripts.
(function () {
  var s = document.createElement('script');
  s.src = 'flutter_bootstrap.js';
  s.async = true;
  document.body.appendChild(s);
})();
