"""Tarjetas de los campos de golf de España (par y hándicap de cada hoyo) → site/data/tarjetas.json

Fuente: OpenStreetMap (licencia ODbL: hay que citar «© colaboradores de OpenStreetMap» donde se muestre).
Se leen los hoyos (golf=hole con ref, par y handicap) y los campos (leisure=golf_course) por cuadrículas,
se asigna cada hoyo a su campo y se agrupan por recorrido (clubes de 27 o 36 hoyos tienen varios).
Solo entra una tarjeta si tiene los 9 o 18 hoyos con par válido. Si además tiene el hándicap de todos
los hoyos sin repetir, va completa; si no, sale con si = null y la web pide completarlo.

Las tarjetas que proponen los jugadores (tabla social_tarjetas en Supabase) se suman con
pipeline/tarjetas_jugadores.py; aquí solo OpenStreetMap.

Uso: python3 pipeline/tarjetas.py   (tarda unos minutos; respeta pausas entre consultas)
"""
import json, math, os, re, sys, time, unicodedata, urllib.parse, urllib.request

D = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(D, '..', 'site', 'data', 'tarjetas.json')
UA = 'BanderinBot/1.0 (+https://banderin.es)'
MIRRORS = ['https://maps.mail.ru/osm/tools/overpass/api/interpreter', 'https://overpass-api.de/api/interpreter',
           'https://overpass.kumi.systems/api/interpreter']
# Península y Baleares en cuadrículas de 2°, más Canarias, Ceuta y Melilla
TILES = [(la, lo, la + 2, lo + 2) for la in range(36, 44, 2) for lo in range(-10, 5, 2)] + [(27.5, -18.3, 29.5, -13.3), (35.2, -5.5, 36.0, -2.8)]


def overpass(q):
    for k in range(6):
        u = MIRRORS[k % len(MIRRORS)]
        try:
            req = urllib.request.Request(u, data=urllib.parse.urlencode({'data': q}).encode(), headers={'User-Agent': UA})
            with urllib.request.urlopen(req, timeout=90) as r:
                b = r.read()
            if b[:1] == b'{':
                return json.loads(b)['elements']
        except Exception as e:
            print('  reintento', u.split('/')[2], type(e).__name__, file=sys.stderr)
        time.sleep(5 + 5 * k)
    raise RuntimeError('Overpass no responde')


def norm(s):
    s = unicodedata.normalize('NFD', (s or '').lower())
    s = ''.join(c for c in s if unicodedata.category(c) != 'Mn')
    s = re.sub(r'\b(real|club|de|del|la|las|el|los|golf|campo|c\.?g\.?|r\.?c\.?g\.?|y|and|course|country)\b', ' ', s)
    return ' '.join(re.sub(r'[^a-z0-9 ]', ' ', s).split())


def km(a, b, c, d):
    return math.hypot((a - c) * 111, (b - d) * 111 * math.cos(math.radians(a)))


def clubes():
    s = open(os.path.join(D, '..', 'site', 'clubes.js'), encoding='utf-8').read()
    return json.loads(s[s.index('['):s.rindex(']') + 1])


def main():
    holes, courses = {}, {}
    if '--sin-osm' in sys.argv:  # solo vuelve a mezclar las tarjetas a mano con las de OSM ya guardadas
        out = [o for o in json.load(open(OUT, encoding='utf-8'))['campos'] if o.get('src') == 'osm']
        return guardar(out)
    for t in TILES:
        bb = f'({t[0]},{t[1]},{t[2]},{t[3]})'
        q = f'[out:json][timeout:80];(way["golf"="hole"]{bb};);out tags center;(way["leisure"="golf_course"]{bb};relation["leisure"="golf_course"]{bb};);out tags bb;'
        cache = os.path.join(os.environ.get('TMPDIR', '/tmp'), 'tarjetas_%s_%s_%s_%s.json' % t)
        if os.path.exists(cache) and time.time() - os.path.getmtime(cache) < 86400: els = json.load(open(cache))
        else: els = overpass(q); json.dump(els, open(cache, 'w'))
        for e in els:
            tg = e.get('tags', {})
            if tg.get('golf') == 'hole' and 'center' in e:
                holes[e['id']] = (e['center']['lat'], e['center']['lon'], tg)
            elif tg.get('leisure') == 'golf_course' and 'bounds' in e:
                courses[(e['type'], e['id'])] = (e['bounds'], tg, e.get('center'))
        print(t, 'hoyos', len(holes), 'campos', len(courses), file=sys.stderr)
        time.sleep(2)

    # cada hoyo, al campo más pequeño que lo contiene
    def area(b): return (b['maxlat'] - b['minlat']) * (b['maxlon'] - b['minlon'])
    cl = sorted(courses.items(), key=lambda kv: area(kv[1][0]))
    by = {}
    for hid, (la, lo, tg) in holes.items():
        for key, (b, ctg, cen) in cl:
            if b['minlat'] - .002 <= la <= b['maxlat'] + .002 and b['minlon'] - .002 <= lo <= b['maxlon'] + .002:
                by.setdefault(key, []).append((la, lo, tg)); break

    CL = clubes()
    out = []
    for key, hs in by.items():
        b, ctg, cen = courses[key]
        cname = ctg.get('name') or ''
        # recorridos: por el nombre del hoyo sin el número («Duchess 3» → «Duchess»); sin nombre, uno solo
        grp = {}
        for la, lo, tg in hs:
            m = re.match(r'^\s*(.*?)[\s\-#·]*(\d{1,2})\s*$', tg.get('name', '') or '')
            pref = re.sub(r'[\s\-#·]*(hoyo|hole|forat|zuloa)$', '', m.group(1).strip(), flags=re.I).strip() if m else ''
            pref = (pref if m and m.group(1).strip() else '')
            grp.setdefault(pref, []).append(tg)
        for pref, tgs in grp.items():
            recn = None if not pref or norm(pref) in norm(cname) else pref
            byref = {}
            for tg in tgs:
                try: r = int(re.sub(r'\D', '', tg.get('ref', '')) or 0)
                except ValueError: r = 0
                if 1 <= r <= 18: byref.setdefault(r, []).append(tg)
            if any(len(v) > 1 for v in byref.values()):
                continue  # varios recorridos mezclados sin nombre: no se puede saber cuál es cuál
            n = 18 if all(r in byref for r in range(1, 19)) else 9 if all(r in byref for r in range(1, 10)) and len(byref) == 9 else 0
            if not n: continue
            par, si = [], []
            for r in range(1, n + 1):
                tg = byref[r][0]
                try: p = int(tg.get('par', ''))
                except ValueError: p = 0
                try: s = int(tg.get('handicap', ''))
                except ValueError: s = 0
                par.append(p); si.append(s)
            if not all(3 <= p <= 6 for p in par): continue
            if not all(p == 3 for p in par) and not (n == 18 and 66 <= sum(par) <= 76 or n == 9 and 30 <= sum(par) <= 38): continue  # par raro: datos a medias
            if not (sorted(si) == list(range(1, n + 1)) or (n == 9 and len(set(si)) == 9 and all(1 <= s <= 18 for s in si))): si = None
            la, lo = (cen['lat'], cen['lon']) if cen else ((b['minlat'] + b['maxlat']) / 2, (b['minlon'] + b['maxlon']) / 2)
            # club de Banderín: por nombre a menos de 30 km (las coordenadas de los clubes son del pueblo) o el más cercano a menos de 4 km
            best, bs, near, dn = None, 0, None, 99
            a_ = set(norm(cname).split())
            for c in CL:
                d = km(la, lo, c[3], c[4])
                if d < dn: near, dn = c, d
                if d > 30: continue
                z = set(norm(c[0]).split())
                sc = len(a_ & z) / max(1, len(a_ | z)) if a_ and z else 0
                if sc > bs: best, bs = c, sc
            if bs < .5: best = None  # sin un nombre claramente parecido no se asigna club (evita confundir campos vecinos)
            if not best and not (cname and dn < 8): continue  # fuera de España (las fronteras quedan a más distancia)
            nombre = cname or best[0]
            prov = (best or near)[2]
            out.append(dict(id=f'osm{key[0][0]}{key[1]}' + (('-' + (norm(pref).replace(' ', '') or 'r')) if pref else ''),
                            club=best[0] if best else None, prov=prov, n=nombre, rec=recn,
                            lat=round(la, 4), lon=round(lo, 4), hoyos=n, par=par, si=si, src='osm'))
    guardar(out)


def guardar(out):
    # Tarjetas sacadas a mano de la web de cada club (con slope y VC de las barras): mandan sobre OpenStreetMap
    man_p = os.path.join(D, 'datos', 'tarjetas_club.json')
    man = json.load(open(man_p, encoding='utf-8')) if os.path.exists(man_p) else []
    def same(a, b):
        x, y = set(norm(a).split()), set(norm(b).split())
        return bool(x and y) and len(x & y) / len(x | y) >= .6
    for m in man:
        m = dict(m, src='club', hoyos=len(m['par']))
        assert len(m['par']) in (9, 18) and len(m['si']) == len(m['par']) and len(set(m['si'])) == len(m['si']) and all(1 <= v <= 18 for v in m['si']), m['id']
        out = [o for o in out if not ((o['club'] and o['club'] == m.get('club')) or same(o['n'], m['n'])) or (o.get('rec') and m.get('rec') and norm(o['rec']) != norm(m['rec']))]
        out = [o for o in out if o.get('src') == 'club' or not any(q in norm(o['n']) for q in m.get('quita', []))]
        out.append(m)
    out.sort(key=lambda x: (x['prov'] or 'zz', x['n'], x['rec'] or ''))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump({'fuente': '© colaboradores de OpenStreetMap (ODbL)', 'actualizado': time.strftime('%Y-%m-%d'), 'campos': out},
              open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    comp = sum(1 for x in out if x['si'])
    print(f'{len(out)} tarjetas ({comp} completas con hándicap por hoyo, {len(out) - comp} solo con el par) → {OUT}', file=sys.stderr)


if __name__ == '__main__':
    main()
