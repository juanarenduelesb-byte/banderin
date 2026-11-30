# Tarea: completar las tarjetas de los campos de España

Objetivo: que cada campo de golf de España tenga su tarjeta en `site/data/tarjetas.json` (par y hándicap de cada hoyo y, si se puede, slope y valor de campo de cada barra), para que el juego en directo de Banderín Social calcule bien birdies, bogeys y golpes de hándicap. Ver D-019.

## Ojo (30/11/2026)
El par, el hándicap de cada hoyo y los metros ya salen de CamposDeGolf.es (`pipeline/tarjetas_cdg.py`, todos los campos). Lo que aporta este lote de GolfPass es sobre todo **el slope y el valor de campo de cada barra**. Si al hacer `git pull --rebase` hay conflicto en `site/data/tarjetas.json` o en `pipeline/datos/tarjetas_club.json`, quédate con la versión remota de esos dos archivos y vuelve a generarlos con `python3 pipeline/tarjetas_club.py && python3 pipeline/tarjetas.py --sin-osm`.

## Cada lote (una provincia)
1. `git pull --rebase`. Abre `pipeline/datos/tarjetas_provincias.json` y coge la **primera provincia con `estado: "pendiente"`**.
2. Con WebFetch, lee su directorio (`dir`) y saca la lista «id nombre» de los recorridos (id = número de la URL `/courses/`).
3. Para cada recorrido que **no** esté ya en `pipeline/datos/tarjetas_club_fuente.py` (busca `GP+'<id>'`) ni en `revisados`:
   - Sáltate los pitch & putt y los de par 3 de práctica si el club ya tiene su recorrido grande; mételos solo si son el único recorrido del club.
   - WebFetch de `https://www.golfpass.com/travel-advisor/courses/<id>-<slug>/scorecard-and-layout` con este prompt exacto: `I need this course's scorecard data as compact JSON only: {"name":"","par":[18],"si":[18 men's handicap],"tees":[["tee name incl (W)",par,metres,rating,slope]]}`
   - **Una página cada vez** (si sale RATE_LIMIT, espera y repite una sola vez; si vuelve a fallar, sigue con otro).
   - Comprueba: 9 o 18 pares entre 3 y 6; hándicaps sin repetir (1–18, o 9 distintos en 9 hoyos); el par de las barras = suma del par (en 9 hoyos, el doble). Si no cuadra, **no lo metas** y apúntalo en `revisados` con `"descartado: motivo"`.
   - Barras dudosas (dos barras con los mismos datos, una barra de hombres con VC mayor que otra más larga, nombres raros) → quítalas; mejor sin slope que con un slope falso.
   - Nombre del club: el de `site/clubes.js` si existe (para que la partida lo encuentre sola); si no, el nombre del campo. `prov` en español. `rec` solo si el club tiene varios recorridos.
   - Añádelo al final de `pipeline/datos/tarjetas_club_fuente.py` con el mismo formato que los demás (`R += [dict(...)]`) y apunta el id en `revisados`.
4. Cuando no quede ninguno en la provincia: `estado: "hecha"`.
5. `python3 pipeline/tarjetas_club.py && python3 pipeline/tarjetas.py --sin-osm` (no vuelve a pedir OpenStreetMap).
6. `bash agentes/tools/validar.sh` en verde, commit («Tarjetas: <provincia>, N recorridos»), `git pull --rebase`, push.
7. Si ya no quedan provincias pendientes, escribe en `agentes/ESTADO.md` el total y **desactiva la tarea programada** (update_trigger enabled=false).

## Reglas
- Solo lectura de páginas públicas, sin suplantar navegador. Nada de la web de la Federación (robots.txt).
- Cada tarjeta guarda su `url`. En la web sale como «fuentes públicas, revisada por Banderín».
- Máximo ~25 recorridos por lote para no pasarse de contexto; si la provincia es más grande, deja `estado: "pendiente"` y sigue en el siguiente lote.
