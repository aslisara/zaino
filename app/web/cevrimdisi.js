// Uygulamanın kendisi de internetsiz açılsın: son indirilen dosyalar tarayıcıda saklanır.
// Önce internete bakılır, böylece yeni sürüm hemen gelir; cevap gelmezse kopya kullanılır.
// Yalnız uygulamanın kendi dosyaları ve yazı tipleri saklanır; sunucudan gelen kişisel veriler saklanmaz.
const DEPO = 'zaino-1';
const KOK = new URL('./', self.location).href;
const bizim = u => u.startsWith(KOK) || u.startsWith('https://fonts.gstatic.com/');

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));

// İlk açılışta bu dosya devreye girmeden inenleri sayfa bildirir.
self.addEventListener('message', e => {
  if (!Array.isArray(e.data)) return;
  e.waitUntil(caches.open(DEPO).then(d => Promise.all(e.data.filter(bizim).map(async u => {
    if (!(await d.match(u))) await d.add(u).catch(() => {});
  }))));
});

async function getir(istek) {
  const depo = await caches.open(DEPO);
  const kopya = await depo.match(istek, { ignoreSearch: istek.mode === 'navigate' });
  const ag = fetch(istek).then(async c => {
    if (c.ok) await depo.put(istek, c.clone()).catch(() => {});
    return c;
  });
  if (!kopya) return ag;
  // Çeken ama açılmayan internette uzun süre bekletmez.
  const sure = new Promise(ok => setTimeout(() => ok(kopya), 6000));
  return Promise.race([ag.catch(() => kopya), sure]);
}

self.addEventListener('fetch', e => {
  if (e.request.method === 'GET' && bizim(e.request.url)) e.respondWith(getir(e.request));
});
