# Reel «¿Cuántos puedes jugar tú este finde?» con tres perfiles (motor embudo). Datos: site/data.js del 16/12/2026,
# torneos del sábado 19 y domingo 20/12 (138 en España). Encaje con la misma regla que «Encajan conmigo» de la web (categoría y edad; sexo).
OUT = 'banderin-reel-cuantos-finde-19.mp4'; TEMPO = 1.1; LEAD = 0.35
KEYS = ['ciento', 'treinta', 'ocho', 'quince', 'once', 'diez', 'seis', 'cinco', 'banderin']
_ph = ["¿Cuántos torneos|de golf|puedes jugar tú|este finde?", "En toda España|hay ciento|treinta y ocho.",
 "Tienes sesenta|y ocho años|y vives en Madrid…", "quince.", "Fuera|los juveniles…", "once.",
 "Treinta y cinco|años,|en Málaga…", "diez.", "Ni juveniles|ni sénior…", "seis.",
 "Juegas|en Murcia…", "seis.", "Fuera|el juvenil…", "cinco.",
 "¿Y tú?|Haz tu filtro|gratis en|banderin.es", "Y comenta|cuántos|te salen."]
TOKENS = []
for i, p in enumerate(_ph):
    for w in p.split('|'): TOKENS.append((w, len(w) + 1, i))
MAXW = 3; TAIL = 1.8
G = 'gold'
EB = 'Este finde · 19 y 20 de diciembre'
SRC = 'Datos de banderin.es a 16/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones'
P1 = ['Madrid', '68 años']; P2 = ['Málaga', '35 años']; P3 = ['Murcia', 'Jugadora']
def SCENES(ph, DUR):
    def f(i, chips, n0, to, eb, sub=None, flash=False):
        return dict(type='filter', t0=ph[i][0], t1=ph[i + 2][0] if i + 2 < len(ph) else DUR, y=400, eyebrow=eb, chips=chips, n0=n0, to=to,
            at=round(ph[i + 1][0] - ph[i][0] - .1, 2), dur=.6, label='torneos para ti', sub=sub,
            subAt=round(ph[i + 1][0] - ph[i][0] + .7, 2), src=SRC, flash=flash)
    return [
     dict(type='text', t0=0, t1=ph[1][0], y=560, size=132, stag=.1, eyebrow=EB, words=[['¿Cuántos'], ['puedes'], '/', ['jugar'], ['tú', G], ['este'], ['finde?', G]]),
     dict(type='filter', t0=ph[1][0], t1=ph[2][0], y=400, eyebrow=EB, chips=['España'], n0=0, to=138, at=.35, dur=1.3, label='torneos de golf', src=SRC, flash=True),
     f(2, P1, 138, 15, 'Perfil 1 · sénior de Madrid', flash=True),
     f(4, P1 + ['Sin juveniles'], 15, 11, 'Perfil 1 · sénior de Madrid', 'Once para elegir.'),
     f(6, P2, 138, 10, 'Perfil 2 · 35 años, Málaga', flash=True),
     f(8, P2 + ['Ni juveniles ni sénior'], 10, 6, 'Perfil 2 · 35 años, Málaga', 'Seis.'),
     f(10, P3, 138, 6, 'Perfil 3 · jugadora de Murcia', flash=True),
     f(12, P3 + ['Sin juveniles'], 6, 5, 'Perfil 3 · jugadora de Murcia', 'Cinco.'),
     dict(type='end', t0=ph[14][0], t1=DUR + 1, html='Haz tu filtro.<br><span class="gold it">¿Cuántos te salen?</span>')]
SEGMAP = list(range(15)) + [16]
