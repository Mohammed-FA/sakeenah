// Stores the whole app on the first visit so that it opens without a connection.
// deployment/web/publish.ps1 fills in the two values below.
const VERSION = '__VERSION__';
const FILES = [/*__FILES__*/];
// Recitations the app stored while they played (lib/features/quran/web_audio_web.dart); kept across updates.
const AUDIO = 'quran-audio', CDN = 'https://cdn.mp3quran.net/audio/';

self.addEventListener('install', (e) =>
  e.waitUntil(caches.open(VERSION).then((c) => c.addAll(FILES.map((f) => new Request(f, { cache: 'reload' }))))));

self.addEventListener('activate', (e) =>
  e.waitUntil(caches.keys()
    .then((keys) => Promise.all(keys.filter((k) => k !== VERSION && k !== AUDIO).map((k) => caches.delete(k))))
    .then(() => self.clients.claim())));

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== self.location.origin) return;
  const at = url.pathname.indexOf('/qaudio/');
  e.respondWith(at < 0 ? answer(e.request) : recitation(e.request, CDN + url.pathname.slice(at + 8)));
});

async function answer(request) {
  const cache = await caches.open(VERSION);
  const hit = await cache.match(request.mode === 'navigate' ? './' : request, { ignoreSearch: true });
  return hit ? ranged(hit, request) : fetch(request);
}

// Offline from storage when the whole surah is there; otherwise straight from the CDN, which allows CORS and ranges.
async function recitation(request, cdn) {
  const hit = await (await caches.open(AUDIO)).match(cdn);
  if (hit) return ranged(hit, request);
  const range = request.headers.get('range');
  return fetch(cdn, { mode: 'cors', headers: range ? { range } : {} });
}

async function ranged(hit, request) {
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
