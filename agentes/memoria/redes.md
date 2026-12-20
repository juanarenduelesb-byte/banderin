# Memoria · Redes sociales

Lecciones que este agente ha aprendido. Formato: `- AAAA-MM-DD · lección · origen`. Máximo 40; fusiona las parecidas.

## Lecciones

- 2026-11-26 · El número de frases de la configuración debe casar con los tramos de silencio de la voz (`build.py <id> cfg`); si no casa, parte o une frases, no fuerces · reels de noviembre
- 2026-11-26 · Las fuentes y las imágenes se sirven desde el mismo servidor local (srv.py, puerto 8772); desde file:// no cargan. Si cap.py da «connection refused», relanza srv.py · reels de noviembre
- 2026-11-26 · Datos con fecha (el fin de semana, cierres) caducan: publícalos el mismo día o el anterior · reel «El tiempo»
- 2026-11-27 · Lo que no parece un anuncio en los 5 primeros segundos (¿Sabías que…?, meteorito) es lo que Juan considera mejor · conversación 27/11
- 2026-11-27 · Nunca imites logos, tipografías ni personajes de otras marcas (GTA, Tinder…): solo el formato · cerebro/05
- 2026-11-28 · Para carruseles usa `marketing/carrusel/hacer.py` con un JSON (guárdalo en `marketing/carrusel/piezas/`); 8 láminas sin fotos quedan bien y no gastan Picsart · carrusel Navidad
- 2026-11-28 · Metricool responde «sin redes conectadas» (blogId 8417141, ya no vale: usa 8917931): mientras siga así, Drive «Banderín · Reels» (id 1XUDQUHu19pF95EzNxIWShIumOXoDSM8s), una subcarpeta por pieza · carrusel Navidad
- 2026-11-28 · D-018: lo que se programe en Metricool, como mucho una pieza al día y con 12 h de margen · decisiones
- 2026-12-01 · Drive desde la sesión: cada llamada admite ~3,1 MB y la referencia sha256 solo vale con archivos en el scratchpad; un reel de 25 s pesa 8–10 MB y no cabe. Sube portada y texto a Drive y entrega el MP4 con SendUserFile · reel «Que no se te escape»
- 2026-12-01 · Para reels de datos sin fotos basta el motor genérico (engine.html) copiado a un motor nuevo con una escena propia: 0 imágenes de Picsart, render en ~1,5 min · reel «Que no se te escape»
- 2026-12-03 · Para que el reel quepa en Drive (<3,1 MB) recomprime una copia a ~620 kbit/s (30 s ≈ 2,5 MB, se ve bien) y manda el MP4 completo con SendUserFile · reel «El tiempo · Puente»
- 2026-12-03 · tiempo.html ya no lleva textos fijos: subtítulo, rótulos, alerta (h, h2, q, stamp, bg), CTA y línea de fuentes (src) van en la configuración; cópialos de puente.py · reel «El tiempo · Puente»
- 2026-12-05 · Carrusel dentro de los 10 días de otro: cambia el tipo (datos → diccionario/explicativo) y apóyalo en recuentos de data.js por campo (mod, form, cat); las láminas JPG (~120 kB) suben a Drive sin problema · carrusel «Stableford o Fourball»
- 2026-12-08 · data.js no trae hándicap: los embudos «¿cuántos puedes jugar?» se hacen con ccaa, cat, form, campo (y sex), que son los filtros de la web. Motor `embudo` (escena `filter`: chips, n0→to, at, sub); usa `n0` y no `from`, que el motor reserva para la dirección de entrada · reel «¿Cuántos puedes jugar tú?»
- 2026-12-10 · Picsart sin créditos (falla eleven-v4 al consultar el trabajo, no al lanzarlo): el motor tiempo funciona sin voz con `NOVO = True`, `DUR` y tiempos a mano; mete el nombre de la comunidad en `label` porque no hay subtítulos. 24,5 s, render ~2 min · reel «El tiempo · finde 12-13»
- 2026-12-10 · Al contar torneos del finde quita los que llevan «Suspendido/Cancelado/Anulado» en el nombre y las comidas de acompañantes; dilo en el registro · reel «El tiempo · finde 12-13»
- 2026-12-12 · En hacer.py la portada con título + cursiva larga choca con «Desliza» y una lista de 6 ítems con texto al pie se sale: portada ≤ 2 líneas de cursiva y listas de 5 ítems si llevan texto. Revisa siempre una hoja de contactos antes de subir · carrusel «2027»
- 2026-12-12 · Los recuentos por comunidad del año siguiente miden quién ha publicado ya calendario, no dónde se juega más: dilo así en la lámina · carrusel «2027»
- 2026-12-15 · Si la voz parte una frase en dos tramos (p. ej. «Segundo premio: / el domingo»), no la partas en el guion: usa `SEGMAP` con el índice del tramo donde empieza cada frase. Y las `KEYS` van sin puntuación (el motor la quita antes de comparar) · reel «El Gordo del golf»
- 2026-12-15 · Metricool ya tiene Instagram (marca banderin.es, blogId **8917931**; el 8417141 era una marca vacía de otra cuenta). Metricool pide el vídeo por URL pública: usa `agentes/tools/publicar_media.py` (como el Productor), haz push, espera con `--esperar` y prográmalo con `media` y `videoThumbnailUrl` (Metricool copia el archivo a su servidor) · conversación con Juan

- 2026-12-15 · Datos de Metricool: el 71 % salta en los 3 primeros segundos y se ve 6,7 s de media. La primera frase es el dato o la pregunta, sin logo ni introducción. Publicar a las 18:00 (pico de tarde), no a las 20:30. Lo que más se comparte es la utilidad («Busca torneos en una sola página», 10 compartidos) · Centro de control

- 16/12 (Juan, datos de Metricool): lo que más alcance dio fue el «Wrapped» (733) y «Busca torneos en una sola página» (717): datos propios y utilidad clara. Los reels de marca sueltos («Banderin.es») y los de anuncio de la app se quedaron en 31–59. Repetir lo primero; no hacer más de lo segundo.
- 2026-12-16 · Un reel de «este finde» no va el sábado por la tarde: ese día se ha jugado medio finde y casi todas las inscripciones están cerradas. Se publica el viernes a las 18:00 como tarde. Y el hándicap no filtra casi nada en los datos (`cond.hcp` está casi vacío), así que no prometas «según tu hándicap»: el encaje es por categoría, edad y sexo · reel «¿Cuántos puedes jugar tú?» (19-20/12)
- 2026-12-16 · El reel del Gordo salió dos veces en Instagram (15/12, Dg-E7R2Tnt_ y Dg-h7k1P8TP; los pies difieren solo en «#banderin»). Juan mandó borrar el de menos vistas (Dg-h7k1P8TP). Antes de programar, mira en `getScheduledPosts` y en Instagram que la pieza no esté ya publicada o programada dos veces · actualizador
- 2026-12-17 · Republicar brain.json en el Centro de control: el Artifact pide `file_path` de la página. Lee `index.html` con `read` + `path`, publica esa copia sin tocar con `files: {"brain.json": "oficina/brain.json"}`; el primer intento se rechaza y cuenta como visto, el segundo entra · oficina jueves
- 2026-12-17 · Métricas IGRE: columnas IGRE06/11/23/09 → url, alcance, vistas, interacciones. El duplicado borrado del Gordo (Dg-h7k1P8TP) sigue saliendo en Metricool: no lo sumes dos veces · registro 17/12
- 2026-12-19 · Metricool tarda 1–2 días en dar métricas de un reel (el del 18/12 no salía el 19). El explicativo «¿Stableford o medal?» se quedó en 21 de alcance: los explicativos de reglas sin dato propio rinden poco; si se repiten, que lleven un recuento de data.js en la primera frase · registro 19/12

- 2026-12-20 · El mejor reel hasta hoy: «Golf en Navidad. Nivel: familia» (19/12): 521 de alcance, 632 vistas, 51,7 % pasa de 3 s, 9,6 s de media, y seguidores de 60 a 66 ese día. Los consejos secos (Stableford, 10 %) apenas arrancan. Lo que funciona: humor de situaciones reconocibles + ritmo rápido + voz ElevenLabs + datos reales. Ojo: el Gordo (15/12) aparece publicado dos veces en Metricool; comprobar que no se duplica ninguna pieza al programar.
