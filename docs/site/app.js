/* PKArkTools download page. No dependencies, no trackers.
 * - Detects the device and highlights its download.
 * - Shows the latest version and date from the GitHub API; if that fails the
 *   page still works through the stable /releases/latest/download/ links.
 * - English / Spanish from the browser language, with a switch.
 * The pure helpers at the bottom are exported for tool/check_site.mjs. */
'use strict';

var REPO = 'Rodriqe/PKArkTools';
var API = 'https://api.github.com/repos/' + REPO + '/releases/latest';
var DOWNLOAD_PREFIX = 'https://github.com/' + REPO + '/releases/download/';
var LATEST = 'https://github.com/' + REPO + '/releases/latest/download/';
var CACHE_KEY = 'pkark-latest-release';
var CACHE_MS = 15 * 60 * 1000;

/* Stable name -> how the versioned asset of the same file is called, so the
 * page also works for releases published before the stable copies existed. */
var VERSIONED = {
  'PKArkTools.apk': /^PKArkTools-.+\.apk$/i,
  'PKArkTools-windows-setup.exe': /-windows-x64-setup\.exe$/i,
  'PKArkTools-windows-x64.zip': /-windows-x64\.zip$/i,
  'PKArkTools-macos.dmg': /-macos\.dmg$/i,
  'PKArkTools-macos.zip': /-macos\.zip$/i,
  'PKArkTools-linux-x64.tar.gz': /-linux-x64\.tar\.gz$/i,
  'PKArkTools-ios.ipa': /-ios-unsigned\.ipa$/i
};

/* Main file of each platform, and the text of its big button. */
var PLATFORMS = {
  android: { file: 'PKArkTools.apk', btn: 'hero_btn_android', note: 'note_android' },
  windows: { file: 'PKArkTools-windows-setup.exe', btn: 'hero_btn_windows', note: 'note_windows' },
  macos: { file: 'PKArkTools-macos.dmg', btn: 'hero_btn_macos', note: 'note_macos' },
  linux: { file: 'PKArkTools-linux-x64.tar.gz', btn: 'hero_btn_linux', note: 'note_linux' },
  ios: { file: null, btn: 'hero_btn_ios', note: 'note_ios' }
};

var GUIDE = 'https://github.com/' + REPO + '/blob/main/docs/usuario/instalar.md#iphone-y-ipad-con-altstore';

var T = {
  en: {
    lang_label: 'Language',
    hero_title: 'Download PKArkTools',
    tagline: 'The Ark for your game saves: versioned backups, a reader and an editor for every generation, on every device.',
    version_unknown: 'Latest release',
    version_fmt: 'Latest version {v} · {d}',
    version_fmt_nodate: 'Latest version {v}',
    hero_btn_all: 'See all downloads',
    hero_btn_android: 'Download for Android',
    hero_btn_windows: 'Download for Windows',
    hero_btn_macos: 'Download for macOS',
    hero_btn_linux: 'Download for Linux',
    hero_btn_ios: 'Install on iPhone / iPad',
    detail_ios: 'AltStore install guide · .ipa below',
    note_android: 'Android asks you to allow installing unknown apps the first time.',
    note_windows: 'Not signed yet: if SmartScreen warns, click “More info → Run anyway”.',
    note_macos: 'Signed and notarized by Apple: open the DMG and drag the app to Applications.',
    note_linux: 'Extract it and run PKArkTools/pkarktools (needs GTK 3).',
    note_ios: 'Installed with AltStore and your own free Apple ID; refresh every 7 days.',
    other_platforms: 'Other platforms ↓',
    all_title: 'All platforms',
    p_android: 'Android', p_windows: 'Windows', p_macos: 'macOS', p_linux: 'Linux', p_ios: 'iPhone / iPad',
    get_apk: 'Download APK', get_installer: 'Download installer', get_portable: 'Portable .zip',
    get_dmg: 'Download DMG', get_zip: '.zip (same app)', get_tar: 'Download .tar.gz',
    get_altstore: 'AltStore install guide', get_ipa: 'Download the .ipa',
    your_device: 'Your device',
    how: 'How to install',
    steps_android: '<li>Open the downloaded APK on your phone.</li><li>When Android asks, allow installing unknown apps from your browser or file manager (Settings → Apps → Special access → Install unknown apps).</li><li>Tap Install. Later updates come from inside the app.</li>',
    steps_windows: '<li>Run the installer. The app is not signed yet, so Windows SmartScreen may warn: click <strong>More info → Run anyway</strong>.</li><li>Or use the portable .zip: unzip it and run <code>PKArkTools.exe</code>.</li>',
    steps_macos: '<li>Open the DMG and drag PKArkTools to Applications.</li><li>It is signed and notarized by Apple, so it opens with a double-click. If a release note says a build is not notarized, right-click → Open the first time.</li>',
    steps_linux: '<li>Extract it: <code>tar -xzf PKArkTools-linux-x64.tar.gz</code></li><li>Run <code>PKArkTools/pkarktools</code>. It needs GTK 3; the folder picker uses <code>zenity</code> or <code>kdialog</code>.</li>',
    steps_ios: '<li>Install <a href="https://altstore.io/" rel="noopener">AltStore</a> on your iPhone or iPad with AltServer on a Mac or Windows PC and your own Apple ID (free).</li><li>Download the .ipa, open AltStore → My Apps → + and pick it. AltStore signs it with your Apple ID.</li><li>With a free Apple ID the signature lasts 7 days; AltStore renews it while AltServer is running. Your data is not lost if it expires.</li><li>Step by step (in Spanish): <a href="' + GUIDE + '">install guide</a>.</li>',
    all_releases: 'All releases', changelog: 'Changelog', source: 'Source code',
    shots_title: 'What it looks like',
    shots_note: 'All screenshots use synthetic saves.',
    privacy: 'This page has no trackers, no analytics and no cookies. The only request it makes is to the GitHub API, to show the latest version.',
    disclaimer: 'PKArkTools is an unofficial, non-commercial fan project. It is not affiliated with Nintendo, The Pokémon Company or Game Freak. It includes no ROMs, game files or sprites. Use it only with your own saves.',
    alt_desktop: 'The Ark on desktop: filters by generation and console, and the list of saves.',
    alt_v25: 'Batch editing: several Pokémon selected with the action bar.',
    alt_v26: 'Legalize: what is kept and what changes, before saving.',
    alt_v27: 'Bank: named boxes inside the Ark.',
    alt_v28a: 'Day Care: a legal egg from two parents.',
    alt_v28b: 'Nuzlocke: encounters and the fainted box.',
    page_title: 'PKArkTools – Download'
  },
  es: {
    lang_label: 'Idioma',
    hero_title: 'Descarga PKArkTools',
    tagline: 'El Arca de tus partidas guardadas: copias versionadas, lector y editor para todas las generaciones, en todos tus dispositivos.',
    version_unknown: 'Última versión',
    version_fmt: 'Última versión {v} · {d}',
    version_fmt_nodate: 'Última versión {v}',
    hero_btn_all: 'Ver todas las descargas',
    hero_btn_android: 'Descargar para Android',
    hero_btn_windows: 'Descargar para Windows',
    hero_btn_macos: 'Descargar para macOS',
    hero_btn_linux: 'Descargar para Linux',
    hero_btn_ios: 'Instalar en iPhone / iPad',
    detail_ios: 'Guía de instalación con AltStore · .ipa más abajo',
    note_android: 'Android te pedirá permitir instalar apps desconocidas la primera vez.',
    note_windows: 'Aún sin firmar: si SmartScreen avisa, pulsa «Más información → Ejecutar de todas formas».',
    note_macos: 'Firmada y notarizada por Apple: abre el DMG y arrastra la app a Aplicaciones.',
    note_linux: 'Extráelo y ejecuta PKArkTools/pkarktools (necesita GTK 3).',
    note_ios: 'Se instala con AltStore y tu propio Apple ID gratuito; hay que refrescarla cada 7 días.',
    other_platforms: 'Otras plataformas ↓',
    all_title: 'Todas las plataformas',
    p_android: 'Android', p_windows: 'Windows', p_macos: 'macOS', p_linux: 'Linux', p_ios: 'iPhone / iPad',
    get_apk: 'Descargar APK', get_installer: 'Descargar instalador', get_portable: '.zip portátil',
    get_dmg: 'Descargar DMG', get_zip: '.zip (la misma app)', get_tar: 'Descargar .tar.gz',
    get_altstore: 'Guía de instalación con AltStore', get_ipa: 'Descargar el .ipa',
    your_device: 'Tu dispositivo',
    how: 'Cómo instalar',
    steps_android: '<li>Abre el APK descargado en el teléfono.</li><li>Cuando Android lo pida, permite instalar apps desconocidas desde el navegador o el gestor de archivos (Ajustes → Apps → Acceso especial → Instalar apps desconocidas).</li><li>Pulsa Instalar. Las actualizaciones posteriores llegan desde la propia app.</li>',
    steps_windows: '<li>Ejecuta el instalador. La app aún no está firmada, así que SmartScreen de Windows puede avisar: pulsa <strong>Más información → Ejecutar de todas formas</strong>.</li><li>O usa el .zip portátil: descomprímelo y abre <code>PKArkTools.exe</code>.</li>',
    steps_macos: '<li>Abre el DMG y arrastra PKArkTools a Aplicaciones.</li><li>Va firmada y notarizada por Apple, así que se abre con doble clic. Si las notas del release dicen que una versión no está notarizada, la primera vez haz clic derecho → Abrir.</li>',
    steps_linux: '<li>Extráelo: <code>tar -xzf PKArkTools-linux-x64.tar.gz</code></li><li>Ejecuta <code>PKArkTools/pkarktools</code>. Necesita GTK 3; el selector de carpetas usa <code>zenity</code> o <code>kdialog</code>.</li>',
    steps_ios: '<li>Instala <a href="https://altstore.io/" rel="noopener">AltStore</a> en tu iPhone o iPad con AltServer en un Mac o PC con Windows y tu propio Apple ID (gratuito).</li><li>Descarga el .ipa, abre AltStore → My Apps → + y elígelo. AltStore lo firma con tu Apple ID.</li><li>Con un Apple ID gratuito la firma dura 7 días; AltStore la renueva mientras AltServer esté abierto. Si caduca, no pierdes tus datos.</li><li>Paso a paso: <a href="' + GUIDE + '">guía de instalación</a>.</li>',
    all_releases: 'Todos los releases', changelog: 'Historial de cambios', source: 'Código fuente',
    shots_title: 'Así se ve',
    shots_note: 'Todas las capturas usan partidas sintéticas.',
    privacy: 'Esta página no tiene rastreadores, analítica ni cookies. La única petición que hace es a la API de GitHub, para mostrar la última versión.',
    disclaimer: 'PKArkTools es un proyecto de fans no oficial y sin ánimo de lucro. No está afiliado a Nintendo, The Pokémon Company ni Game Freak. No incluye ROMs, archivos de juego ni sprites. Úsalo solo con tus propias partidas.',
    alt_desktop: 'El Arca en escritorio: filtros por generación y consola, y la lista de partidas.',
    alt_v25: 'Edición por lotes: varios Pokémon seleccionados con la barra de acciones.',
    alt_v26: 'Legalizar: qué se conserva y qué cambia, antes de guardar.',
    alt_v27: 'Banco: cajas con nombre dentro del Arca.',
    alt_v28a: 'Guardería: un huevo legal a partir de dos padres.',
    alt_v28b: 'Nuzlocke: encuentros y caja de debilitados.',
    page_title: 'PKArkTools – Descargar'
  }
};

/* ---------- pure helpers ---------- */

/** 'es' when the browser prefers Spanish, otherwise 'en'. */
function pickLang(languages) {
  var list = languages || [];
  for (var i = 0; i < list.length; i++) {
    var l = String(list[i] || '').toLowerCase();
    if (l.indexOf('es') === 0) return 'es';
    if (l.indexOf('en') === 0) return 'en';
  }
  return 'en';
}

/** android | ios | windows | macos | linux | null (unknown). */
function detectPlatform(ua, platform, touchPoints) {
  ua = String(ua || '');
  platform = String(platform || '');
  if (/android/i.test(ua)) return 'android';
  if (/iPhone|iPad|iPod/i.test(ua)) return 'ios';
  // iPadOS 13+ pretends to be a Mac but has a touch screen.
  if (/Mac/i.test(ua + ' ' + platform) && (touchPoints || 0) > 1) return 'ios';
  if (/^Win/i.test(platform) || /Windows/i.test(ua)) return 'windows';
  if (/Mac/i.test(platform) || /Macintosh|Mac OS X/i.test(ua)) return 'macos';
  if (/CrOS/i.test(ua)) return null;
  if (/Linux|X11/i.test(platform + ' ' + ua)) return 'linux';
  return null;
}

/** Link for a stable file name given the release assets (may be null). */
function resolveUrl(stableName, assets) {
  var fallback = LATEST + stableName;
  if (!assets || !assets.length) return { url: fallback, size: 0 };
  var i, a;
  for (i = 0; i < assets.length; i++) {
    a = assets[i];
    if (a && a.name === stableName) return { url: fallback, size: a.size || 0 };
  }
  var re = VERSIONED[stableName];
  if (re) {
    for (i = 0; i < assets.length; i++) {
      a = assets[i];
      if (a && typeof a.name === 'string' && re.test(a.name) && typeof a.browser_download_url === 'string' &&
          a.browser_download_url.indexOf(DOWNLOAD_PREFIX) === 0) {
        return { url: a.browser_download_url, size: a.size || 0 };
      }
    }
  }
  return { url: fallback, size: 0 };
}

/** Only accept a tag that looks like a version, to put it in the page. */
function safeTag(tag) {
  return typeof tag === 'string' && /^v?\d+(\.\d+){1,3}([-+][0-9A-Za-z.-]+)?$/.test(tag) ? tag : null;
}

function formatSize(bytes) {
  if (!bytes || bytes < 1) return '';
  return (bytes / 1048576).toFixed(bytes >= 10485760 ? 0 : 1) + ' MB';
}

function fill(template, values) {
  return template.replace(/\{(\w+)\}/g, function (_, k) { return values[k] == null ? '' : values[k]; });
}

/* ---------- page ---------- */

function start(doc, win) {
  var nav = win.navigator || {};
  var state = { lang: 'en', platform: null, release: null };
  var $ = function (sel, root) { return (root || doc).querySelector(sel); };
  var $$ = function (sel, root) { return Array.prototype.slice.call((root || doc).querySelectorAll(sel)); };

  function store(op, key, value) {
    try {
      if (op === 'get') return win.localStorage.getItem(key);
      win.localStorage.setItem(key, value);
    } catch (e) { /* storage blocked: the page works without it */ }
    return null;
  }

  function t(key) { return (T[state.lang] && T[state.lang][key]) || T.en[key] || ''; }

  function render() {
    var lang = state.lang;
    doc.documentElement.lang = lang;
    doc.title = t('page_title');
    $$('[data-i18n]').forEach(function (el) { el.textContent = t(el.getAttribute('data-i18n')); });
    $$('[data-i18n-html]').forEach(function (el) { el.innerHTML = t(el.getAttribute('data-i18n-html')); });
    $$('[data-i18n-attr]').forEach(function (el) {
      var parts = el.getAttribute('data-i18n-attr').split(':');
      el.setAttribute(parts[0], t(parts[1]));
    });
    $$('.lang button').forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.getAttribute('data-lang') === lang));
    });
    var alts = { desktop: 'alt_desktop', 'v25-1-seleccion': 'alt_v25', 'v26-2-antes-despues': 'alt_v26', 'v27-1-banco': 'alt_v27', 'v28-1-guarderia': 'alt_v28a', 'v28-4-nuzlocke': 'alt_v28b' };
    $$('img[data-shot]').forEach(function (img) {
      var shot = img.getAttribute('data-shot');
      img.src = 'assets/shots/' + lang + '-' + (shot === 'desktop' ? 'desktop' : shot) + '.webp';
      img.alt = t(alts[shot]);
    });
    renderVersion();
    renderHero();
  }

  function renderVersion() {
    var el = $('#version');
    var r = state.release;
    if (!r) { el.textContent = t('version_unknown'); return; }
    var date = '';
    if (r.date) {
      try { date = new Date(r.date).toLocaleDateString(state.lang, { year: 'numeric', month: 'long', day: 'numeric' }); } catch (e) { date = ''; }
    }
    el.textContent = date ? fill(t('version_fmt'), { v: r.tag, d: date }) : fill(t('version_fmt_nodate'), { v: r.tag });
  }

  function renderHero() {
    var btn = $('#hero-btn');
    var detail = $('#hero-detail');
    var note = $('#hero-note');
    var p = state.platform && PLATFORMS[state.platform];
    $$('.card').forEach(function (c) {
      var mine = !!p && c.getAttribute('data-platform') === state.platform;
      c.classList.toggle('is-yours', mine);
      var h = $('h3', c);
      var tag = $('.you', h);
      if (mine && !tag) {
        tag = doc.createElement('span');
        tag.className = 'you';
        h.appendChild(tag);
      }
      if (tag) { if (mine) tag.textContent = t('your_device'); else h.removeChild(tag); }
      var det = $('details', c);
      if (det && mine) det.open = true;
    });
    if (!p) {
      btn.textContent = t('hero_btn_all');
      btn.setAttribute('href', '#all');
      detail.textContent = '';
      note.textContent = '';
      return;
    }
    btn.textContent = t(p.btn);
    note.textContent = t(p.note);
    if (p.file) {
      var r = resolveUrl(p.file, state.release && state.release.assets);
      btn.setAttribute('href', r.url);
      detail.textContent = p.file + (r.size ? ' · ' + formatSize(r.size) : '');
    } else {
      btn.setAttribute('href', GUIDE);
      detail.textContent = t('detail_ios');
    }
  }

  function applyAssets(assets) {
    $$('a[data-file]').forEach(function (a) {
      var r = resolveUrl(a.getAttribute('data-file'), assets);
      a.setAttribute('href', r.url);
    });
    $$('[data-file-label]').forEach(function (el) {
      var r = resolveUrl(el.getAttribute('data-file-label'), assets);
      el.textContent = el.getAttribute('data-file-label') + (r.size ? ' · ' + formatSize(r.size) : '');
    });
  }

  function setRelease(json) {
    var tag = safeTag(json && json.tag_name);
    if (!tag) return false;
    var assets = [];
    var list = (json && json.assets) || [];
    for (var i = 0; i < list.length; i++) {
      var a = list[i];
      if (a && typeof a.name === 'string') {
        assets.push({ name: a.name, size: typeof a.size === 'number' ? a.size : 0, browser_download_url: typeof a.browser_download_url === 'string' ? a.browser_download_url : '' });
      }
    }
    state.release = { tag: tag, date: typeof json.published_at === 'string' ? json.published_at : '', assets: assets };
    applyAssets(assets);
    renderVersion();
    renderHero();
    return true;
  }

  function loadRelease() {
    var cached = null;
    try { cached = JSON.parse(store('get', CACHE_KEY) || 'null'); } catch (e) { cached = null; }
    if (cached && cached.at && Date.now() - cached.at < CACHE_MS && setRelease(cached.json)) return;
    if (!win.fetch) return;
    var ctl = win.AbortController ? new win.AbortController() : null;
    var timer = ctl ? win.setTimeout(function () { ctl.abort(); }, 7000) : 0;
    win.fetch(API, { headers: { Accept: 'application/vnd.github+json' }, signal: ctl ? ctl.signal : undefined, referrerPolicy: 'no-referrer' })
      .then(function (res) { if (!res.ok) throw new Error('http ' + res.status); return res.json(); })
      .then(function (json) {
        if (setRelease(json)) {
          // Keep only what the page uses.
          store('set', CACHE_KEY, JSON.stringify({ at: Date.now(), json: { tag_name: json.tag_name, published_at: json.published_at, assets: (json.assets || []).map(function (a) { return { name: a.name, size: a.size, browser_download_url: a.browser_download_url }; }) } }));
        }
      })
      .catch(function () { /* rate limited or offline: the stable links keep working */ })
      .then(function () { if (timer) win.clearTimeout(timer); });
  }

  // Language: ?lang=, then the saved choice, then the browser.
  var q = /[?&]lang=(en|es)\b/.exec(win.location && win.location.search || '');
  var saved = store('get', 'pkark-lang');
  state.lang = q ? q[1] : (saved === 'en' || saved === 'es') ? saved : pickLang(nav.languages && nav.languages.length ? nav.languages : [nav.language]);
  var forced = /[?&]platform=(android|ios|windows|macos|linux)\b/.exec(win.location && win.location.search || '');
  state.platform = forced ? forced[1] : detectPlatform(nav.userAgent, (nav.userAgentData && nav.userAgentData.platform) || nav.platform, nav.maxTouchPoints);

  $$('.lang button').forEach(function (b) {
    b.addEventListener('click', function () {
      state.lang = b.getAttribute('data-lang');
      store('set', 'pkark-lang', state.lang);
      render();
    });
  });

  render();
  loadRelease();
}

if (typeof document !== 'undefined' && typeof window !== 'undefined') {
  start(document, window);
}
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { T: T, PLATFORMS: PLATFORMS, VERSIONED: VERSIONED, pickLang: pickLang, detectPlatform: detectPlatform, resolveUrl: resolveUrl, safeTag: safeTag, formatSize: formatSize, fill: fill };
}
