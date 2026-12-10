# «El tiempo del golf» · finde 12-13/12/2026, sin voz (Picsart sin créditos). Datos: site/data.js del 10/12/2026.
# 170 torneos el sábado 12 o el domingo 13 (excluidos 1 «Suspendido» y 1 comida de acompañantes).
OUT = 'banderin-reel-el-tiempo-finde-12.mp4'
NOVO = True; DUR = 24.5
from mision import POLY, proj
GD = ' · golfdirecto.com'
TICKER = ["Torneo de Navidad Sherry Golf Jerez · Cádiz", "X Torneo Navideño «El Décimo» · Murcia" + GD, "Trofeo Parejas de Navidad · Málaga",
          "Torneo Lotería Navidad · Madrid" + GD, "VII Campeonato de Navidad Padres e Hijos · Salamanca", "Torneo Social de Navidad · Sevilla",
          "Torneo 7 Aniversario · Altaona Golf, Murcia" + GD, "Torneo de Navidad de Señoras · Sevilla"]
SRC = 'Datos de banderin.es a 10/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones'
REGS = {'and': (-4.8, 37.4), 'mur': (-1.3, 37.95), 'mad': (-3.7, 40.4), 'cat': (1.6, 41.8), 'cyl': (-4.8, 41.7)}
def SCENES(ph, DUR):
    P = [proj(*q) for q in POLY]; R = {k: proj(*v) for k, v in REGS.items()}
    return [
     dict(type='title', t0=0, t1=2.6, poly=P, ticker=TICKER, sub='Previsión del finde · 12 y 13 de diciembre', tickLabel='ESTE FINDE', src=SRC),
     dict(type='total', t0=2.6, t1=5.6, nAt=3.0, n=170, label='TORNEOS EL SÁBADO 12 Y EL DOMINGO 13', flash=True),
     dict(type='reg', t0=5.6, t1=8.2, at=R['and'], icon='☀️', n=61, nAt=6.2, label='Andalucía · soleado', hits=[6.2]),
     dict(type='reg', t0=8.2, t1=11.0, at=R['mur'], icon='🔥', n=20, nAt=8.8, label='Murcia · ¡2.ª de España!', hits=[8.8]),
     dict(type='reg', t0=11.0, t1=13.0, at=R['mad'], icon='🌤️', n=15, nAt=11.5, label='Madrid · nubes y claros', hits=[11.5]),
     dict(type='reg', t0=13.0, t1=15.0, at=R['cat'], icon='🌥️', n=15, nAt=13.5, label='Cataluña · otros quince', hits=[13.5]),
     dict(type='reg', t0=15.0, t1=17.6, at=R['cyl'], icon='🥶', n=12, nAt=15.5, label='Castilla y León · con escarcha', hits=[15.5]),
     dict(type='alert', t0=17.6, t1=21.6, flash=True, qAt=18.7, stampAt=20.1, hits=[20.15],
          h='⚠ ALERTA NARANJA', h2='POR CENA<br>DE EMPRESA', q='«Con este frío no hay torneos»', stamp='FALSO', bg='#F28C28'),
     dict(type='cta', t0=21.6, t1=DUR + 1, eAt=22.0, nocap=True, a='Los 170, en', s='Mándaselo al que ya se ha rajado 👇')]
