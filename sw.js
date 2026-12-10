// Oriel offline cache. Bump VERSION whenever the app files change.
const VERSION = '3.1.5';
const CACHE = 'oriel-' + VERSION;
// Only Oriel's own caches are cleared: other apps on the same github.io address keep theirs.
const OURS = k => k.startsWith('oriel-') || k.startsWith('quire-') || /^\d+\.\d+\.\d+$/.test(k);
const SHELL = ['./', 'index.html', 'privacy.html', 'manifest.webmanifest', 'vendor/jszip.min.js', 'vendor/pdf.min.js', 'vendor/pdf.worker.min.js', 'icons/icon-192.png', 'icons/icon-512.png', 'icons/apple-touch-icon.png'];
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting())); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== CACHE && OURS(k)).map(k => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener('fetch', e => {
  const req = e.request; if (req.method !== 'GET') return; const url = new URL(req.url);
  const own = url.origin === location.origin, font = /fonts\.(googleapis|gstatic)\.com$/.test(url.hostname);
  if (!own && !font) return; // the dictionary and anything else goes straight to the network
  e.respondWith(caches.open(CACHE).then(async cache => {
    const hit = await cache.match(req, { ignoreSearch: own });
    const fresh = fetch(req).then(res => { if (res && (res.ok || res.type === 'opaque')) cache.put(req, res.clone()); return res; }).catch(() => hit);
    return hit || fresh;
  }));
});
