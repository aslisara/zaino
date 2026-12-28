'use strict';
{
const API = location.hostname === 'localhost' ? 'http://localhost:8080' : 'https://zaino.onrender.com';
const tr = (navigator.language || 'tr').toLowerCase().startsWith('tr');
const t = (a, b) => tr ? a : b;
const $ = id => document.getElementById(id);
document.documentElement.lang = tr ? 'tr' : 'en';

// Gezinin her metni textContent ile yazılır: linki açan kişinin sayfasında HTML olarak çalışamaz.
function el(ad, metin, sinif) {
  const e = document.createElement(ad);
  if (metin != null) e.textContent = metin;
  if (sinif) e.className = sinif;
  return e;
}
const SVG = 'http://www.w3.org/2000/svg';
function svg(ad, ozellik, ...cocuk) {
  const e = document.createElementNS(SVG, ad);
  for (const k in ozellik) e.setAttribute(k, ozellik[k]);
  e.append(...cocuk);
  return e;
}
function rastgele(s) { return () => (s = s * 16807 % 2147483647) / 2147483647; }

const gun = s => { const [y, a, g] = s.split('-').map(Number); return new Date(y, a - 1, g); };
const yaz = (d, o) => d.toLocaleDateString(tr ? 'tr-TR' : 'en-GB', o);
function aralik(bas, son) {
  const a = gun(bas), b = gun(son), tam = { day: 'numeric', month: 'long', year: 'numeric' };
  if (+a === +b) return yaz(a, tam);
  if (a.getFullYear() !== b.getFullYear()) return `${yaz(a, tam)} – ${yaz(b, tam)}`;
  if (a.getMonth() !== b.getMonth()) return `${yaz(a, { day: 'numeric', month: 'long' })} – ${yaz(b, tam)}`;
  return `${a.getDate()}–${yaz(b, tam)}`;
}
const konumlu = s => Number.isFinite(s.latitude) && Number.isFinite(s.longitude);

/** Günün durakları, birbirlerine göre gerçek yerleriyle, takımyıldızı gibi. */
function gok(duraklar, no) {
  const w = 520, h = 340, pay = 70;
  const l = duraklar.map((s, i) => ({ s, n: i + 1 })).filter(d => konumlu(d.s));
  if (l.length < 2) return null;
  const k = Math.cos(l[0].s.latitude * Math.PI / 180);
  const X = l.map(d => d.s.longitude * k), Y = l.map(d => -d.s.latitude);
  const x0 = Math.min(...X), x1 = Math.max(...X), y0 = Math.min(...Y), y1 = Math.max(...Y);
  const z = Math.min((w - 2 * pay) / Math.max(x1 - x0, 1e-5), (h - 2 * pay) / Math.max(y1 - y0, 1e-5));
  const P = l.map((d, i) => [w / 2 + (X[i] - (x0 + x1) / 2) * z, h / 2 + (Y[i] - (y0 + y1) / 2) * z]);
  // Çok yakın duraklar üst üste binmesin.
  for (let tur = 0; tur < 40; tur++) for (let i = 0; i < P.length; i++) for (let j = i + 1; j < P.length; j++) {
    let dx = P[j][0] - P[i][0], dy = P[j][1] - P[i][1], u = Math.hypot(dx, dy);
    if (u >= 42) continue;
    if (u < .01) { dx = 1; dy = 0; u = 1; }
    const it = (42 - Math.min(u, 42)) / 2 + .1;
    for (const [q, yon] of [[P[i], -1], [P[j], 1]]) {
      q[0] = Math.min(w - 26, Math.max(26, q[0] + yon * dx / u * it));
      q[1] = Math.min(h - 26, Math.max(26, q[1] + yon * dy / u * it));
    }
  }
  const r = rastgele(no * 97 + 11), s = svg('svg', { viewBox: `0 0 ${w} ${h}`, role: 'img',
    'aria-label': t(`${no}. günün durakları, birbirlerine göre yerleriyle`, `Stops of day ${no}, placed relative to each other`) });
  s.append(svg('defs', {}, svg('radialGradient', { id: 'isik' + no },
    svg('stop', { offset: .4, 'stop-color': '#ff8066', 'stop-opacity': .45 }), svg('stop', { offset: 1, 'stop-color': '#ff8066', 'stop-opacity': 0 }))));
  for (let i = 0; i < 70; i++) s.append(svg('circle', { cx: (r() * w).toFixed(1), cy: (r() * h).toFixed(1), r: (.5 + r() * r() * 1.3).toFixed(2), fill: '#d9e4ff', opacity: (.2 + r() * .6).toFixed(2) }));
  s.append(svg('polyline', { points: P.map(q => q.map(v => v.toFixed(1)).join()).join(' '), fill: 'none', stroke: '#8fa8e8', 'stroke-width': 2 }));
  P.forEach(([x, y], i) => s.append(
    svg('circle', { cx: x, cy: y, r: 30, fill: `url(#isik${no})` }), svg('circle', { cx: x, cy: y, r: 17, fill: '#ff8066' }),
    svg('text', { x, y: y + 6, 'text-anchor': 'middle', 'font-family': 'Figtree', 'font-weight': 600, 'font-size': 17, fill: '#0c1535' }, String(l[i].n))));
  const kutu = el('div', null, 'gok');
  kutu.append(s);
  return kutu;
}

function gunBolumu(d, sehir) {
  const b = el('section', null, 'gun'), bas = el('div');
  bas.append(el('h2', t(`${d.dayNumber}. gün`, `Day ${d.dayNumber}`)));
  if (d.date) { const z = el('time', yaz(gun(d.date), { day: 'numeric', month: 'long', weekday: 'long' })); z.dateTime = d.date; bas.append(z); }
  b.append(bas);
  const harita = gok(d.stops, d.dayNumber);
  if (harita) { b.classList.add('haritali'); b.append(harita); }
  if (!d.stops.length) { b.append(el('p', t('Bu gün serbest.', 'A free day.'), 'bos')); return b; }
  const liste = el('ol');
  d.stops.forEach((s, i) => {
    const a = el('a'), orta = el('div'), li = el('li');
    a.href = 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent(`${s.name}, ${sehir}`);
    a.target = '_blank'; a.rel = 'noopener';
    a.setAttribute('aria-label', t(`${s.name}, haritada aç`, `${s.name}, open in maps`));
    orta.append(el('strong', s.name));
    if (s.note) orta.append(el('span', s.note));
    a.append(el('b', i + 1), orta, svg('svg', { width: 22, height: 22, viewBox: '0 0 24 24', fill: 'none', 'stroke-width': 1.7, 'stroke-linejoin': 'round', 'aria-hidden': 'true' },
      svg('path', { d: 'M12 21s7-6.2 7-11.5a7 7 0 0 0-14 0C5 14.8 12 21 12 21z' }), svg('circle', { cx: 12, cy: 9.5, r: 2.4 })));
    li.append(a); liste.append(li);
  });
  b.append(liste);
  return b;
}

// ---------- Üstteki görsel ----------
async function json(url) {
  try { const r = await fetch(url, { signal: AbortSignal.timeout(8000) }); return r.ok ? await r.json() : null; } catch { return null; }
}
const KOTU = /map|harita|flag|bayrak|logo|coat|arms|seal|locator|icon|diagram|chart|plan|relief|sentinel|satellite|collage|montage|kolaj|1[0-8]\d\d/i;
/** Yatay ve yeterince büyük değilse kullanılmaz. */
function yukle(url) {
  return new Promise(ok => {
    const i = new Image(), sure = setTimeout(() => ok(null), 9000);
    i.onload = () => { clearTimeout(sure); ok(i.naturalWidth >= 900 && i.naturalWidth / i.naturalHeight >= 1.2 ? i : null); };
    i.onerror = () => { clearTimeout(sure); ok(null); };
    i.src = url;
  });
}
const buyuk = u => (u.startsWith('//') ? 'https:' + u : u).replace(/\/\d+px-/, '/1280px-');
/** Uygulamanın şehir rehberindeki gibi Vikipedi'den şehir fotoğrafı arar. */
async function fotograf(sehir) {
  const adaylar = [], ad = encodeURIComponent(sehir.trim().replace(/ /g, '_'));
  let yer = null;
  for (const dil of ['tr', 'en']) {
    const kok = `https://${dil}.wikipedia.org/api/rest_v1/page/`;
    const [oz, liste] = await Promise.all([json(kok + 'summary/' + ad), json(kok + 'media-list/' + ad)]);
    if (!oz || oz.type === 'disambiguation') continue;
    if (!yer && oz.coordinates) yer = [oz.coordinates.lon, oz.coordinates.lat];
    const ilk = oz.thumbnail && oz.thumbnail.source;
    if (ilk && /\.jpe?g/i.test(ilk) && !KOTU.test(decodeURIComponent(ilk.split('/').pop()))) adaylar.push(ilk);
    for (const i of (liste && liste.items) || []) {
      if (i.type === 'image' && /\.jpe?g$/i.test(i.title) && !KOTU.test(i.title) && i.srcset && i.srcset.length) adaylar.push(i.srcset[i.srcset.length - 1].src);
    }
    if (adaylar.length) break;
  }
  for (const u of [...new Set(adaylar.map(buyuk))].slice(0, 5)) {
    const i = await yukle(u);
    if (i) return { i, yer };
  }
  return { i: null, yer };
}

function betik(src) {
  return new Promise((ok, hata) => { const s = el('script'); s.src = src; s.onload = ok; s.onerror = hata; document.head.append(s); });
}
/** Zaino'nun küresi: gece göğünde gidilecek şehre döner. */
async function kure(kutu, sehir, yer) {
  const [W] = await Promise.all([json('dunya.json'), betik('kure-lib.js'), document.fonts.ready]);
  if (!W) return;
  const K = window.Kure, c = el('canvas'), x = c.getContext('2d');
  c.setAttribute('aria-hidden', 'true');
  kutu.append(c);
  const kara = K.feature(W, W.objects.land), sinir = K.mesh(W, W.objects.countries, (a, b) => a !== b), ag = K.geoGraticule10();
  const ulke = yer && K.feature(W, W.objects.countries).features.find(f => K.geoContains(f, yer));
  const hedef = yer || [20, 35];
  const daire = (a, b, r) => { x.beginPath(); x.arc(a, b, r, 0, 7); x.fill(); };
  const gecis = (g, ...d) => { d.forEach(([o, renk]) => g.addColorStop(o, renk)); x.fillStyle = g; };
  function ciz(z) {
    const w = c.clientWidth, h = c.clientHeight, d = Math.min(devicePixelRatio || 1, 2);
    if (!w) return;
    if (c.width !== Math.round(w * d) || c.height !== Math.round(h * d)) { c.width = Math.round(w * d); c.height = Math.round(h * d); }
    x.setTransform(d, 0, 0, d, 0, 0); x.clearRect(0, 0, w, h);
    const genis = w >= 820, R = genis ? Math.min(430, w * .36) : Math.max(w * .86, 320);
    const cx = genis ? Math.max(w * .74, w / 2 + 300) : w / 2, cy = genis ? h * .62 : R * 1.17, r = rastgele(7);
    for (let i = 0; i < (genis ? 190 : 60); i++) { x.globalAlpha = .2 + r() * .6; x.fillStyle = '#d9e4ff'; daire(r() * w, r() * h, .5 + r() * r() * 1.2); }
    x.globalAlpha = 1;
    gecis(x.createRadialGradient(cx, cy, R * .96, cx, cy, R * 1.16), [0, 'rgba(79,168,255,.5)'], [1, 'rgba(79,168,255,0)']); daire(cx, cy, R * 1.16);
    gecis(x.createRadialGradient(cx - R * .35, cy - R * .45, 0, cx, cy, R * 1.05), [0, '#3f8fd8'], [.55, '#1f5fb0'], [1, '#0b2a5e']); daire(cx, cy, R);
    const e = 1 - (1 - z) ** 3, egim = genis ? 30 : 22;
    const bak = [hedef[0] + 54 * (1 - e), (hedef[1] - egim) * e + 10 * (1 - e)];
    const pr = K.geoOrthographic().scale(R).translate([cx, cy]).rotate([-bak[0], -bak[1]]).clipAngle(90), yol = K.geoPath(pr, x);
    const sekil = (o, dolgu, cizgi) => { x.beginPath(); yol(o); if (dolgu) { x.fillStyle = dolgu; x.fill(); } if (cizgi) { x.strokeStyle = cizgi; x.stroke(); } };
    x.lineJoin = 'round'; x.lineWidth = .7;
    sekil(ag, null, 'rgba(217,228,255,.16)');
    const yesil = x.createRadialGradient(cx - R * .3, cy - R * .4, 0, cx, cy, R);
    yesil.addColorStop(0, '#8ccb8a'); yesil.addColorStop(1, '#62ad74');
    sekil(kara, yesil, 'rgba(47,111,71,.9)'); sekil(sinir, null, 'rgba(255,255,255,.32)');
    if (ulke) sekil(ulke, '#d9e4ff', '#fff');
    gecis(x.createRadialGradient(cx - R * .2, cy - R * .25, R * .5, cx, cy, R), [0, 'rgba(6,11,32,0)'], [1, 'rgba(6,11,32,.5)']); daire(cx, cy, R);
    if (!yer) return;
    const [px, py] = pr(yer);
    x.globalAlpha = Math.max(0, z * 3 - 2);
    gecis(x.createRadialGradient(px, py, 4, px, py, 34), [0, 'rgba(255,128,102,.6)'], [1, 'rgba(255,128,102,0)']); daire(px, py, 34);
    x.fillStyle = '#ff8066'; x.strokeStyle = '#fff'; x.lineWidth = 2.5; daire(px, py, 8); x.stroke();
    x.font = '600 17px Figtree,sans-serif';
    const m = x.measureText(sehir).width;
    x.fillStyle = '#fff'; x.beginPath(); x.roundRect(px - m / 2 - 14, py - 54, m + 28, 34, 17); x.fill();
    x.fillStyle = '#0c1535'; x.textAlign = 'center'; x.fillText(sehir, px, py - 31);
    x.globalAlpha = 1;
  }
  let bitti = matchMedia('(prefers-reduced-motion:reduce)').matches, bas;
  const adim = n => { bas ??= n; const z = Math.min(1, (n - bas) / 2200); ciz(z); if (z < 1) requestAnimationFrame(adim); else bitti = true; };
  if (bitti) ciz(1); else requestAnimationFrame(adim);
  new ResizeObserver(() => { if (bitti) ciz(1); }).observe(c);
}

async function gorsel(gezi) {
  const kutu = $('gorsel'), { i, yer } = await fotograf(gezi.city);
  if (i) {
    i.alt = gezi.city;
    kutu.append(i, el('span', t('Fotoğraf: Wikimedia Commons', 'Photo: Wikimedia Commons'), 'kaynak'));
    return;
  }
  const l = gezi.days.flatMap(d => d.stops).filter(konumlu);
  const orta = k => l.map(s => s[k]).sort((a, b) => a - b)[l.length >> 1];
  await kure(kutu, gezi.city, l.length ? [orta('longitude'), orta('latitude')] : yer);
}

// ---------- Geziyi getir ve göster ----------
function goster(g) {
  const durak = g.days.reduce((n, d) => n + d.stops.length, 0), uzunluk = g.days.length;
  document.title = `${g.title} · Zaino`;
  $('kimden').textContent = g.sharedBy ? t(`${g.sharedBy} seninle bir gezi paylaştı`, `${g.sharedBy} shared a trip with you`) : t('Seninle bir gezi paylaşıldı', 'A trip was shared with you');
  $('baslik').textContent = g.title;
  $('baslik').classList.toggle('uzun', g.title.length > 48);
  $('ozet').textContent = [g.startDate ? aralik(g.startDate, g.endDate || g.startDate) : `${g.city}, ${t(uzunluk + ' gün', uzunluk + (uzunluk === 1 ? ' day' : ' days'))}`,
    durak && t(`${durak} durak`, durak === 1 ? '1 stop' : `${durak} stops`)].filter(Boolean).join(', ');
  $('gunler').replaceChildren(...g.days.map(d => gunBolumu(d, g.city)));
  alt();
  gorsel(g).catch(() => {});
}
function alt() {
  $('altBaslik').textContent = t('Senin sıradaki gezin nereye?', 'Where to next for you?');
  $('altMetin').textContent = t('Zaino’da bir şehir seç, günlerini söyle, gezi planın hazır olsun.', 'Pick a city in Zaino, tell it your days, and your plan is ready.');
  $('uygulama').textContent = t('Kendi gezini planla', 'Plan your own trip');
  $('alt').hidden = false;
}
function soyle(baslik, metin, tekrar) {
  $('kimden').textContent = '';
  $('baslik').textContent = baslik; $('ozet').textContent = metin;
  $('tekrar').hidden = !tekrar; $('tekrar').textContent = t('Tekrar dene', 'Try again');
}
async function ac() {
  const kod = location.hash.slice(1);
  $('gorsel').replaceChildren(); $('gunler').replaceChildren(); $('alt').hidden = true;
  const yok = () => { document.querySelector('header').classList.add('kisa'); soyle(t('Bu gezi artık paylaşılmıyor', 'This trip is no longer shared'), t('Linki gönderen kişi paylaşımı kapatmış olabilir.', 'The person who sent the link may have turned sharing off.')); alt(); };
  if (!/^[\w-]{10,64}$/.test(kod)) return yok();
  document.querySelector('header').classList.remove('kisa');
  soyle(t('Gezi açılıyor', 'Opening the trip'), '');
  // Ücretsiz sunucu uyuyorsa uyanması bir dakikayı bulabilir.
  const bekle = setTimeout(() => { $('ozet').textContent = t('Zaino uyanıyor, bu bir dakika sürebilir.', 'Zaino is waking up, this can take a minute.'); }, 4000);
  try {
    const r = await fetch(`${API}/api/shared/${kod}`, { signal: AbortSignal.timeout(100000) });
    if (r.status === 404) return yok();
    if (!r.ok) throw 0;
    goster(await r.json());
  } catch {
    soyle(t('Gezi açılamadı', 'The trip could not be opened'), t('Bağlantını kontrol edip tekrar dene.', 'Check your connection and try again.'), true);
  } finally { clearTimeout(bekle); }
}
$('tekrar').onclick = ac;
addEventListener('hashchange', ac);
ac();
}
