# Reel «Que no se te escape» (cuenta atrás de cierres de inscripción). Datos: site/data.js del 01/12/2026.
OUT = 'banderin-reel-que-no-se-te-escape.mp4'; TEMPO = 1.1; LEAD = 0.35
KEYS = ['noventa', 'cinco', 'setenta', 'tres', 'cerrado.', 'avisamos', 'banderín', 'gratis,', 'tarde.']
_ph = ["Tic,", "tac,", "tic,", "tac…", "En los próximos|siete días|se cierran|las inscripciones|de noventa y cinco|torneos de golf.", "Solo hasta|el viernes,|setenta y tres.",
 "Y luego|pasa lo|de siempre…", "El domingo|alguien del grupo|pregunta si|te apuntaste|al torneo|de al lado|de casa.", "Cerrado.",
 "En Banderín|te avisamos|antes de|que cierre.", "Gratis,|en banderin.es", "Etiqueta|a quien siempre|se entera tarde."]
TOKENS = []
for i, p in enumerate(_ph):
    for w in p.split('|'): TOKENS.append((w, len(w) + 1, i))
MAXW = 3; TAIL = 1.8
G = 'gold'
SRC = 'Datos de banderin.es a 1/12/2026 · fuentes: golfdirecto.com y federaciones'
def SCENES(ph, DUR):
    return [
     dict(type='clock', t0=0, t1=ph[4][0], y=700, eyebrow='Cierre de inscripción', hits=[ph[i][0] for i in range(4)], **{'from': 259199}),
     dict(type='counter', t0=ph[4][0], t1=ph[5][0], y=470, to=95, dur=1.8, eyebrow='En los próximos 7 días', label='inscripciones de torneos <span class="gold">se cierran.</span>', src=SRC, flash=True),
     dict(type='bars', t0=ph[5][0], t1=ph[6][0], y=420, eyebrow='Solo hasta el viernes: 73', title='Cierran…', items=[['Martes 1', 12], ['Miércoles 2', 19], ['Jueves 3', 18], ['Viernes 4', 24]], src=SRC),
     dict(type='text', t0=ph[6][0], t1=ph[7][0], y=760, size=128, stag=.12, words=[['Y'], ['luego'], ['pasa'], '/', ['lo'], ['de'], ['siempre…', G]]),
     dict(type='text', t0=ph[7][0], t1=ph[8][0], y=640, size=104, stag=.1, eyebrow='Domingo · grupo del golf', words=[['«¿Te'], ['apuntaste'], '/', ['al'], ['torneo'], ['de'], '/', ['al'], ['lado'], ['de'], ['casa?»', G]]),
     dict(type='text', t0=ph[8][0], t1=ph[9][0], y=560, size=104, align='center', words=[['El'], ['torneo'], ['de'], '/', ['al'], ['lado'], ['de'], ['casa']], stamp='CERRADO', stampAt=.08, stampY=960, flash=True),
     dict(type='notifs', t0=ph[9][0], t1=ph[10][0], y=600, items=[['ahora', 'Cierra mañana', 'La inscripción de un torneo que sigues.'], ['hace 3 días', 'Abre hoy la inscripción', 'Un torneo que sigues ya admite inscritos.']]),
     dict(type='end', t0=ph[10][0], t1=DUR + 1, html='Que no se te <span class="gold it">escape.</span>')]
