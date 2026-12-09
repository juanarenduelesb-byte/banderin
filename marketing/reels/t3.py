OUT = 'banderin-tip-3-primer-torneo.mp4'; NOVO = True; DUR = 22.0; G = 'gold'
def SCENES(ph, DUR):
    S = 'font-weight:600;font-family:inherit'
    L = lambda n, t: f'<span class="gold" style="font-family:ISerif;font-size:1.5em;margin-right:22px">{n}</span>{t}'
    return [
     dict(type='text', t0=0, t1=2.6, y=700, size=160, stag=.11, eyebrow='Tu primer torneo', words=[['Lo'], ['que'], '/', ['nadie', G], ['te'], ['cuenta.', G]], flash=True),
     dict(type='lines', t0=2.6, t1=14.2, lines=[[.1, 300, 54, S, L(1, 'Licencia federativa en vigor y hándicap.')], [2.2, 540, 54, S, L(2, 'Lee la ficha: abierto o solo socios, límites de hándicap o edad.')],
          [4.4, 780, 54, S, L(3, 'Apúntate pronto: muchas inscripciones cierran días antes.')], [6.6, 1020, 54, S, L(4, 'Llega con tiempo para recoger la tarjeta y calentar.')],
          [8.8, 1260, 54, S, L(5, 'Antes de entregarla, revisa cada hoyo y fírmala.')]]),
     dict(type='text', t0=14.2, t1=18.0, y=560, size=100, stag=.08, eyebrow='Ojo con esto', words=[['Si'], ['apuntas'], ['menos'], ['golpes'], '/', ['de'], ['los'], ['que'], ['hiciste'], '/', ['en'], ['un'], ['hoyo,'], '/', ['te', G], ['descalifican.', G]], flash=True),
     dict(type='end', t0=18.0, t1=DUR + 1, html='Guárdalo para <span class="gold it">tu primer torneo.</span>', foot='')]
