# Estilos de reel de Banderín

Catálogo de estilos para elegir antes de escribir un reel. Cada estilo dice para qué contenido sirve, para cuál no, qué lleva, a qué ritmo va y qué comprobar antes de renderizar.

Los estilos 3 a 6 están adaptados de las recetas de ReelFactory (saitec/reelfactory, licencia MIT, © 2026 Lumtek; ver `LICENCIA-reelfactory.txt`). No se usa su código: solo la idea de cada receta, rehecha con la marca, los datos y las herramientas de Banderín.

## Cómo se usa
1. Lee `../REGISTRO.md`: no repitas el estilo de la pieza anterior ni un gancho de las últimas 10.
2. Elige el estilo cuyo «Encaja con» describa tu contenido. Si cae en «No encaja», cambia de estilo, no fuerces el contenido.
3. Sigue el ciclo de `../CICLO.md` (tres puertas) y anota la pieza en el registro.

## Reglas comunes a todos
- El gancho se entiende en 0–2 s sin conocer Banderín y sin sonido. El fotograma 0 ya tiene texto.
- Algo cambia en pantalla cada 0,4–0,5 s. Nada quieto más de 0,8 s salvo el cierre.
- Texto entre el 8 % y el 82 % de la altura y fuera del 15 % derecho (botones de Instagram).
- Marca: verde #123323, crema #F4EFE3, oro #F2D27E; títulos Libre Caslon Display, texto Public Sans.
- Sin logos ni marcas de otros (tampoco WhatsApp, apps de mensajería ni clubes como logotipo). «golfdirecto.com» visible si salen datos suyos.
- Todo dato, con fuente y fecha en pantalla. Sin exclamaciones ni emojis en pantalla.

---

## 1. Diagrama de golpes (`kin` + `kin/par.js`)
Un hoyo visto desde arriba y el recorrido de cada golpe dibujándose, con colores por jugador.
- **Encaja con:** reglas y modalidades (scramble, fourball, greensome, foursome, Stableford), cómo se juega un hoyo, estrategia.
- **No encaja con:** cifras de muchos torneos, humor.
- **Lleva:** título con la regla (R&A), una frase de 4–5 palabras por escena, hoyo con tee y green, golpes que se dibujan al ritmo de la voz, sonido de golpe en cada salida, leyenda de colores.
- **Comprobar:** ¿se entiende cada modalidad sin sonido? ¿la regla citada es la correcta? ¿las etiquetas no tapan los golpes?

## 2. Tipográfico rápido (`kin` + `kin/cfg.js`)
Palabras que entran al golpe de voz, zooms, destellos y temblor en los remates.
- **Encaja con:** humor, situaciones que todo golfista reconoce, listas cortas con datos reales.
- **No encaja con:** explicaciones paso a paso.
- **Lleva:** 6–9 escenas de una idea, remate en dorado, tarjeta de torneo real cuando se cita uno.
- **Comprobar:** ¿cada chiste cabe en una línea? ¿el torneo citado existe en `site/data.js` con esa fecha?

## 3. Chat del grupo (de ReelFactory 007) · motor `kin` + `kin/chat.js`
La conversación del grupo de golf en un móvil genérico (sin marca de app), burbujas que entran cada 0,4–0,5 s y un giro final.
- **Encaja con:** «¿alguien sabe si hay torneo el domingo?», el que se entera tarde, el que nunca lee las bases, quedar para jugar en pareja.
- **No encaja con:** estadísticas, más de dos o tres personas hablando, más de 10 burbujas.
- **Lleva:** cabecera «Golf domingos» con 3–4 nombres inventados, «escribiendo…» entre mensajes, propios a la derecha y ajenos a la izquierda, un mensaje que alguien escribe, borra y reescribe, y el giro (el enlace a banderin.es que lo resuelve, o el plazo que ya cerró).
- **Ritmo:** gancho 0–0,5 s con el primer mensaje ya visible; teclado que sube a mitad; giro en el último tercio.
- **Comprobar:** ¿ninguna burbuja tiene logos, fotos de personas reales ni números de teléfono? ¿el dato del giro es real y con fecha?

## 4. «POV» del golfista (de ReelFactory 003)
Dibujo plano de contorno grueso: un golfista en el sofá, el reloj que avanza y algo que se acumula hasta el remate.
- **Encaja con:** «POV: buscas torneo para el finde» (pestañas abiertas que suben de 1 a 23, el reloj de 22:00 a 01:30), «POV: el plazo cerraba ayer».
- **No encaja con:** temas tristes o serios, mucho texto, varios personajes.
- **Lleva:** pie «POV: …» palabra a palabra, un contador que sube cada 0,4–0,5 s acompañado siempre de otro cambio (luz, cara, objeto), y un remate con salto y cámara que se acerca.
- **Comprobar:** ¿cada cambio del contador viene con otro cambio visible? ¿el remate llega antes del segundo 6?

## 5. Mito y dato (de ReelFactory 042)
Póster geométrico: el mito con su cifra falsa, una barra negra que lo tacha, las piezas que saltan y el dato verdadero que se recompone.
- **Encaja con:** una creencia con una cifra: «los torneos son solo para socios», «en invierno no hay torneos», «hace falta hándicap bajo».
- **No encaja con:** varias afirmaciones a la vez, listas largas.
- **Lleva:** etiqueta «Mito» en rojo apagado y «Dato» en oro, una cifra grande cada una, la fuente y la fecha debajo del dato.
- **Comprobar:** ¿el dato sale de `site/data.js` o de una fuente oficial, con fecha? ¿el mito es algo que de verdad dice la gente (correos, comentarios), no inventado?

## 6. Marcador (de ReelFactory 124)
Marcador de televisión deportiva con dos lados y una cifra que estalla en el centro.
- **Encaja con:** comparar dos cosas: Stableford contra medal, sábado contra domingo, Andalucía contra Madrid, este mes contra el anterior.
- **No encaja con:** apuestas, resultados de torneos o clasificaciones de jugadores (el acuerdo con Golf Directo lo prohíbe), textos largos.
- **Lleva:** barra de marcador que entra desde la izquierda, dos nombres y dos cifras, el ganador que se marca al final, fuente y fecha.
- **Comprobar:** ¿las dos cifras se miden igual y en el mismo periodo? ¿no aparece ningún resultado ni nombre de jugador?

## 7. «Lo que dice de ti» (meme) · `kin/bola.js`
Fondo crema, texto negro grande arriba, un objeto dibujado a toda pantalla y el remate en una tira amarilla. Contador «1 / 6».
- **Encaja con:** tipos de golfista por un objeto (la bola, el guante, la bolsa, el tee, el marcador, la gorra), humor reconocible.
- **No encaja con:** cifras, explicaciones.
- **Lleva:** 5–6 objetos de ~3 s, voz con gracia distinta de Jaime, «pop» en cada cambio, cierre con un dato real.
- **Comprobar:** ¿cada remate cabe en una tira? ¿ningún objeto lleva marca?

## 8. Concurso · `kin/quiz.js`
Fondo oro, tres tarjetas A/B/C, cuenta atrás 3-2-1 y la trampa al final.
- **Encaja con:** «¿cuál existe?», «¿cuál es el más barato?», «¿en qué comunidad hay más?», reglas con trampa.
- **Lleva:** pregunta en 1–2 s, tarjetas que entran con la voz, tic en la cuenta atrás, ✓ verdes en la respuesta, pregunta abierta al final.
- **Comprobar:** ¿la respuesta sale de data.js o de la R&A, con fecha?

## 9. Grabación real de la web · `web/grabar_web.py` + `web/montar.py`
La web de verdad en un iPhone (Playwright, reloj del navegador en la fecha de publicación), móvil a la izquierda, fondo desenfocado y 2–3 pegatinas. Sin voz.
- **Encaja con:** «POV: …», buscar algo concreto (Reyes, este finde, cerca de mí) en 10–15 s.
- **No encaja con:** semanas en las que ya va otra pieza de la app.
- **Comprobar:** que el sello «Comprobado el…» no quede viejo: grábala el día antes con data.js del día.

---

## Motores existentes (ver `../README.md`)
`tips` (consejos), `top5`, `aa` (antes y ahora), `embudo` (filtros con cifras), `kin` (estilos 1 y 2). El estilo 5 (mito y dato) ya está en `kin` con solo configuración: `kin/mito.js` (etiqueta, cita con barra `strike`, cifra con `count`, barras por comunidad). Los estilos 4 y 6 aún no tienen motor: el primero que se use se construye en `kin` como una escena nueva y se añade aquí.
