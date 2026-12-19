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
- Gancho en 0–2 s que entiende alguien que no conoce Banderín.
- Una sola idea útil; cierre «Guárdalo para…» con banderin.es.
- Cada dato comprobado (R&A/RFEG para reglas, `site/data.js` del día para torneos).

## Puerta 2 · hoja de 16 fotogramas
Renderiza 16 fotogramas repartidos y mira:
- fotograma 0 con texto (nada de pantalla vacía);
- textos dentro del 8–82 % de alto y fuera del 15 % derecho;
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
