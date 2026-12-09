OUT = 'banderin-reel-antes-y-ahora.mp4'; NOVO = True; DUR = 21.0; G = 'gold'
TABS = [['Federación · Competiciones','web','…/competiciones'],['Calendario_2026.pdf','pdf','…/docs/calendario_2026.pdf'],['Club de golf · Torneos','club','…/torneos'],
 ['Federación territorial','web','…/calendario-oficial'],['Circular_12_2026.pdf','pdf','…/circulares/12-2026.pdf'],['Inscripciones','load','…/inscripciones'],
 ['Calendario oficial','web','…/calendario'],['Página no encontrada','404','…/torneos-2026'],['Torneos_diciembre.pdf','pdf','…/torneos_diciembre.pdf'],
 ['Club · Competiciones','club','…/competiciones'],['Pruebas y ranking','web','…/pruebas'],['Normativa_2026.pdf','pdf','…/normativa_2026.pdf'],
 ['Cargando…','load','…'],['Circuito sénior','web','…/circuito-senior'],['Anexo_calendario.pdf','pdf','…/anexo.pdf'],['Club · Agenda','club','…/agenda'],['Federación · Avisos','web','…/avisos']]
SPAWN = [.12, 1.05, 1.7, 2.25, 2.7, 3.05, 3.35, 3.6, 3.82, 4.02, 4.2, 4.36, 4.5, 4.63, 4.75, 4.86, 4.96]
def SCENES(ph, DUR):
    return [
     dict(type='text', t0=0, t1=2.3, y=640, size=150, stag=.1, eyebrow='Sábado, 8:00', words=[['Buscar'], ['torneo'], '/', ['de'], ['golf'], ['en'], '/', ['España…', G]], flash=True),
     dict(type='tabs', t0=2.3, t1=9.2, y=420, tabs=TABS, spawn=SPAWN, tapNew=True, shake=1.3,
          lines=[[.3, 'Web a web.'], [1.7, 'Web a web. <span class="gold">PDF a PDF.</span>'], [5.2, '17 fuentes distintas. <span class="gold">Y aún te falta una.</span>']]),
     dict(type='text', t0=9.2, t1=10.6, y=780, size=230, align='center', stag=.12, words=[['O'], ['así.', G]], flash=True),
     dict(type='phone', t0=10.6, t1=16.0, ps=.9, y=400, numY=140, src='/#lista', num='1', lab='búsqueda. Todos los torneos de España',
          taps=[[1.1, '[data-locate]']], zoom=[[1.9, 1.25, 600, 1350]], scroll=520, scrollAt=2.2),
     dict(type='text', t0=16.0, t1=18.2, y=600, size=140, stag=.1, words=[['Actualizado'], '/', ['cada', G], ['mañana.', G], '/', ['Y'], ['gratis.']], flash=True),
     dict(type='end', t0=18.2, t1=DUR + 1, html='Menos tiempo buscando. <span class="gold it">Más tiempo jugando.</span>')]
