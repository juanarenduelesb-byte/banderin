# «El tiempo del golf» · puente de diciembre (sábado 5 a martes 8). Datos: site/data.js del 3/12/2026.
OUT = 'banderin-reel-el-tiempo-puente.mp4'; TEMPO = 1.1; LEAD = 0.35
KEYS = ['puente.', 'ochenta', 'ocho', 'despejado:', 'treinta', 'tres', 'trece,', 'slice.', 'diez.', 'orballo,', 'sofá.', 'falso.', 'banderín']
_ph = ["Buenas noches.", "Vamos con|la previsión|del puente.", "Del sábado|al martes,|ochenta y ocho|torneos", "en toda España.", "Andalucía,|despejado:", "treinta y tres|torneos.",
 "Comunitat|Valenciana,", "trece,|con rachas|de slice.", "Cataluña,|diez.", "Galicia,", "ocho torneos.", "Y orballo,|claro.", "Atención:", "alerta amarilla|por sofá.",
 "«Es puente,|no hay|nada que jugar.»", "Falso.", "Todos los torneos|en banderín|punto es.", "Mándaselo|al que|se va a aburrir|el puente."]
TOKENS = []
for i, p in enumerate(_ph):
    for w in p.split('|'): TOKENS.append((w, len(w) + 1, i))
MAXW = 3; TAIL = 1.6
from mision import POLY, proj
GD = ' · golfdirecto.com'
TICKER = ["Final Circuito Juvenil · Almería", "Torneig de Nadal · Girona" + GD, "Torneo de Navidad 2026 · Huelva", "IV Copa Valmuza · Salamanca" + GD,
          "Copa de Baleares Masculina 2026 · Illes Balears", "Copa Guadalhorce Final · Málaga" + GD, "Final Circuito Senior · Huelva",
          "Torneo de Golf Padres-Hijos 2026 · A Coruña" + GD, "Final Golfos 2026 · Illes Balears" + GD, "Social Nadal 9h · Girona" + GD]
SRC = 'Datos de banderin.es a 3/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones'
REGS = {'and': (-4.8, 37.4), 'val': (-0.6, 39.3), 'cat': (1.6, 41.8), 'gal': (-8.0, 42.8)}
def SCENES(ph, DUR):
    P = [proj(*q) for q in POLY]; R = {k: proj(*v) for k, v in REGS.items()}
    return [
     dict(type='title', t0=0, t1=ph[2][0], poly=P, ticker=TICKER, sub='Puente · del 5 al 8 de diciembre', tickLabel='PUENTE', src=SRC),
     dict(type='total', t0=ph[2][0], t1=ph[4][0], nAt=ph[2][0] + .6, n=88, label='TORNEOS DEL SÁBADO 5 AL MARTES 8'),
     dict(type='reg', t0=ph[4][0], t1=ph[6][0], at=R['and'], icon='☀️', n=33, nAt=ph[5][0], label='Despejado', hits=[ph[5][0]]),
     dict(type='reg', t0=ph[6][0], t1=ph[8][0], at=R['val'], icon='🌬️', n=13, nAt=ph[7][0], label='Rachas de slice', hits=[ph[7][0]]),
     dict(type='reg', t0=ph[8][0], t1=ph[9][0], at=R['cat'], icon='🌤️', n=10, nAt=ph[8][0] + .5, label='Nubes y claros', hits=[ph[8][0] + .5]),
     dict(type='reg', t0=ph[9][0], t1=ph[12][0], at=R['gal'], icon='🌧️', n=8, nAt=ph[10][0], label='Orballo (claro)', rainAt=ph[11][0], hits=[ph[10][0]]),
     dict(type='alert', t0=ph[12][0], t1=ph[16][0], flash=True, qAt=ph[14][0], stampAt=ph[15][0], hits=[ph[15][0] + .05],
          h='⚠ ALERTA AMARILLA', h2='POR<br>SOFÁ', q='«Es puente, no hay nada que jugar»', stamp='FALSO', bg='#F2C14E'),
     dict(type='cta', t0=ph[16][0], t1=DUR + 1, eAt=ph[16][0] + .5, nocap=True, a='Todos los torneos en', s='Mándaselo al que se va a aburrir el puente 👇')]
