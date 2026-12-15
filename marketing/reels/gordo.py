# Reel «El Gordo del golf» (sorteo de Navidad, motor loteria). Datos: site/data.js del 15/12/2026, torneos del sábado 19 al jueves 24/12.
OUT = 'banderin-reel-gordo-del-golf.mp4'; TEMPO = 1.1; LEAD = 0.35
KEYS = ['gordo', 'seguro', 'ciento', 'sesenta', 'nueve', 'ochenta', 'dos', 'cincuenta', 'ocho', 'pavo', 'gallina', 'botellas', 'banderines']
_ph = ["Este año,|el Gordo|te toca seguro.", "Del sábado 19|a Nochebuena|hay ciento|sesenta y nueve|torneos de golf.",
 "Primer premio:|el sábado 19.", "Ochenta|y dos torneos.", "Segundo premio:|el domingo.", "Cincuenta.",
 "Cincuenta y ocho|llevan la Navidad|en el nombre.", "Hay uno que|se llama|El Pavo.", "Y otro,|La Gallina.", "El mismo día.",
 "Y en Nochebuena,|el Torneo|de las Botellas.", "¿Cuál te ha tocado?", "Búscalo gratis|en banderin.es.", "Y comenta|qué día juegas."]
TOKENS = []
for i, p in enumerate(_ph):
    for w in p.split('|'):
        for x in w.split(' '): TOKENS.append((x, len(x) + 1, i))
MAXW = 3; TAIL = 1.8
SEGMAP = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 14]
G = 'gold'
EB = 'Sorteo de Navidad del golf · 19-24 dic'
SRC = 'Datos de banderin.es a 15/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones'
def SCENES(ph, DUR):
    def ball(i, j, num, label, prize=None, sub=None, at=.25, subAt=None, flash=False):
        t0 = ph[i][0]; t1 = ph[j][0] if j < len(ph) else DUR
        return dict(type='ball', t0=t0, t1=t1, y=250, eyebrow=EB, prize=prize, num=num, label=label, sub=sub, at=at,
                    subAt=subAt if subAt is not None else 1.4, src=SRC, flash=flash, hits=[round(t0 + at + .6, 2)])
    return [
     dict(type='text', t0=0, t1=ph[1][0], y=560, size=150, stag=.1, eyebrow='Sorteo extraordinario de Navidad',
          words=[['Este'], ['año,'], '/', ['el'], ['Gordo', G], '/', ['te'], ['toca'], ['seguro.', G]]),
     ball(1, 2, 169, 'torneos de golf', sub='del sábado 19 a Nochebuena', at=round(ph[1][1] - ph[1][0] - 2.2, 2), subAt=.4, flash=True),
     dict(ball(2, 4, 82, 'torneos el sábado 19', prize='PRIMER PREMIO', at=round(ph[3][0] - ph[2][0] - .25, 2)), labelAt=.45),
     dict(ball(4, 6, 50, 'el domingo 20', prize='SEGUNDO PREMIO', at=round(ph[5][0] - ph[4][0] - .25, 2)), labelAt=.6),
     ball(6, 7, 58, 'llevan la Navidad en el nombre', prize='Y ADEMÁS', at=.2, sub='Navidad, Nadal o Christmas', subAt=1.3),
     dict(type='cards', t0=ph[7][0], t1=ph[10][0], y=420, eyebrow=EB, title='Hay de todo', zoom=1.35, gap=round(ph[8][0] - ph[7][0] - .2, 2),
          rows=[dict(m='DIC', dd='19', n='Torneo el Pavo', sub='Navidad en parejas · C. Valenciana'),
                dict(m='DIC', dd='19', n='Torneo la Gallina', sub='Navidad en parejas · C. Valenciana')],
          stamp='EL MISMO DÍA', stampAt=round(ph[9][0] - ph[7][0], 2), stampY=1180, src=SRC),
     dict(type='cards', t0=ph[10][0], t1=ph[11][0], y=520, eyebrow='Jueves 24 · Nochebuena', title='Y para rematar', zoom=1.35, src=SRC,
          rows=[dict(m='DIC', dd='24', n='Torneo de las Botellas', sub='Nochebuena · C. Valenciana')]),
     dict(type='end', t0=ph[11][0], t1=DUR + 1, html='¿Cuál te ha tocado?<br><span class="gold it">Comenta qué día juegas.</span>')]
