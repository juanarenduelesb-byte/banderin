# P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia

**En una línea:** si alguien pulsa «Encajan conmigo» sin perfil, hoy no pasa nada; propongo que aparezca una tarjeta con dos preguntas (sexo y año de nacimiento) y que la lista quite al momento los torneos que no le encajan, diciéndole cuántos.

Estado: publicada · 24/12/2026 (propuesta el 03/12/2026, aprobada el 16/12 por D-021) · Estratega

Nota de construcción (HECHO, 24/12/2026): el atajo no «devolvía todos» sino que estaba oculto sin perfil; ahora sale siempre. Se pregunta si faltan sexo y año (aunque haya hándicap o clubes). Medir el 21/01/2027.

## Problema (HECHO)
- El filtro rápido «Encajan conmigo» (`site/app.js`, `QUICK`, `['fit',…,t=>!nofit(t)]`) devuelve **todos** los torneos cuando no hay perfil, porque `fit()` devuelve `null` sin perfil. El usuario lo pulsa y no ve ningún cambio ni explicación. (Lectura del código, 03/12/2026.)
- Solo 3 de 7 suscriptores tienen perfil, y los 3 son pruebas de Juan (`cerebro/07-metricas.md`, 30/11/2026). Sin perfil, «encaja contigo», la promesa central de Banderín, no se ve.
- De 1.013 torneos en `site/data.js` (03/12/2026), **236 (23 %)** tienen una restricción que el perfil filtra: 104 solo masculinos o femeninos, 89 juveniles, 36 senior, 11 privados, 1 por federación, 1 por edad. Ninguno publica hándicap máximo (`cond.hcp` = 0).
- Conclusión: con **solo sexo y año de nacimiento** ya se filtra casi todo lo que hoy se puede filtrar (sexo, juvenil, senior, edad). Hándicap, federación y clubes no hacen falta para el primer paso.

## Idea (PROPUESTA)
1. Al pulsar «Encajan conmigo» sin perfil, en vez de no hacer nada, se abre una tarjeta pequeña encima de la lista: «Dime dos cosas y te quito los torneos que no son para ti» · Sexo (Hombre / Mujer) · Año de nacimiento · botón «Ver mis torneos».
2. Al guardar: se guarda en `PERF` como ya hace «Mi perfil» (mismo formato, solo en el navegador o en la cuenta si la hay), se activa el filtro y se muestra «Te quedan 812 de 1.013 · quitados: 120 femeninos, 81 juveniles…» (cifras de ejemplo).
3. Enlace discreto «Afinar más (hándicap, federación, clubes) →» a `#perfil`.
4. Si ya hay suscripción a avisos, el perfil se sincroniza solo (`syncAvisos()` ya existe), así que los avisos también dejan de mandar torneos que no encajan.

## Referencia
- Playtomic (pádel): cada jugador tiene un nivel y los partidos abiertos y torneos se anuncian por rango de nivel («Nivel 0–1,75», «nivel medio»), de modo que cada jugador ve primero lo que es para él. Fuente: [How the Playtomic level system works](https://playerhelp.playtomic.com/hc/en-gb/articles/43310980754193-How-the-Playtomic-level-system-works) y torneos publicados en playtomic.com (consultado 03/12/2026).
- Traducción al golf: no hace falta inventar un nivel; las condiciones ya están en los datos (sexo, categoría, edad). Basta con pedir lo mínimo en el momento en que el usuario muestra interés, no antes.

## Cómo se vería
```
[Este finde] [Inscripción abierta] [● Encajan conmigo]
┌───────────────────────────────────────────────┐
│ Dime dos cosas y te quito lo que no es para ti │
│ ( Hombre ) ( Mujer )   Año de nacimiento [1978]│
│ [ Ver mis torneos ]     Afinar más →           │
│ Se guarda en este móvil. No lo ve nadie.       │
└───────────────────────────────────────────────┘
```

## Esfuerzo
S: solo `site/app.js` (tarjeta, guardar en `PERF`, recuento), textos en `i18n.js` (ES/EN) y estilos. Sin cambios de API ni de base de datos.

## Riesgo
- Bajo. Datos privados (sexo, año) ya se piden hoy en «Mi perfil» y se tratan igual; no se añaden cookies, rastreadores ni servicios de pago.
- Golf Directo: no se toca nada de lo que mostramos de sus torneos.
- Riesgo de producto: que alguien con perfil vea menos torneos y piense que faltan. Por eso se dice cuántos se han quitado y por qué, y el filtro se quita con un toque.

## Cómo se medirá
- **Principal:** suscriptores con perfil en D1 (`perfil IS NOT NULL`) entre los suscriptores reales. Línea base: 0 de 4 reales (30/11/2026). Objetivo a 4 semanas de publicarlo: la mitad de las altas nuevas con perfil.
- **Secundaria:** que no baje la tasa de alta en avisos (lo vigila el analista en su informe semanal).
- Sin analítica nueva: no se mide cuántos pulsan la tarjeta (haría falta un rastreador y no se propone).

## Qué NO incluye
- No pide hándicap ni clubes en la tarjeta (siguen en «Mi perfil»).
- No obliga a crear cuenta ni a dar correo.
- No cambia el popup de avisos ni la ficha del torneo.
- No muestra nada nuevo de Golf Directo.

**Para aprobarla:** pon la etiqueta `aprobada` en el issue (o `rechazada`). Tus comentarios mandan sobre este texto.
