// iPhone and iPad: Safari has no install button, so after a short pause we show one calm card that says how to add
// HeyMey to the Home Screen (3 steps). Shown once per week at most, never inside the installed app, and "Not now"
// is always there. Plain DOM, no inline script (the CSP blocks it), no network, nothing is sent anywhere.
(function () {
  var ua = navigator.userAgent || '';
  var ios = /iphone|ipad|ipod/i.test(ua) || (/macintosh/i.test(ua) && navigator.maxTouchPoints > 1);
  if (!ios) return;
  var installed = window.navigator.standalone === true ||
    (window.matchMedia && window.matchMedia('(display-mode: standalone)').matches);
  if (installed) return;
  var HIDE_UNTIL_NAME = 'hm_a2hs_hidden_until';
  try {
    if (Number(localStorage.getItem(HIDE_UNTIL_NAME) || 0) > Date.now()) return;
  } catch (e) { /* private mode: show it anyway */ }
  // Facebook, Instagram, WhatsApp and similar in-app browsers cannot add to the Home Screen; Safari can.
  var inApp = /FBAN|FBAV|Instagram|Line\/|WhatsApp|Snapchat|Twitter|LinkedInApp|GSA\//i.test(ua);

  var css = document.createElement('style');
  css.textContent =
    '#hm-a2hs{position:fixed;left:12px;right:12px;bottom:calc(12px + env(safe-area-inset-bottom));z-index:2147483647;' +
    'background:#fff;color:#1C1C1E;border-radius:22px;padding:18px 18px 14px;box-shadow:0 14px 44px rgba(60,40,10,.28);' +
    'font:600 15px/1.4 Nunito,ui-rounded,system-ui,-apple-system,sans-serif;max-width:460px;margin:0 auto;' +
    'transform:translateY(130%);transition:transform .38s cubic-bezier(.2,.9,.25,1)}' +
    '#hm-a2hs.on{transform:none}' +
    '#hm-a2hs h2{margin:0 0 4px;font-size:18px;font-weight:900}' +
    '#hm-a2hs p{margin:0 0 10px;color:#5b554d}' +
    '#hm-a2hs ol{margin:0 0 12px;padding:0;list-style:none;display:grid;gap:8px}' +
    '#hm-a2hs li{display:flex;gap:10px;align-items:center}' +
    '#hm-a2hs li i{flex:none;width:26px;height:26px;border-radius:50%;background:#F5A524;color:#fff;font-style:normal;' +
    'font-weight:900;display:flex;align-items:center;justify-content:center;font-size:14px}' +
    '#hm-a2hs button{font:inherit;font-weight:800;min-height:44px;border-radius:14px;border:0;cursor:pointer;padding:0 18px}' +
    '#hm-a2hs .ok{background:#F5A524;color:#1C1C1E}#hm-a2hs .no{background:transparent;color:#5b554d}' +
    '#hm-a2hs .row{display:flex;justify-content:flex-end;gap:6px}' +
    '@media (prefers-reduced-motion:reduce){#hm-a2hs{transition:none}}';
  document.head.appendChild(css);

  function el(tag, text, cls) {
    var n = document.createElement(tag);
    if (text) n.textContent = text;
    if (cls) n.className = cls;
    return n;
  }
  function step(n, text) {
    var li = el('li');
    li.appendChild(el('i', String(n)));
    li.appendChild(el('span', text));
    return li;
  }

  function show() {
    var card = el('div');
    card.id = 'hm-a2hs';
    card.setAttribute('role', 'dialog');
    card.setAttribute('aria-label', 'Add HeyMey to your Home Screen');
    card.appendChild(el('h2', 'Keep HeyMey on your Home Screen'));
    card.appendChild(el('p', inApp
      ? 'Open this page in Safari first. Tap the three dots or the share icon, then Open in Safari.'
      : 'It opens full screen like an app and keeps you signed in.'));
    var list = el('ol');
    list.appendChild(step(1, 'Tap the Share button (the square with an arrow) in Safari.'));
    list.appendChild(step(2, 'Scroll down and tap Add to Home Screen.'));
    list.appendChild(step(3, 'Tap Add. Open HeyMey from its new icon.'));
    card.appendChild(list);
    var row = el('div', null, 'row');
    var no = el('button', 'Not now', 'no');
    var ok = el('button', 'Got it', 'ok');
    function close(days) {
      try { localStorage.setItem(HIDE_UNTIL_NAME, String(Date.now() + days * 864e5)); } catch (e) { /* ignore */ }
      card.classList.remove('on');
      setTimeout(function () { card.remove(); }, 450);
    }
    no.addEventListener('click', function () { close(7); });
    ok.addEventListener('click', function () { close(30); });
    row.appendChild(no);
    row.appendChild(ok);
    card.appendChild(row);
    document.body.appendChild(card);
    requestAnimationFrame(function () { requestAnimationFrame(function () { card.classList.add('on'); }); });
  }

  // Let the app paint first; do not cover the sign-in screen the instant it opens.
  setTimeout(show, 4000);
})();
