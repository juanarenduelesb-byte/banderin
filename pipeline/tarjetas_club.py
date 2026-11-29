"""Tarjetas sacadas a mano (pipeline/datos/tarjetas_club_fuente.py) → pipeline/datos/tarjetas_club.json.
Comprueba par y hándicap de cada hoyo, traduce las barras y separa las de mujeres. Después: python3 pipeline/tarjetas.py"""
import json, sys, re
import os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'datos')); from tarjetas_club_fuente import R
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'datos', 'tarjetas_club.json')
COL = {'black': 'Negras', 'white': 'Blancas', 'yellow': 'Amarillas', 'gold': 'Amarillas', 'blue': 'Azules', 'red': 'Rojas', 'orange': 'Naranjas', 'green': 'Verdes', 'pink': 'Rosas', 'grey': 'Grises'}
def tname(t):
    w = '(W)' in t; base = t.replace('(W)', '').strip()
    nm = COL.get(base.lower(), ('Barras ' + base) if base.isdigit() else base)
    return nm + (' · mujeres' if w else '')
old = [m for m in json.load(open(OUT)) if m['id'] not in {r['id'] for r in R}]
out = []
for r in R:
    par, si = r['par'], r['si']; n = len(par)
    assert n in (9, 18) and len(si) == n and len(set(si)) == n and all(1 <= s <= 18 for s in si) and (n == 9 or sorted(si) == list(range(1, 19))), r['id']
    tees = list(r.get('tees', []))
    # mujeres con VC menor que hombres en la misma barra = datos cruzados: se intercambian
    for i, t in enumerate(tees):
        if '(W)' in t[0]:
            for j, u in enumerate(tees):
                if u[0] == t[0].replace(' (W)', '') and t[3] and u[3] and t[3] < u[3]:
                    tees[i], tees[j] = (t[0],) + u[1:], (u[0],) + t[1:]
    # barras sin (W) que son de mujeres: VC mayor que el de una barra más larga de hombres
    men = []
    for i, t in enumerate(tees):
        if '(W)' in t[0] or not t[3]: continue
        if any(m[2] and t[2] and m[2] > t[2] and m[3] - (m[2] - t[2]) / 400 < t[3] for m in men): tees[i] = (t[0] + ' (W)',) + t[1:]
        else: men.append(t)
    bar = []
    for t in tees:
        if t[1] != sum(par) and n == 18: raise SystemExit(f"{r['id']}: par de barras {t[1]} != {sum(par)}")
        if not (t[3] and t[4]): continue
        b = dict(b=tname(t[0]), sl=t[4], vc=t[3], par=t[1])
        if t[2]: b['m'] = t[2]
        bar.append(b)
    e = {k: r[k] for k in ('id', 'club', 'n', 'prov', 'url') }
    e.update(rec=r.get('rec'), par=par, si=si, barras=bar, quita=r.get('quita', []))
    e['nota'] = (r.get('nota', '') + ' Datos de fuentes públicas; compruébalos con la tarjeta del club.').strip()
    out.append(e)
json.dump(old + out, open(OUT, 'w'), ensure_ascii=False, indent=0)
print(len(old + out), 'tarjetas a mano')
