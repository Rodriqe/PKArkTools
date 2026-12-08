#!/usr/bin/env node
// Comprueba la página de descargas (docs/site) sin navegador: detección de
// dispositivo, idiomas, enlaces estables, archivos referenciados y que no carga
// nada de terceros. Uso: node tool/check_site.mjs
import { readFileSync, existsSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', 'docs', 'site');
const html = readFileSync(join(root, 'index.html'), 'utf8');
const css = readFileSync(join(root, 'style.css'), 'utf8');
const app = createRequire(import.meta.url)(join(root, 'app.js'));
let n = 0;
const ok = (cond, msg) => { assert.ok(cond, msg); n++; };
const eq = (a, b, msg) => { assert.equal(a, b, msg); n++; };

// --- Detección de dispositivo
const UA = {
  android: 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
  iphone: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 Version/17.4 Mobile/15E148 Safari/604.1',
  ipados: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Version/17.4 Safari/605.1.15',
  win: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36',
  mac: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Version/17.4 Safari/605.1.15',
  linux: 'Mozilla/5.0 (X11; Linux x86_64; rv:125.0) Gecko/20100101 Firefox/125.0',
  cros: 'Mozilla/5.0 (X11; CrOS x86_64 14541.0.0) AppleWebKit/537.36 Chrome/124.0 Safari/537.36',
};
eq(app.detectPlatform(UA.android, 'Linux armv81', 5), 'android');
eq(app.detectPlatform(UA.iphone, 'iPhone', 5), 'ios');
eq(app.detectPlatform(UA.ipados, 'MacIntel', 5), 'ios', 'iPadOS se hace pasar por Mac');
eq(app.detectPlatform(UA.win, 'Win32', 0), 'windows');
eq(app.detectPlatform(UA.win, 'Windows', 10), 'windows', 'portátil Windows táctil');
eq(app.detectPlatform(UA.mac, 'MacIntel', 0), 'macos');
eq(app.detectPlatform(UA.mac, 'macOS', 0), 'macos');
eq(app.detectPlatform(UA.linux, 'Linux x86_64', 0), 'linux');
eq(app.detectPlatform(UA.cros, 'Linux x86_64', 0), null);
eq(app.detectPlatform('', '', 0), null);
eq(app.detectPlatform(undefined, undefined, undefined), null);

// --- Idioma
eq(app.pickLang(['es-AR', 'en']), 'es');
eq(app.pickLang(['en-US', 'es']), 'en');
eq(app.pickLang(['fr-FR', 'es']), 'es');
eq(app.pickLang(['fr']), 'en');
eq(app.pickLang([]), 'en');
eq(app.pickLang(undefined), 'en');
const keys = (o) => Object.keys(o).sort();
assert.deepEqual(keys(app.T.en), keys(app.T.es), 'en y es tienen las mismas claves'); n++;
for (const l of ['en', 'es']) for (const [k, v] of Object.entries(app.T[l])) ok(v && v.length > 0, `${l}.${k} vacío`);

// --- Claves usadas por el HTML
const used = new Set();
for (const m of html.matchAll(/data-i18n(?:-html)?="([^"]+)"/g)) used.add(m[1]);
for (const m of html.matchAll(/data-i18n-attr="[^:"]+:([^"]+)"/g)) used.add(m[1]);
for (const p of Object.values(app.PLATFORMS)) { used.add(p.btn); used.add(p.note); }
for (const k of used) ok(k in app.T.en, `clave i18n inexistente: ${k}`);
for (const k of ['alt_desktop', 'alt_v25', 'alt_v26', 'alt_v27', 'alt_v28a', 'alt_v28b', 'page_title', 'version_fmt', 'version_fmt_nodate', 'hero_btn_all', 'detail_ios', 'your_device']) ok(k in app.T.en, k);

// --- Enlaces estables y respaldo si falla la API
const LATEST = 'https://github.com/Rodriqe/PKArkTools/releases/latest/download/';
const files = ['PKArkTools.apk', 'PKArkTools-windows-setup.exe', 'PKArkTools-windows-x64.zip', 'PKArkTools-macos.dmg', 'PKArkTools-macos.zip', 'PKArkTools-linux-x64.tar.gz', 'PKArkTools-ios.ipa'];
for (const f of files) {
  eq(app.resolveUrl(f, null).url, LATEST + f, `sin API: ${f}`);
  eq(app.resolveUrl(f, []).url, LATEST + f);
  ok(html.includes(`href="${LATEST}${f}"`), `el HTML enlaza ${f} (sin JS)`);
}
const D = 'https://github.com/Rodriqe/PKArkTools/releases/download/v2.5.0/';
const old = ['PKArkTools-v2.5.0.apk', 'PKArkTools-v2.5.0-macos.dmg', 'PKArkTools-v2.5.0-macos.zip', 'PKArkTools-v2.5.0-windows-x64-setup.exe', 'PKArkTools-v2.5.0-windows-x64.zip', 'PKArkTools-v2.5.0-linux-x64.tar.gz', 'PKArkTools-v2.5.0-ios-unsigned.ipa']
  .map((name) => ({ name, size: 1048576 * 20, browser_download_url: D + name }));
const want = { 'PKArkTools.apk': old[0], 'PKArkTools-macos.dmg': old[1], 'PKArkTools-macos.zip': old[2], 'PKArkTools-windows-setup.exe': old[3], 'PKArkTools-windows-x64.zip': old[4], 'PKArkTools-linux-x64.tar.gz': old[5], 'PKArkTools-ios.ipa': old[6] };
for (const [stable, a] of Object.entries(want)) eq(app.resolveUrl(stable, old).url, a.browser_download_url, `release antiguo: ${stable}`);
const withStable = [...old, ...files.map((name) => ({ name, size: 5, browser_download_url: D + name }))];
for (const f of files) eq(app.resolveUrl(f, withStable).url, LATEST + f, `release nuevo: ${f}`);
eq(app.resolveUrl('PKArkTools.apk', [{ name: 'PKArkTools-v1.apk', browser_download_url: 'https://evil.example/x.apk' }]).url, LATEST + 'PKArkTools.apk', 'rechaza URLs ajenas');
eq(app.safeTag('v2.5.0'), 'v2.5.0');
eq(app.safeTag('<img src=x onerror=1>'), null);
eq(app.safeTag(undefined), null);
eq(app.formatSize(20 * 1048576), '20 MB');
eq(app.formatSize(0), '');

// --- El HTML: archivos locales, sin terceros, CSP, accesibilidad básica
for (const m of html.matchAll(/(?:src|href)="([^"#?]+)(?:[#?][^"]*)?"/g)) {
  const u = m[1];
  if (/^(https?:|mailto:)/.test(u)) continue;
  ok(existsSync(join(root, u)), `archivo local inexistente: ${u}`);
}
for (const l of ['en', 'es']) {
  ok(existsSync(join(root, `assets/shots/${l}-desktop.webp`)));
  for (const s of ['v25-1-seleccion', 'v26-2-antes-despues', 'v27-1-banco', 'v28-1-guarderia', 'v28-4-nuzlocke']) ok(existsSync(join(root, `assets/shots/${l}-${s}.webp`)), `${l}-${s}`);
}
const external = new Set([...html.matchAll(/(?:src|href)="(https?:\/\/[^"/]+)/g)].map((m) => m[1]));
const allowed = new Set(['https://github.com', 'https://rodriqe.github.io', 'https://altstore.io']);
for (const h of external) ok(allowed.has(h), `host externo no previsto: ${h}`);
ok(!/<script(?![^>]*\ssrc=)[^>]*>/i.test(html), 'sin <script> inline');
ok(!/\sstyle=/i.test(html) && !/<style/i.test(html), 'sin estilos inline');
ok(!/\son\w+=/i.test(html), 'sin manejadores inline');
ok(/Content-Security-Policy/.test(html) && /default-src 'none'/.test(html) && /connect-src https:\/\/api\.github\.com/.test(html));
ok(!/@import|url\(\s*['"]?https?:/i.test(css), 'el CSS no carga nada externo');
ok(!/(google-analytics|googletagmanager|gtag\(|plausible|fonts\.googleapis|cdn\.|segment\.|hotjar|facebook\.net)/i.test(html + readFileSync(join(root, 'app.js'), 'utf8') + css), 'sin trackers');
ok(/<html lang="en">/.test(html) && /name="viewport"/.test(html) && /<h1\b/.test(html));
for (const m of html.matchAll(/<img\b[^>]*>/g)) ok(/\salt=/.test(m[0]), `img sin alt: ${m[0].slice(0, 60)}`);
ok(readFileSync(join(root, 'app.js'), 'utf8').includes("api.github.com/repos/' + REPO + '/releases/latest"), 'usa releases/latest');

// --- Ejecución de start() con un DOM de mentira (sin navegador): sin API y con API
function el(attrs = {}) {
  const e = {
    attrs: { ...attrs }, children: [], text: '', html: '', open: false, cls: new Set(), listeners: {}, byTag: {},
    getAttribute(k) { return k in this.attrs ? this.attrs[k] : null; },
    setAttribute(k, v) { this.attrs[k] = String(v); },
    addEventListener(t, f) { this.listeners[t] = f; },
    classList: { toggle(c, on) { on ? e.cls.add(c) : e.cls.delete(c); } },
    appendChild(c) { this.children.push(c); this.byTag['.you'] = c; return c; },
    removeChild(c) { this.children = this.children.filter((x) => x !== c); delete this.byTag['.you']; },
    querySelector(sel) { return this.byTag[sel] || null; },
    set textContent(v) { this.text = v; }, get textContent() { return this.text; },
    set innerHTML(v) { this.html = v; }, get innerHTML() { return this.html; },
    set src(v) { this.attrs.src = v; }, set alt(v) { this.attrs.alt = v; },
  };
  return e;
}
function page(opts) {
  const hero = el({ href: '#all' }), detail = el(), note = el(), version = el();
  const cards = ['android', 'windows', 'macos', 'linux', 'ios'].map((p) => {
    const c = el({ 'data-platform': p }); const h3 = el(); const det = el(); c.byTag.h3 = h3; c.byTag.details = det; return c;
  });
  cards.forEach((c) => { const q = c.querySelector.bind(c); c.querySelector = (sel) => (sel === 'h3' ? c.byTag.h3 : sel === 'details' ? c.byTag.details : q(sel)); });
  // `$('h3', c)` y `$('.you', h)` usan querySelector del contenedor
  cards.forEach((c) => { const h = c.byTag.h3; const q = h.querySelector.bind(h); h.querySelector = (sel) => q(sel); });
  const link = el({ 'data-file': 'PKArkTools.apk', href: '' });
  const langBtns = [el({ 'data-lang': 'en' }), el({ 'data-lang': 'es' })];
  const titled = el({ 'data-i18n': 'hero_title' });
  const imgs = [el({ 'data-shot': 'desktop' }), el({ 'data-shot': 'v28-1-guarderia' })];
  const lists = { '[data-i18n]': [titled], '[data-i18n-html]': [], '[data-i18n-attr]': [], '.lang button': langBtns, '.card': cards, 'img[data-shot]': imgs, 'a[data-file]': [link], '[data-file-label]': [] };
  const single = { '#hero-btn': hero, '#hero-detail': detail, '#hero-note': note, '#version': version };
  const doc = { documentElement: { lang: '' }, title: '', querySelector: (s) => single[s] || null, querySelectorAll: (s) => lists[s] || [], createElement: () => el() };
  const store = {};
  const win = {
    navigator: { userAgent: opts.ua, platform: opts.platform || '', maxTouchPoints: 0, languages: opts.langs || ['en-US'] },
    location: { search: opts.search || '' },
    localStorage: { getItem: (k) => store[k] ?? null, setItem: (k, v) => { store[k] = v; } },
    fetch: opts.fetch, setTimeout: () => 0, clearTimeout: () => {}, AbortController,
  };
  return { doc, win, hero, detail, note, version, cards, link, titled, langBtns, imgs, store };
}
const flush = () => new Promise((r) => setTimeout(r, 0));
{
  const src = readFileSync(join(root, 'app.js'), 'utf8');
  const run = new Function('document', 'window', 'module', src.replace(/^'use strict';/, ''));
  // 1) Android, API caída: botón grande al enlace estable
  let p = page({ ua: UA.android, platform: 'Linux armv81', langs: ['es-ES'], fetch: () => Promise.reject(new Error('offline')) });
  run(p.doc, p.win, undefined); await flush();
  eq(p.hero.attrs.href, LATEST + 'PKArkTools.apk', 'android sin API');
  eq(p.hero.text, 'Descargar para Android');
  eq(p.titled.text, 'Descarga PKArkTools');
  eq(p.version.text, 'Última versión');
  ok(p.cards[0].cls.has('is-yours') && !p.cards[1].cls.has('is-yours'));
  eq(p.doc.documentElement.lang, 'es');
  // 2) Windows, API rate limited (403)
  p = page({ ua: UA.win, platform: 'Win32', fetch: () => Promise.resolve({ ok: false, status: 403, json: async () => ({}) }) });
  run(p.doc, p.win, undefined); await flush();
  eq(p.hero.attrs.href, LATEST + 'PKArkTools-windows-setup.exe', 'windows con límite de la API');
  eq(p.hero.text, 'Download for Windows');
  // 3) macOS, API correcta con release antiguo: versión, fecha y enlace versionado
  const json = { tag_name: 'v2.5.0', published_at: '2026-12-01T10:00:00Z', assets: old };
  p = page({ ua: UA.mac, platform: 'MacIntel', fetch: () => Promise.resolve({ ok: true, status: 200, json: async () => json }) });
  run(p.doc, p.win, undefined); await flush();
  eq(p.hero.attrs.href, D + 'PKArkTools-v2.5.0-macos.dmg');
  ok(/v2\.5\.0/.test(p.version.text) && /2026/.test(p.version.text), p.version.text);
  ok(/20 MB/.test(p.detail.text), p.detail.text);
  ok(p.store['pkark-latest-release'], 'guarda la caché');
  // 4) iPhone: la guía de AltStore; Linux; desconocido
  p = page({ ua: UA.iphone, platform: 'iPhone', fetch: () => Promise.reject(new Error('x')) });
  run(p.doc, p.win, undefined); await flush();
  ok(p.hero.attrs.href.includes('docs/usuario/instalar.md#iphone-y-ipad-con-altstore'));
  p = page({ ua: UA.linux, platform: 'Linux x86_64', fetch: () => Promise.reject(new Error('x')) });
  run(p.doc, p.win, undefined); await flush();
  eq(p.hero.attrs.href, LATEST + 'PKArkTools-linux-x64.tar.gz');
  p = page({ ua: UA.cros, platform: 'Linux x86_64', fetch: () => Promise.reject(new Error('x')) });
  run(p.doc, p.win, undefined); await flush();
  eq(p.hero.attrs.href, '#all'); eq(p.hero.text, 'See all downloads');
  // 5) Cambio de idioma con el interruptor y sin fetch ni localStorage
  p = page({ ua: UA.win, platform: 'Win32' }); p.win.fetch = undefined; p.win.localStorage = { getItem() { throw new Error('blocked'); }, setItem() { throw new Error('blocked'); } };
  run(p.doc, p.win, undefined);
  eq(p.hero.text, 'Download for Windows');
  p.langBtns[1].listeners.click();
  eq(p.hero.text, 'Descargar para Windows'); eq(p.langBtns[1].attrs['aria-pressed'], 'true');
  eq(p.imgs[0].attrs.src, 'assets/shots/es-desktop.webp');
  // 6) Una etiqueta de versión rara no se pinta
  p = page({ ua: UA.win, platform: 'Win32', fetch: () => Promise.resolve({ ok: true, status: 200, json: async () => ({ tag_name: '<b>x</b>', assets: [] }) }) });
  run(p.doc, p.win, undefined); await flush();
  eq(p.version.text, 'Latest release');
}
console.log(`OK: ${n} comprobaciones de docs/site`);
