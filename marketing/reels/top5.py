import sys; sys.path.insert(0, '/home/claude/reels')
OUT = 'banderin-reel-5-cosas.mp4'; TEMPO = 1.15; G = 'gold'
KEYS = ['vídeo', 'nadie', 'mil', 'mapa', 'cerca', 'kilómetros', 'hándicap', 'directo', 'amigos', 'jugando', 'gratis', 'banderin.es', 'torneo.']
_ph = ["Si juegas|al golf|en España,|guarda|este|vídeo.", "Cinco|cosas|de Banderín|que casi|nadie|conoce.", "Cinco:",
 "más de|mil|torneos|amateur,|de federaciones|y clubes,|en un|solo|sitio.", "Cuatro:", "el|mapa.", "Ves|de un|vistazo|dónde|se juega.",
 "Tres:", "tocas|«cerca|de mí»…|y te los|ordena|por|kilómetros.", "Dos:", "pones|tu|hándicap,|y te dice|cuáles|puedes|jugar|de verdad.",
 "Y uno:", "juega|con tus|amigos|con|marcador|en|directo,|y el|hándicap|ya|aplicado.", "Sin|buscar|web|por web.", "Sin|perderte|ni un|torneo.",
 "Porque|el golf|se disfruta|jugando,|no|buscando.", "Banderín.", "Gratis,|en|banderin.es|y en la|App Store."]
TOKENS = []
for i, p in enumerate(_ph):
    for w in p.split("|"): TOKENS.append((w, len(w) + 1, i))
MAXW = 3
J = '/social/#juego/demo'
def SCENES(ph, DUR):
    a = lambda i: ph[i][0]
    global PROGRESS
    PROGRESS = [[a(2), a(4)], [a(4), a(7)], [a(7), a(9)], [a(9), a(11)], [a(11), a(13)]]
    PH = dict(type='phone', ps=.9, y=400, numY=140)
    return [
     dict(type='text', t0=0, t1=a(1), y=520, size=170, stag=.1, eyebrow='Si juegas al golf en España', words=[['Guarda'], '/', ['este', G], ['vídeo.', G]], flash=True),
     dict(type='text', t0=a(1), t1=a(2), y=470, size=150, stag=.1, words=[['5', G], ['cosas'], '/', ['que'], ['casi'], ['nadie', G], '/', ['conoce.']]),
     dict(PH, t0=a(2), t1=a(4), src='/#inicio', num='5', lab='Más de 1.000 torneos, en un solo sitio', zoom=[[.8, 1.4, 531, 1200, 3.6]], scroll=380, scrollAt=3.9),
     dict(PH, t0=a(4), t1=a(7), src='/#inicio', anchor='#map', anchorOff=150, num='4', lab='El mapa: dónde se juega', zoom=[[.6, 1.3, 560, 760, 2.3]], scroll=480, scrollAt=2.3, flash=True),
     dict(PH, t0=a(7), t1=a(9), src='/#lista', num='3', lab='Cerca de mí, por kilómetros', taps=[[.75, '[data-locate]']], zoom=[[1.4, 1.25, 600, 1350]], scroll=520, scrollAt=1.5),
     dict(PH, t0=a(9), t1=a(11), src='/#perfil', num='2', lab='Tu hándicap: lo que puedes jugar', scroll0=260, scroll=1, zoom=[[.9, 1.5, 660, 1168]]),
     dict(PH, t0=a(11), t1=a(13), src=J, demo=True, num='1', lab='Partidas con marcador en directo', taps=[[.9, '[data-d="-1"][data-i="0"]'], [1.3, '[data-d="1"][data-i="1"]'], [1.7, '[data-d="1"][data-i="2"]'], [2.1, '[data-d="1"][data-i="3"]'], [2.9, '[data-bt="tarjeta"]']], scroll=700, scrollAt=.4, zoom=[[3.2, 1.2, 540, 1300]]),
     dict(type='text', t0=a(13), t1=a(14), y=600, size=160, stag=.1, words=[['Sin'], ['buscar'], '/', ['web', G], ['por', G], ['web.', G]], from_='side'),
     dict(type='text', t0=a(14), t1=a(15), y=600, size=160, stag=.1, words=[['Sin'], ['perderte'], '/', ['ni'], ['un'], ['torneo.', G]]),
     dict(type='text', t0=a(15), t1=a(16), y=500, size=150, stag=.12, eyebrow='Lo que nos mueve', words=[['El'], ['golf'], ['se'], ['disfruta'], '/', ['jugando,', G], '/', ['no'], ['buscando.']], flash=True),
     dict(type='end', t0=a(16), t1=DUR + 1, html='Gratis. En la web <span class="gold it">y en la App Store.</span>')]
SEGMAP = [0,1,2,3,4,5,6,7,8,10,11,12,13,14,15,16,18,19]
