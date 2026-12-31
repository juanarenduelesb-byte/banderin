# P-003 · «Avísame cuando abra» en la ficha de los torneos que aún no abren inscripción

**En una línea:** en la ficha de los 190 torneos cuya inscripción abre más adelante, un botón «Avísame el día que abra» que guarda el torneo y, si no tienes cuenta ni avisos, te ofrece crear la cuenta en ese mismo momento.

Estado: propuesta · 31/12/2026 · Estratega

## Problema (HECHO)
- De 1.386 torneos futuros en `site/data.js` (31/12/2026), **190 (14 %) tienen la inscripción sin abrir** (`op` posterior a hoy). Su ficha dice «Abre el …» y el botón principal lleva a una web donde todavía no te puedes apuntar.
- El aviso ya existe: `pipeline/avisos.py` manda «Abre la inscripción hoy/mañana» de los torneos guardados (`avSigo()` envía `torneos:[...saved]`). Pero en la ficha solo hay una estrella sin texto: nada dice que guardar = te avisamos. (Lectura del código, 31/12/2026.)
- Métrica norte (cerebro/07): cuentas de la app. Hoy **72** (Supabase `auth.users`, 31/12/2026; 5 en los últimos 7 días). Meta de control: 90 el 31/1. La ficha de un torneo que aún no abre es el momento con más motivo para dejar el correo: el jugador quiere algo que todavía no puede hacer.

## Idea (PROPUESTA)
1. En la ficha de un torneo con estado «Abre el …» (`sk==='soon'`), un bloque bajo los botones: «La inscripción abre el 12 ene. **Avísame ese día** →».
2. Al pulsarlo: se guarda el torneo (lo mismo que la estrella). Si ya tienes cuenta o avisos activos: «Hecho: te escribimos el día que abra». Si no: se abre la hoja de cuenta que ya existe, con el texto «Crea tu cuenta gratis y te avisamos el día que abra». Sin cuenta nueva no se promete el aviso.
3. Versión inglesa en `i18n.js`.

## Referencia
- RaceNotify (carreras de running, trail, triatlón y ciclismo): «activate alerts so you never miss a registration opening» y «We monitor the market and notify you the moment a race that fits you opens». Las alertas van con cuenta gratuita («Start free»; PRO 4,99 €/año). Fuente: [racenotify.com/en](https://racenotify.com/en), consultado el 31/12/2026.
- Traducción al golf: Banderín ya tiene las fechas de apertura y el correo de aviso; lo que falta es pedirlo justo donde nace la necesidad, como hizo P-002 con la pareja.

## Cómo se vería
```
┌ Copa de Primavera · Club de Golf X ──────────┐
│ Abre inscripción: 12 ene                      │
│ [ Inscribirme ↗ ]  [★] [📅] [Compartir]       │
│ ─────────────────────────────────────────────│
│ 🔔 La inscripción abre el 12 ene.             │
│    Avísame ese día →                          │
└───────────────────────────────────────────────┘
```

## Esfuerzo
S: un bloque en `fillDetail` (`site/app.js`) que reutiliza guardar y la hoja de cuenta existentes; textos ES/EN; estilos como el de P-002. Sin cambios en el pipeline ni en la base de datos.

## Riesgo
- Bajo. Sin servicios de pago, cookies ni rastreadores. Nada nuevo de Golf Directo: la fecha de apertura ya se muestra hoy.
- Que el aviso no llegue si la fuente cambia la fecha de apertura: el pipeline ya avisa de los cambios de fecha de los guardados.

## Cómo se medirá
- **Principal:** cuentas nuevas en las 4 semanas siguientes frente a las 4 anteriores (Supabase `auth.users`, recuento). Línea base: 38 en los 28 días hasta el 31/12/2026.
- **Secundaria:** avisos «abre» enviados por guardados (registro del paso «Avisos por correo» del pipeline).
- Sin analítica nueva: no se cuentan clics.

## Qué NO incluye
- No toca torneos ya abiertos, cerrados o sin fecha de apertura.
- No crea un tipo de aviso nuevo ni cambia la frecuencia (máximo un correo al día).
- No muestra precios, jugadores ni resultados de Golf Directo.

**Para pararla:** etiqueta `rechazada` en el issue antes del jueves 7/1/2027. Tus comentarios mandan sobre este texto.
