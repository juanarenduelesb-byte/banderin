# Reel «¿Cuántos puedes jugar tú?» (embudo de filtros, motor embudo). Datos: site/data.js del 08/12/2026, torneos del sábado 12 y domingo 13/12.
OUT = 'banderin-reel-cuantos-puedes-jugar.mp4'; TEMPO = 1.1; LEAD = 0.35
KEYS = ['ciento', 'cincuenta', 'siete.', 'cinco.', 'cuarenta', 'tres.', 'treinta', 'cuatro.', 'uno.', 'nada.', 'banderin.es']
_ph = ["¿Cuántos torneos|de golf|puedes jugar tú|este finde?", "En toda España|hay ciento|cincuenta y siete.", "Vives en|Andalucía…", "cincuenta|y cinco.",
 "Ya no eres|juvenil,|aunque lo intentes…", "cuarenta|y tres.", "Tu pareja|de fourball|te ha dejado|tirado…", "treinta|y cuatro.",
 "Y el pitch and putt,|este finde no…", "treinta|y uno.", "Treinta y uno.", "Y tú diciendo|que no había nada.", "Haz tu filtro|gratis en|banderin.es", "Y comenta|cuántos|te salen."]
TOKENS = []
for i, p in enumerate(_ph):
    for w in p.split('|'): TOKENS.append((w, len(w) + 1, i))
MAXW = 3; TAIL = 1.8
G = 'gold'
EB = 'Este finde · 12 y 13 de diciembre'
SRC = 'Datos de banderin.es a 8/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones'
CH = ['España', 'Andalucía', 'Sin juveniles', 'Individual', 'Campo largo']
def SCENES(ph, DUR):
    f = lambda i, j, n0, to, sub=None: dict(type='filter', t0=ph[i][0], t1=ph[i + 2][0] if i + 2 < len(ph) else DUR, y=400, eyebrow=EB, chips=CH[:j + 1], n0=n0, to=to,
        at=round(ph[i + 1][0] - ph[i][0] - .1, 2), dur=.6, label='torneos para ti', sub=sub, subAt=round(ph[i + 1][0] - ph[i][0] + .7, 2), src=SRC, flash=False)
    return [
     dict(type='text', t0=0, t1=ph[1][0], y=560, size=132, stag=.1, eyebrow=EB, words=[['¿Cuántos'], ['torneos'], '/', ['puedes'], ['jugar'], ['tú?', G]]),
     dict(type='filter', t0=ph[1][0], t1=ph[2][0], y=400, eyebrow=EB, chips=CH[:1], n0=0, to=157, at=.35, dur=1.3, label='torneos de golf', src=SRC, flash=True),
     f(2, 1, 157, 55),
     f(4, 2, 55, 43, 'Aunque lo intentes.'),
     f(6, 3, 43, 34, 'Tu pareja te ha dejado tirado.'),
     f(8, 4, 34, 31, 'Pitch &amp; putt, este finde no.'),
     dict(type='text', t0=ph[10][0], t1=ph[12][0], y=560, size=124, stag=.1, words=[['31', G], ['torneos.', G], '/', ['Y'], ['tú'], ['diciendo'], '/', ['que'], ['no'], ['había'], ['nada.']], flash=True),
     dict(type='end', t0=ph[12][0], t1=DUR + 1, html='Haz tu filtro.<br><span class="gold it">¿Cuántos te salen?</span>')]
