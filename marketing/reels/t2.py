OUT = 'banderin-tip-2-golpes-de-handicap.mp4'; NOVO = True; DUR = 22.0; G = 'gold'
def SCENES(ph, DUR):
    S = 'color:#C9D6CC;font-weight:500;font-family:inherit'
    return [
     dict(type='text', t0=0, t1=2.8, y=640, size=150, stag=.1, eyebrow='Hándicap 23,8', words=[['¿Y'], ['hoy'], ['solo'], '/', ['me'], ['dan'], ['19', G], ['golpes?', G]], flash=True),
     dict(type='lines', t0=2.8, t1=9.0, lines=[[.1, 420, 60, S, 'Tu hándicap de juego en ese campo:'], [.5, 560, 100, '', '23,8 × <span class="gold">115</span> ÷ 113'], [1.5, 720, 100, '', '+ (<span class="gold">66,3</span> − 72)'],
          [2.7, 900, 170, '', '= 18,5 → <span class="gold">19</span>'], [3.6, 1180, 46, S, 'Ejemplo de la RFEG: barras azules del Centro Nacional de Golf, par 72.']]),
     dict(type='lines', t0=9.0, t1=13.2, lines=[[.1, 470, 120, '', '<span class="gold">115</span> es el slope.'], [.6, 640, 66, S, 'Cuánto más difícil es el campo para un hándicap alto que para uno bajo.'],
          [1.9, 960, 120, '', '<span class="gold">66,3</span> es el valor de campo.'], [2.4, 1230, 66, S, 'Lo que haría un jugador de hándicap 0.']]),
     dict(type='text', t0=13.2, t1=16.0, y=620, size=150, stag=.1, words=[['Mismo'], ['hándicap.'], '/', ['Otro'], ['campo,'], '/', ['otros', G], ['golpes.', G]], flash=True),
     dict(type='text', t0=16.0, t1=18.6, y=680, size=140, stag=.1, words=[['Mira'], ['las'], ['barras'], '/', ['antes'], ['de'], ['salir.', G]]),
     dict(type='end', t0=18.6, t1=DUR + 1, html='Guárdalo para <span class="gold it">tu próxima salida.</span>', foot='')]
