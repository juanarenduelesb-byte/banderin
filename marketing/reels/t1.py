OUT = 'banderin-tip-1-stableford-o-medal.mp4'; NOVO = True; DUR = 21.0; G = 'gold'
def SCENES(ph, DUR):
    S = 'color:#C9D6CC;font-weight:500;font-family:inherit'
    return [
     dict(type='text', t0=0, t1=2.6, y=700, size=170, stag=.12, eyebrow='La duda de siempre', words=[['¿Stableford'], '/', ['o'], ['medal?', G]], flash=True),
     dict(type='lines', t0=2.6, t1=6.4, lines=[[.1, 560, 150, '', '<span class="gold">Medal:</span>'], [.6, 760, 96, '', 'cuenta cada golpe.'], [1.9, 1000, 96, '', 'Un hoyo malo te hunde la tarjeta.']]),
     dict(type='card', t0=6.4, t1=11.6, y=430, title='<span class="gold">Stableford:</span> puntos por hoyo', par=[4,4,3,5,4,4], go=[5,4,3,9,6,5], pts=[1,2,2,0,0,1], hi=3, ptsAt=1.0, gap=.32,
          total='Ese 9 en medal son 4 golpes de más. Aquí, <span class="gold">0 puntos</span> y al siguiente.'),
     dict(type='lines', t0=11.6, t1=15.0, lines=[[.1, 520, 104, '', 'Bogey <span class="gold">1</span> · Par <span class="gold">2</span> · Birdie <span class="gold">3</span>'], [.9, 740, 84, '', 'Doble bogey o peor: <span class="gold">0</span>.'], [1.8, 940, 84, '', 'Y puedes levantar la bola.'], [2.4, 1180, 44, S, 'Puntos sobre tu par neto, con tus golpes de hándicap.']]),
     dict(type='text', t0=15.0, t1=17.8, y=560, size=124, stag=.1, eyebrow='El truco', words=[['En'], ['Stableford,'], '/', ['arriesga.', G], '/', ['En'], ['medal,'], '/', ['juega'], ['seguro.', G]], flash=True),
     dict(type='end', t0=17.8, t1=DUR + 1, html='Guárdalo para <span class="gold it">tu próximo torneo.</span>', foot='')]
