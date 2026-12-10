# P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas

**En una línea:** en la ficha de los torneos por parejas (175 próximos), un botón «¿Te falta pareja? Búscala en Banderín Social» que abre Social con el torneo ya rellenado, y si alguien ya busca pareja para ese torneo, se dice ahí mismo.

Estado: propuesta · 10/12/2026 · Estratega

## Problema (HECHO)
- De 1.356 torneos próximos en `site/data.js` (10/12/2026), **175 (13 %) son por parejas** (fourball, greensome, scramble, foursome) y 38 por equipos. Para apuntarte a uno necesitas pareja.
- Banderín Social ya permite publicar «Busca pareja · Torneo» con el torneo enlazado (`site/social/social.js`, ruta `#publicar/t/<id>`), pero **solo se llega desde dentro de Social** (raíl «Torneos por parejas» y escaparate). La ficha del torneo en la web principal (`fillDetail` en `site/app.js`), que es donde el jugador decide si se apunta, no lo menciona. (Lectura del código, 10/12/2026.)
- Uso real (Supabase `social_partidas`, 10/12/2026): **0 publicaciones de tipo «torneo» desde que existe Social**, 13 partidas normales (ninguna con fecha futura; la última creada el 08/12), 37 perfiles de Social. La función existe y nadie la usa: no está donde nace la necesidad.

## Idea (PROPUESTA)
1. En la ficha de un torneo con `form` = «Parejas», no juvenil ni profesional y no terminado, un bloque bajo los botones: «¿Te falta pareja? Búscala en Banderín Social →», enlazado a `/social/#publicar/t/<id>` (mismo `tid()` que ya usa Social, así que el torneo llega rellenado).
2. Si ya hay publicaciones abiertas de «busca pareja» para ese torneo (mismo `torneo_url`), el bloque dice «1 persona busca pareja para este torneo · Ver» y enlaza a ella. Solo número y enlace: sin nombres ni hándicaps en la web principal (Social ya decide qué se ve sin cuenta).
3. Lo mismo en la versión inglesa (`/en/`) con los textos en `i18n.js`.

## Referencia
- Playtomic (pádel y tenis): en la pestaña «Home» → «Find a match», el jugador elige deporte, sitio y hora y puede «choose between joining an already open match, or opening one yourself»; no necesita llevar equipo. Fuente: [How to sign up for an Open Match](https://playerhelp.playtomic.com/hc/en-gb/articles/19832151055121-How-to-sign-up-for-an-Open-Match) (artículo actualizado el 05/11/2026, consultado el 10/12/2026).
- Traducción al golf: Playtomic pone «busca jugadores» justo en el momento de reservar pista. El equivalente en Banderín es la ficha del torneo, justo al lado de «Inscribirme».

## Cómo se vería
```
┌ Fourball Navidad · Club de Golf X ───────────┐
│ Formato: Parejas · Modalidad: Fourball        │
│ [ Inscribirme ↗ ]  [★] [📅] [Compartir]       │
│ ─────────────────────────────────────────────│
│ 👥 ¿Te falta pareja? Búscala en Banderín Social →│
│    1 persona ya busca pareja aquí · Ver        │
└───────────────────────────────────────────────┘
```

## Esfuerzo
S: un bloque en `fillDetail` (`site/app.js`), textos ES/EN en `i18n.js` y estilos. El recuento del punto 2 es una lectura de `social_partidas` con la clave pública que Social ya usa; si complica, se publica primero solo el botón (puntos 1 y 3) y el recuento después.

## Riesgo
- Bajo. No se añaden servicios de pago, cookies ni rastreadores. No se muestra nada nuevo de Golf Directo (solo un enlace interno a Social).
- Producto: que el botón lleve a Social, pida cuenta y el usuario se vaya. Mitigación: el texto dice claro que es gratis y que hace falta perfil.
- Social tiene poco uso: los primeros que busquen pareja pueden no encontrar a nadie. Por eso el bloque no promete «encuentra pareja», solo invita a publicarlo.

## Cómo se medirá
- **Principal:** publicaciones `tipo='torneo'` en `social_partidas` (Supabase). Línea base: 0 (10/12/2026). Objetivo a 4 semanas de publicarlo: 5 o más.
- **Secundaria:** perfiles nuevos en Social en esas 4 semanas frente a las 4 anteriores (línea base: 37 perfiles totales a 10/12/2026).
- Sin analítica nueva: no se cuentan clics en el botón.

## Qué NO incluye
- No muestra nombres, hándicaps ni datos de nadie en la ficha del torneo.
- No toca torneos individuales ni por equipos (equipos podría ser una segunda fase si esto funciona).
- No cambia los avisos por correo ni el funcionamiento de Social.
- No muestra precios, jugadores ni resultados de Golf Directo.

**Para aprobarla:** pon la etiqueta `aprobada` en el issue (o `rechazada`). Tus comentarios mandan sobre este texto.
