# Torneos sin coordenadas en el mapa (15,6 %)

estado: abierta

- **Qué pasa:** 153 de 981 torneos (15,6 %) no tienen coordenadas (`ll`) y no salen en el mapa. Umbral de aviso: 15 %.
- **Desde cuándo:** 30/11/2026. HECHO (git, site/data.js): el número absoluto es estable (162 el 27/11, 161 el 28/11, 153 hoy); el porcentaje sube porque el total baja (1.151 → 981) al salir torneos pasados. No es una regresión del código.
- **Impacto:** solo el mapa. Avisos y filtros por provincia funcionan (sin provincia: 0,5 %). Ningún usuario afectado hoy.
- **Causa:** 23 clubes sin pueblo/coordenadas conocidos. Los que más pesan: Santa Elena Golf Club (54), Club de Golf Cierro Grande (26), El Valle Golf (15), Vall d'Or (9), RCG Las Rozas (8), Cabanillas Casa de Campo (7), Costa Brava (5), Club Golf d'Aro (4, además sin provincia), Fontanals (4). Arreglando los 4 primeros se baja a ~5 %.
- **Probado:** nada aún; añadir coordenadas exige una fuente verificable (no inventar datos, regla 4).
- **Siguiente paso:** añadir esos clubes a `pipeline/datos/club_ubicacion.json` con pueblo y coordenadas de fuente citable (web del club o geocodificador open-meteo que ya usa build.py). Lo hago en la próxima ejecución si consigo la fuente.
- **Necesita de Juan:** nada.
- **07/12:** 164 de 1.195 (13,7 %): bajo el umbral del 15 % porque ha subido el total, no por arreglo. Sigue abierta hasta añadir los clubes de más peso a `club_ubicacion.json` con fuente citable.
