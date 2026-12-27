// version and resources are generated from the packaged bytes.
const prefix = 'zdrasti-shell:' + self.registration.scope + ':';
const cacheName = prefix + version;
const url = path => new URL(path, self.registration.scope).href;
const urls = new Set(Object.keys(resources).map(url));

self.addEventListener('install', event => {
  // addAll is atomic. A failed install leaves the old worker and cache intact.
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.addAll(Object.entries(resources).map(([path, integrity]) =>
      new Request(url(path), {integrity, cache:'no-store', credentials:'omit', redirect:'error'})));
  })());
});

// Let existing clients finish before activation. Never force a reload.
self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(prefix) && name !== cacheName) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('message', event => {
  if (event.data !== 'verify' || !event.ports.length) return;
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    const keys = new Set((await cache.keys()).map(request => request.url));
    event.ports[0].postMessage([...urls].every(key => keys.has(key)));
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('authorization')) return;
  const key = request.url === self.registration.scope ? url('index.html') : request.url;
  if (!urls.has(key)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const hit = await cache.match(key);
    if (hit) return hit;
    const path = key.slice(self.registration.scope.length);
    const response = await fetch(key, {integrity:resources[path], credentials:'omit', redirect:'error'});
    if (response.ok) await cache.put(key, response.clone()).catch(() => {});
    return response;
  })());
});
