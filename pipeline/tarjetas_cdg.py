"""Tarjetas de recorrido de CamposDeGolf.es → pipeline/datos/tarjetas_cdg.json

CamposDeGolf.es tiene un servicio público para imprimir la tarjeta de cada recorrido de España (PDF con texto):
par, hándicap de cada hoyo (caballeros y damas) y metros de cada hoyo por barra. Su robots.txt lo permite.
Lo leemos despacio (una petición cada ~1,5 s), con BanderinBot como agente, y guardamos solo los datos.

Uso: python3 pipeline/tarjetas_cdg.py [--desde N]   (reanuda: no vuelve a pedir recorridos ya guardados)
Después: python3 pipeline/tarjetas.py --sin-osm
"""
import json, os, re, subprocess, sys, tempfile, time, urllib.parse, urllib.request

D = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(D, 'datos', 'tarjetas_cdg.json')
URL = 'https://www.camposdegolf.es/imprimir-tarjeta-campo-golf/'
UA = 'BanderinBot/1.0 (+https://banderin.es)'
PAUSA = 1.5
BARRAS = {'NEGRAS': 'Negras', 'BLANCAS': 'Blancas', 'AMARILLAS': 'Amarillas', 'AZULES': 'Azules', 'ROJAS': 'Rojas',
          'NARANJAS': 'Naranjas', 'VERDES': 'Verdes', 'DORADAS': 'Doradas', 'PLATA': 'Plata', 'ROSAS': 'Rosas'}


def pedir(url, data=None, json_=False):
    h = {'User-Agent': UA}
    if json_: h.update({'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json'})
    for k in range(3):
        try:
            req = urllib.request.Request(url, data=urllib.parse.urlencode(data).encode() if data else None, headers=h)
            with urllib.request.urlopen(req, timeout=40) as r:
                b = r.read()
            time.sleep(PAUSA)
            return json.loads(b) if json_ else b
        except Exception as e:
            print('  reintento', type(e).__name__, e, file=sys.stderr); time.sleep(5 * (k + 1))
    return None


def campos():
    html = pedir(URL).decode('utf-8', 'replace')
    i = html.find('<select name="campo"'); j = html.find('</select>', i)
    return [(int(v), n.strip()) for v, n in re.findall(r'<option value="(\d+)"[^>]*>([^<]*)</option>', html[i:j])]


def nums(line):
    return [int(x) for x in re.findall(r'\b\d+\b', line)]


def leer_pdf(pdf):
    with tempfile.NamedTemporaryFile(suffix='.pdf') as f:
        f.write(pdf); f.flush()
        txt = subprocess.run(['pdftotext', '-layout', f.name, '-'], capture_output=True, text=True).stdout
    txt = txt.split('MARCADOR')[0]  # una sola copia de la tarjeta
    barras, pares, sis = [], [], []
    for line in txt.splitlines():
        t = line.strip()
        if not t: continue
        head = t.split()[0].upper()
        v = nums(t)
        if head in BARRAS:
            barras.append((BARRAS[head], v))
        elif head == 'PAR':
            pares.append(v)
        elif head in ('HANDICAP', 'HCP', 'HÁNDICAP'):
            sis.append((len(barras), v))
    if not pares: return None
    p = pares[0]
    if len(p) >= 21:   # 18 hoyos: 9 + ida + 9 + vuelta + total
        par, n = p[0:9] + p[10:19], 18
    elif len(p) >= 9:
        par, n = p[0:9], 9
    else:
        return None
    def hoyos(v):
        return (v[0:9] + v[10:19]) if n == 18 and len(v) >= 19 else v[0:9] if n == 9 and len(v) >= 9 else None
    out = {'par': par, 'barras': []}
    # el primer hándicap va con las barras de arriba (caballeros); el segundo, si lo hay, con las de abajo (damas)
    for k, (cnt, v) in enumerate(sis[:2]):
        s = v[0:9] + v[9:18] if n == 18 and len(v) >= 18 else v[0:9]
        out['si' if k == 0 else 'si_f'] = s
    first_block = sis[0][0] if sis else len(barras)
    for idx, (b, v) in enumerate(barras):
        mh = hoyos(v)
        if not mh: continue
        out['barras'].append({'b': b, 'mh': mh, 'm': sum(mh), 'f': 0 if idx < first_block else 1})
    return out


def valida(t):
    n = len(t['par'])
    if n not in (9, 18) or not all(3 <= p <= 6 for p in t['par']): return 'par raro'
    for k in ('si', 'si_f'):
        s = t.get(k)
        if s is None: continue
        if len(s) != n or len(set(s)) != n or not all(1 <= x <= 18 for x in s):
            t.pop(k)
    if 'si' not in t and 'si_f' in t: t['si'] = t.pop('si_f')
    return None


def main():
    datos = json.load(open(OUT, encoding='utf-8')) if os.path.exists(OUT) else {'fuente': 'CamposDeGolf.es', 'recorridos': {}}
    R = datos['recorridos']
    desde = int(sys.argv[sys.argv.index('--desde') + 1]) if '--desde' in sys.argv else 0
    L = campos()
    print(len(L), 'campos', file=sys.stderr)
    for ci, (cid, cname) in enumerate(L):
        if ci < desde: continue
        recs = pedir(URL + '?' + urllib.parse.urlencode({'action': 'get_recorridos', 'campo': cid}), json_=True) or []
        for r in recs:
            key = f'{cid}-{r["id"]}'
            if key in R: continue
            pdf = pedir(URL, {'campo': cid, 'recorrido': r['id'], 'tarjeta': 'estandar', 'impresora': 'bn', 'imprimir': 'IMPRIMIR TARJETA DE CAMPO'})
            if not pdf or pdf[:4] != b'%PDF':
                R[key] = {'campo': cname, 'rec': r['nombre'], 'error': 'sin pdf'}; continue
            t = leer_pdf(pdf)
            if not t:
                R[key] = {'campo': cname, 'rec': r['nombre'], 'error': 'no se pudo leer'}; continue
            err = valida(t)
            R[key] = dict(campo=cname, rec=r['nombre'], **t) if not err else {'campo': cname, 'rec': r['nombre'], 'error': err}
        if ci % 10 == 0:
            json.dump(datos, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
            ok = sum(1 for v in R.values() if 'par' in v)
            print(f'{ci + 1}/{len(L)} campos · {ok} recorridos', file=sys.stderr)
    datos['actualizado'] = time.strftime('%Y-%m-%d')
    json.dump(datos, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    ok = sum(1 for v in R.values() if 'par' in v)
    print(f'Hecho: {ok} recorridos con tarjeta, {len(R) - ok} con error → {OUT}', file=sys.stderr)


if __name__ == '__main__':
    main()
