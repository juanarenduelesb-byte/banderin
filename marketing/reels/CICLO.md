# Ciclo de producción de una pieza

Adaptado de «factory-loop» de ReelFactory (MIT). Una ficha entra y sale un borrador listo. Con D-021 las puertas las pasa el propio agente con estas comprobaciones; Juan solo interviene si quiere.

## La ficha (antes de nada)
Una línea por apartado. Si falta uno, dilo en la ficha en vez de rellenarlo a ojo.
- **Historia:** la pregunta del golfista y la única cosa que debe quedar.
- **Aspecto:** estilo elegido en `estilos/README.md`.
- **Voz:** voz y tono (ElevenLabs «Jaime» si está conectado; si no, Picsart `eleven-v4`; sin créditos, sin voz).
- **Ritmo:** duración (≤ 30 s) y si la música lleva el ritmo.
- **Datos:** cada cifra con su fuente y fecha.

## Puerta 1 · guion
- Tres ganchos de fórmulas distintas de `ganchos.md`; gana el que se dice en menos de 2,5 s y tiene algo concreto. Se entiende sin conocer Banderín.
- Pregunta de control: ¿alguien se lo mandaría a su compañero de partida? Si no, cambia el ángulo.
- Una sola idea útil; cierre «Guárdalo para…» con banderin.es.
- Cada dato comprobado (R&A/RFEG para reglas, `site/data.js` del día para torneos).

## Puerta 2 · hoja de 16 fotogramas
Renderiza 16 fotogramas repartidos y mira:
- fotograma 0 con texto (nada de pantalla vacía);
- textos dentro de la zona segura: entre el 12 % y el 75 % de alto y fuera del 21 % derecho (`ganchos.md`); tarjetas de 6 palabras como mucho;
- el plano cambia cada 4 s como mucho;
- nada cortado, solapado, `NaN` ni `undefined`;
- algo que cambia entre cada par de fotogramas;
- la autocomprobación del estilo.
Dos rondas como máximo; si sigue fallando, cambia de estilo.

## Puerta 3 · borrador
- MP4 1080×1920, 30 fps, sonido a −14 LUFS y pico por debajo de −1 dB.
- Sube al panel (`piezas/`) como `lista` y prográmala en Metricool según el plan (marca IA si la voz o la música son generadas).
- Anota la pieza en `REGISTRO.md`.

## Cerrar el ciclo
Cuando Juan corrige lo mismo dos veces, se escribe en el estilo: en «Comprobar» si es una prueba, o como regla común si vale para todos. La siguiente pieza ya sale con la corrección.


## Listón de publicación (D-025, 28/12)

Ninguna pieza se programa si falla una de estas. Mejor publicar 3 buenas que 4 regulares.
1. **Gancho legible en el fotograma 0**, de 6 palabras como mucho, y con algo concreto (un número, una situación, una regla). Nada de logo ni saludo al principio.
2. **Una sola idea**, y distinta de las 8 últimas piezas (D-024).
3. **Pregunta de control:** ¿alguien se lo mandaría a su compañero de partida? Si dudas, no sale.
4. **Dato real con fuente y fecha** cuando hay un número; nada inventado.
5. **Ritmo:** el plano cambia cada 4 s como mucho; entre 15 y 25 s; la última frase enlaza con la primera.
6. **Zona segura** respetada y sonido a −14 LUFS con pico por debajo de −1.
7. **Pie con pregunta de verdad** al final y 3–5 hashtags concretos.

**Lo que se le pide a cada pieza a las 48 h:** 300 visualizaciones o más y al menos el 40 % pasando de los 3 s. Si un estilo queda por debajo dos veces seguidas, sale de la rotación hasta que el analista lo revise.
