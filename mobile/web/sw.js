// Stores the whole app on the first visit so that it opens without a connection.
// deployment/web/publish.ps1 fills in the two values below.
const VERSION = '__VERSION__';
const FILES = [/*__FILES__*/];

self.addEventListener('install', (e) =>
  e.waitUntil(caches.open(VERSION).then((c) => c.addAll(FILES.map((f) => new Request(f, { cache: 'reload' }))))));

self.addEventListener('activate', (e) =>
  e.waitUntil(caches.keys()
    .then((keys) => Promise.all(keys.filter((k) => k !== VERSION).map((k) => caches.delete(k))))
    .then(() => self.clients.claim())));

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== self.location.origin) return;
  e.respondWith(answer(e.request));
});

async function answer(request) {
  const cache = await caches.open(VERSION);
  const hit = await cache.match(request.mode === 'navigate' ? './' : request, { ignoreSearch: true });
  if (!hit) return fetch(request);
  // Safari plays audio only when the server answers byte ranges.
  const range = /^bytes=(\d+)-(\d*)$/.exec(request.headers.get('range') || '');
  if (!range) return hit;
  const body = await hit.blob(), start = +range[1], end = Math.min(range[2] ? +range[2] : body.size - 1, body.size - 1);
  if (start > end) return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${body.size}` } });
  return new Response(body.slice(start, end + 1), {
    status: 206,
    headers: {
      'Content-Type': hit.headers.get('Content-Type') || 'application/octet-stream',
      'Content-Range': `bytes ${start}-${end}/${body.size}`,
      'Content-Length': `${end - start + 1}`,
      'Accept-Ranges': 'bytes',
    },
  });
}
