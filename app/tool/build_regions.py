"""assets/data/regions.json dosyasını üretir: ülkelerin bölge sınırları ve şehirlerin bölgesi.

Kaynak Natural Earth 10m (kamu malı), github.com/nvkelso/natural-earth-vector/geojson:
  ne_10m_admin_1_states_provinces.geojson, ne_10m_populated_places.geojson
Kullanım: pip install shapely && python tool/build_regions.py <admin1.geojson> <places.geojson>
"""
import collections
import json
import math
import pathlib
import re
import sys

import shapely
from shapely.geometry import Point, shape
from shapely.ops import unary_union

APP = pathlib.Path(__file__).resolve().parent.parent
STEP = 0.01  # koordinat birimi (derece)
SIMPLIFY = 0.03
SMALL_KM2 = 1500  # bundan küçük bölge (Berlin, Viyana, Prag) komşusuyla birleşir
KEEP = {'Türkiye'}  # illeri küçük de olsa ayrı kalır (Yalova, Kilis)
MANY = 90  # bu kadar çok ilçesi olan ülkede üst bölgeler kullanılır

# Uygulamadaki ad -> Natural Earth ülke kodu (İngilizce adı eşleşmeyenler)
COUNTRY = {
    'ABD': 'USA', 'Vatikan': 'VAT', 'Doğu Timor': 'TLS', 'Kongo': 'COG', 'Kongo Demokratik Cumhuriyeti': 'COD',
    'Esvatini': 'SWZ', 'Gine-Bissau': 'GNB', 'Güney Sudan': 'SDS', 'Bahamalar': 'BHS', 'Mikronezya': 'FSM',
}
# Uygulamanın bu ülkelerin içinde saydığı, veride ayrı duran yerler
EXTRA = {'Çin': ['HKG', 'MAC'], 'Somali': ['SOL']}
# Natural Earth yer listesinde olmayan şehirler: (enlem, boylam)
PLACES = {
    'Doğu Timor/Baucau': (-8.47, 126.46),
    'Çad/Encamina': (16.90, 21.60),
    'Gine-Bissau/Bijagos': (11.25, -16.0),
    'Güney Sudan/Cuba': (4.85, 31.60),
    'Güney Sudan/Wau': (7.70, 28.00),
    'Bahamalar/Exuma': (23.55, -75.85),
    'Mikronezya/Pohnpei': (6.88, 158.22),
    'Türkiye/Kapadokya': (38.64, 34.83),
    'Türkiye/Bodrum': (37.03, 27.43),
    'Türkiye/Pamukkale': (37.92, 29.12),
    'Türkiye/Marmaris': (36.85, 28.27),
    'İtalya/Amalfi': (40.63, 14.60),
    'Fransa/Cannes': (43.55, 7.02),
    'Fransa/Mont Saint-Michel': (48.62, -1.50),
    'Fransa/Chamonix': (45.92, 6.87),
    'Yunanistan/Santorini': (36.40, 25.46),
    'Yunanistan/Girit': (35.24, 24.90),
    'Yunanistan/Mikonos': (37.45, 25.35),
    'Yunanistan/Meteora': (39.71, 21.63),
    'Yunanistan/Nafplio': (37.57, 22.80),
    'Hollanda/Delft': (52.01, 4.36),
    'Hollanda/Leiden': (52.16, 4.49),
    'Portekiz/Sintra': (38.80, -9.38),
    'Portekiz/Madeira': (32.75, -17.0),
    'Portekiz/Lagos': (37.10, -8.67),
    'Portekiz/Azor Adaları': (37.78, -25.5),
    'İsviçre/Interlaken': (46.69, 7.86),
    'İsviçre/Zermatt': (46.02, 7.75),
    'Avusturya/Hallstatt': (47.56, 13.65),
    'Çekya/Karlovy Vary': (50.23, 12.87),
    'Çekya/Český Krumlov': (48.81, 14.32),
    'Çekya/Pilsen': (49.75, 13.38),
    'Macaristan/Balaton': (46.95, 17.89),
    'Polonya/Zakopane': (49.30, 19.95),
    'Hırvatistan/Hvar': (43.17, 16.44),
    'Hırvatistan/Rovinj': (45.08, 13.64),
    'Hırvatistan/Plitvice': (44.88, 15.62),
    'Norveç/Lofoten': (68.20, 13.90),
    'İzlanda/Vik': (63.42, -19.01),
    'Karadağ/Kotor': (42.42, 18.77),
    'Karadağ/Budva': (42.29, 18.84),
    'Malta/Sliema': (35.91, 14.50),
    'Malta/Mdina': (35.89, 14.40),
    'Gürcistan/Kazbegi': (42.66, 44.64),
    'Gürcistan/Mestia': (43.05, 42.73),
    'Gürcistan/Signagi': (41.62, 45.92),
    'Azerbaycan/Gabala': (40.98, 47.85),
    'Japonya/Nara': (34.68, 135.83),
    'Japonya/Okinawa': (26.40, 127.85),
    'Çin/Hong Kong': (22.38, 114.15),
    'Çin/Makao': (22.19, 113.54),
    'Tayland/Pattaya': (12.93, 100.89),
    'Tayland/Koh Samui': (9.51, 100.01),
    'Vietnam/Ho Chi Minh': (10.78, 106.70),
    'Vietnam/Hoi An': (15.88, 108.33),
    'Vietnam/Sapa': (22.34, 103.84),
    'Kamboçya/Sihanoukville': (10.63, 103.52),
    'Endonezya/Bali': (-8.45, 115.15),
    'Endonezya/Lombok': (-8.60, 116.30),
    'Endonezya/Komodo': (-8.55, 119.45),
    'Malezya/Langkawi': (6.35, 99.80),
    'Filipinler/Palawan': (9.80, 118.70),
    'Filipinler/Boracay': (11.97, 121.92),
    'Filipinler/Bohol': (9.85, 124.14),
    'Filipinler/Siargao': (9.86, 126.05),
    'Hindistan/Goa': (15.40, 74.00),
    'Hindistan/Kerala': (10.30, 76.50),
    'Nepal/Lumbini': (27.48, 83.28),
    'Sri Lanka/Ella': (6.87, 81.05),
    'Suudi Arabistan/AlUla': (26.61, 37.92),
    'Ürdün/Petra': (30.33, 35.44),
    'Ürdün/Wadi Rum': (29.58, 35.42),
    'Ürdün/Cerş': (32.28, 35.90),
    'Ürdün/Ölü Deniz': (31.72, 35.60),
    'Mısır/Şarm El-Şeyh': (27.92, 34.33),
    'Mısır/Dahab': (28.50, 34.51),
    'Fas/Şefşaven': (35.17, -5.26),
    'Fas/Essaouira': (31.51, -9.76),
    'Tunus/Sidi Bu Said': (36.87, 10.34),
    'Tunus/Hammamet': (36.40, 10.61),
    'Tunus/Cerbe': (33.81, 10.88),
    'Kenya/Maasai Mara': (-1.50, 35.15),
    'Kenya/Diani': (-4.32, 39.57),
    'Tanzanya/Serengeti': (-2.33, 34.83),
    'Tanzanya/Kilimanjaro': (-3.07, 37.35),
    'Güney Afrika/Stellenbosch': (-33.93, 18.86),
    'Güney Afrika/Kruger': (-24.90, 31.50),
    'Kanada/Niagara': (43.09, -79.08),
    'Meksika/Tulum': (20.21, -87.46),
    'Meksika/Playa del Carmen': (20.63, -87.08),
    'Küba/Varadero': (23.14, -81.28),
    'Küba/Trinidad': (21.80, -79.98),
    'Kosta Rika/Arenal': (10.46, -84.70),
    'Kosta Rika/Manuel Antonio': (9.39, -84.14),
    'Kolombiya/Salento': (4.64, -75.57),
    'Peru/Machu Picchu': (-13.16, -72.54),
    'Peru/Huacachina': (-14.09, -75.76),
    'Şili/Patagonya': (-51.00, -73.00),
    'Şili/Atacama': (-23.00, -68.20),
    'Şili/Paskalya Adası': (-27.12, -109.35),
    'Yeni Zelanda/Milford Sound': (-44.67, 167.93),
    'Andorra/Ordino': (42.56, 1.53),
    'Letonya/Jūrmala': (56.97, 23.77),
    'Letonya/Cēsis': (57.31, 25.27),
    'Lüksemburg/Vianden': (49.93, 6.21),
    'Moldova/Orhei': (47.38, 28.82),
    'Monako/Monte Carlo': (43.74, 7.43),
    'Kuzey Makedonya/Ohrid': (41.12, 20.80),
    'Slovakya/Poprad': (49.06, 20.30),
    'Slovenya/Bled': (46.37, 14.11),
    'Slovenya/Piran': (45.53, 13.57),
    'Kosova/Peja': (42.66, 20.29),
    'Bahreyn/Muharrak': (26.26, 50.61),
    'Bangladeş/Cox Bazar': (21.45, 91.98),
    'Ermenistan/Dilican': (40.74, 44.86),
    'Kırgızistan/Issık Göl': (42.65, 77.10),
    'Laos/Vang Vieng': (18.92, 102.45),
    'Lübnan/Baalbek': (34.01, 36.21),
    'Lübnan/Byblos': (34.12, 35.65),
    'Maldivler/Maafushi': (3.94, 73.49),
    'Moğolistan/Karakurum': (47.20, 102.82),
    'Myanmar/Bagan': (21.17, 94.86),
    'Suriye/Palmira': (34.56, 38.28),
    'Türkmenistan/Merv': (37.66, 62.19),
    'Yemen/Sokotra': (12.50, 53.90),
    'Yeşil Burun/Sal': (16.73, -22.93),
    'Cibuti/Tacura': (11.79, 42.88),
    'Etiyopya/Lalibela': (12.03, 39.04),
    'Gambiya/Serekunda': (13.44, -16.68),
    'Lesotho/Thaba-Bosiu': (-29.35, 27.67),
    'Libya/Leptis Magna': (32.64, 14.29),
    'Madagaskar/Nosy Be': (-13.33, 48.26),
    'Moritanya/Şinguetti': (20.46, -12.36),
    'Mauritius/Grand Baie': (-20.01, 57.58),
    'Mozambik/Tofo': (-23.85, 35.54),
    'Namibya/Sossusvlei': (-24.73, 15.35),
    'Ruanda/Musanze': (-1.50, 29.63),
    'Senegal/Saint-Louis': (16.03, -16.49),
    'Senegal/Saly': (14.45, -17.01),
    'Seyşeller/Praslin': (-4.33, 55.74),
    'Seyşeller/La Digue': (-4.36, 55.84),
    'Somali/Hargeisa': (9.56, 44.06),
    'Sudan/Meroe': (16.94, 33.75),
    'Antigua ve Barbuda/Saint John': (17.12, -61.84),
    'Barbados/Holetown': (13.19, -59.64),
    'Belize/San Pedro': (17.92, -87.96),
    'Belize/Placencia': (16.52, -88.37),
    'Dominik Cumhuriyeti/Punta Cana': (18.58, -68.40),
    'Ekvador/Galápagos': (-0.75, -90.30),
    'El Salvador/El Tunco': (13.49, -89.38),
    'Grenada/St. George': (12.05, -61.75),
    'Guatemala/Antigua': (14.56, -90.73),
    'Guyana/Kaieteur': (5.17, -59.48),
    'Honduras/Copán': (14.84, -89.14),
    'Jamaika/Negril': (18.27, -78.35),
    'Trinidad ve Tobago/Tobago': (11.25, -60.68),
    'Uruguay/Colonia': (-34.46, -57.84),
    'Venezuela/Angel Şelalesi': (5.97, -62.54),
    'Saint Lucia/Soufrière': (13.86, -61.06),
    'Saint Vincent ve Grenadinler/Bequia': (13.01, -61.24),
    'Fiji/Denarau': (-17.77, 177.38),
    'Tonga/Nukuʻalofa': (-21.14, -175.20),
    'Vanuatu/Espiritu Santo': (-15.30, 166.90),
    'Kiribati/Kiritimati': (1.87, -157.40),
    'Nauru/Yaren': (-0.55, 166.92),
    'Palau/Rock Islands': (7.16, 134.38),
}

# region_paint.dart içindeki foldPlace ile aynı olmalı.
FOLD = {
    'a': 'áàâäãåāăą', 'c': 'çćč', 'd': 'ďđ', 'e': 'éèêëēęěə', 'g': 'ğ', 'i': 'ıíìîïī', 'l': 'łľ', 'n': 'ñńňņ',
    'o': 'öóòôõøōőơ', 'r': 'řŕ', 's': 'şśšșß', 't': 'ťţț', 'u': 'üúùûūůűư', 'y': 'ýÿ', 'z': 'źżž',
}
FOLD_TABLE = str.maketrans({x: k for k, v in FOLD.items() for x in v})


def fold(s):
    s = s.replace('İ', 'i').replace('I', 'i').lower().translate(FOLD_TABLE)
    return re.sub(r"[\s\-.'’]", '', s)


def km2(g):
    return g.area * 12364 * math.cos(math.radians(g.representative_point().y))


def main(admin_path, places_path):
    names_src = (APP / 'lib/names_en.dart').read_text()
    def pairs(src):
        return dict((a.replace("\\'", "'"), b.replace("\\'", "'"))
                    for a, b in re.findall(r"'((?:[^'\\]|\\.)*)':\s*'((?:[^'\\]|\\.)*)'", src))

    country_src, city_src = names_src.split('_cityEn = {', 1)
    en, city_en = pairs(country_src), pairs(city_src)
    countries = [
        (n, float(la), float(lo), [c.replace("\\'", "'") for c in re.findall(r"'((?:[^'\\]|\\.)*)'", cs)])
        for n, la, lo, cs in re.findall(r"Country\('([^']+)', ([-\d.]+), ([-\d.]+), \[(.*?)\]\)",
                                        (APP / 'lib/explore.dart').read_text())
    ]
    a3 = {}  # İngilizce ad -> Natural Earth ülke kodu
    units = collections.defaultdict(list)
    for f in json.load(open(admin_path))['features']:
        g = shapely.make_valid(shape(f['geometry']))
        p = f['properties']
        a3.setdefault(p['admin'], p['adm0_a3'])
        units[p['adm0_a3']].append((p['region'], g))
    places = collections.defaultdict(list)
    for f in json.load(open(places_path))['features']:
        p = f['properties']
        a3.setdefault(p['ADM0NAME'], p['ADM0_A3'])
        places[p['ADM0_A3']].append((p['POP_MAX'] or 0, f['geometry']['coordinates'], p))

    out, missing_c, missing_p = {}, [], []
    for name, clat, clon, cities in countries:
        ne = en.get(name, name)
        code = COUNTRY.get(name, a3.get(ne))
        if code not in units:
            near = min((g.distance(Point(clon, clat)), k) for k, v in units.items() for _, g in v)
            missing_c.append((name, ne, near))
            continue
        us = [u for k in [code, *EXTRA.get(name, [])] for u in units[k]]
        if len(us) > MANY and sum(1 for r, _ in us if r) > 0.95 * len(us):
            by = collections.defaultdict(list)
            for r, g in us:
                by[r].append(g)
            geoms = [unary_union(gs) for r, gs in by.items() if r]
        else:
            geoms = [g for _, g in us]
        total = sum(km2(g) for g in geoms)
        limit = 0 if name in KEEP else min(SMALL_KM2, total / 6)
        while len(geoms) > 1:
            geoms.sort(key=km2)
            hit = None
            for i, g in enumerate(geoms):
                if km2(g) >= limit:
                    break
                near = g.buffer(0.02)
                best = max(((near.intersection(h).area, j) for j, h in enumerate(geoms)
                            if j != i and h.intersects(near)), default=None)
                if best:  # komşusu olmayan ada kendi başına kalır
                    hit = (i, best[1])
                    break
            if not hit:
                break
            i, j = hit
            geoms[j] = geoms[i].union(geoms[j]).buffer(0.003).buffer(-0.003)
            del geoms[i]
        # büyükten küçüğe: noktayı ararken sıra önemli değil, çıktı kararlı olsun
        geoms.sort(key=lambda g: (-g.area, g.bounds))

        def region_of(lat, lon):
            d = [(g.distance(Point(lon, lat)), i) for i, g in enumerate(geoms)]
            best = min(d)
            return best[1] if best[0] < 0.6 else None

        found = {}
        for pop, (lon, lat), p in sorted(places[code], key=lambda x: x[0]):
            r = region_of(lat, lon)
            if r is None:
                continue
            for k in ('NAMEALT', 'NAMEASCII', 'NAME', 'NAME_EN', 'NAME_TR'):
                for part in (p.get(k) or '').split('|'):
                    if part:
                        found[fold(part)] = r
        for c in cities:
            if f'{name}/{c}' in PLACES:
                found[fold(c)] = region_of(*PLACES[f'{name}/{c}'])
            r = found.get(fold(c), found.get(fold(city_en.get(c, c))))
            if r is None:
                missing_p.append(f'{name}/{c}')
                continue
            found[fold(c)] = r
            found[fold(city_en.get(c, c))] = r
        out[name] = {'r': [encode(g) for g in geoms], 'c': dict(sorted(found.items()))}

    dst = APP / 'assets/data/regions.json'
    dst.write_text(json.dumps(out, ensure_ascii=False, separators=(',', ':')))
    print(len(out), 'ülke', sum(len(v['r']) for v in out.values()), 'bölge',
          sum(len(v['c']) for v in out.values()), 'şehir adı', dst.stat().st_size // 1024, 'KB')
    print('ülke yok:', missing_c)
    print('şehir yok:', missing_p)


def encode(g):
    """Her halka: ilk nokta, sonra farklar; [enlem, boylam, ...] STEP biriminde."""
    s = g.simplify(SIMPLIFY)
    polys = [p for p in (s.geoms if hasattr(s, 'geoms') else [s]) if p.geom_type == 'Polygon']
    polys.sort(key=lambda p: -p.area)
    rings = []
    for i, p in enumerate(polys):
        if i and p.area < 0.01:
            continue
        pts = []
        for x, y in p.exterior.coords:
            q = (round(y / STEP), round(x / STEP))
            if not pts or pts[-1] != q:
                pts.append(q)
        if len(pts) < 4:
            if i:
                continue
            pts = [(round(y / STEP), round(x / STEP)) for x, y in g.convex_hull.buffer(0.01).simplify(0.002).exterior.coords]
        flat, py, px = [], 0, 0
        for y, x in pts:
            flat += [y - py, x - px]
            py, px = y, x
        rings.append(flat)
    return rings


if __name__ == '__main__':
    main(*sys.argv[1:3])
