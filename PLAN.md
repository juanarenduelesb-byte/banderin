# Banderín para iPhone: plan por fases

Revisado el 1 de diciembre de 2026, comparando la app con el repositorio y con banderin.es.

## Lo que la app ya tiene (hecho el 24 de noviembre)

- Navegación: Inicio · Explorar · Crear · Partidas · Perfil.
- La misma cuenta que banderin.es: perfil, seguidos, guardados, borrar la cuenta y descargar los datos.
- Banderín Social:
  - partidas, publicar partida y apuntarse;
  - solicitudes, chat de la partida, amigos y perfiles con foto;
  - bloquear y denunciar.
- Notificaciones de favoritos y partidas, y el iPhone ya registrado para recibir avisos.
- Manifiesto de privacidad y notas para la App Store (`APP-STORE.md`).

## Fase 1: ponerse al día con la web (hecha el 1 de diciembre)

- [x] Fuera la sección de **Resultados** y el contador de «Jugados», como en la web. «Siguiendo» ocupa su lugar en el perfil.
- [x] **Golf Directo**:
  - etiqueta «golfdirecto.com» en la lista y en las tarjetas;
  - «Fuente: golfdirecto.com» en la ficha;
  - botón «Inscribirme en golfdirecto.com» o «Ver en golfdirecto.com»;
  - sin precios.
- [x] **Precio por jugador** en Social: obligatorio al publicar (0 = sin coste). Se ve en la lista, en las tarjetas, en la ficha de la partida y en «Ahora buscan compañeros».
- [x] La app ya no descarga `pasados.js`: medio mega menos en cada arranque.

## Fase 2: juego en directo y tarjetas de campo (hecha el 1 de diciembre)

- [x] Motor de las 12 modalidades traducido de `juego.js`. Comprobado con 600 partidas al azar: mismo resultado exacto que la web.
- [x] «Juego en directo» dentro de cada partida de Social, para quien organiza y los aceptados.
- [x] Pantallas:
  - un hoyo por pantalla con + y − grandes, tira de los 18 hoyos y marcador en vivo;
  - tarjeta de ida y vuelta;
  - final con quién paga, destacados e imagen 1080×1350 para compartir;
  - enlace en directo y «Terminar y guardar».
- [x] Mientras juegas, la pantalla no se apaga y se oculta la barra de abajo.
- [x] Sincronizado con la web: mismas tablas (`social_juegos`, `social_golpes`). Los golpes de los demás llegan cada 5 segundos.
- [x] Tarjetas de los campos:
  - buscador sobre `tarjetas.json` y las tarjetas confirmadas por jugadores;
  - carga automática por el nombre del club;
  - barras con slope y valor de campo, hándicap de campo calculado;
  - 9 hoyos a dos vueltas;
  - proponer una tarjeta.
- [x] «Partidas jugadas» en el perfil.
- [x] Partida de ejemplo para probar sin guardar nada (en Partidas).
- [ ] Probar con dos cuentas reales a la vez (app y web), apuntando golpes en la misma partida.

Lo que hace la web, como referencia:

En la web desde el 29 y 30 de noviembre (`site/social/juego.js`, `db/migracion-2026-11-29-juego.sql` y `-tarjetas.sql`, `site/data/tarjetas.json`):

- Empezar el juego dentro de una partida de Social.
- 12 modalidades con hándicap: Stableford, Medal, Match play, Nassau, Skins, Sixes, Sindicato, Mejor bola, Mejor y peor, Suma y mejor, Stableford por parejas…
- Elegir el campo y las barras de cada jugador, con hándicap de juego calculado con el slope y el valor de campo.
- Tarjetas de unos 400 campos (par, hándicap y metros de cada hoyo). Se pueden ajustar y proponer cambios.
- Un hoyo por pantalla con botones grandes de + y −, al estilo de Hole19 y 18Birdies. Marcador en vivo para todos.
- Final con tarjeta, imagen para compartir en Instagram o WhatsApp, enlace en directo y partidas jugadas en el perfil.

## Fase 3: pulido de experiencia (hecha el 1 de diciembre)

- [x] **Perfil al estilo Instagram:**
  - nombre arriba con el engranaje de Ajustes;
  - foto con aro dorado y cifras de partidas, favoritos y siguiendo;
  - botones «Editar perfil» y «Perfil de golfista»;
  - pestañas Partidas · Favoritos · Siguiendo, con «Partidas jugadas» dentro de Partidas.
- [x] **Ajustes** en su propia pantalla, por grupos: Tu cuenta, Avisos e Información.
- [x] **Explorar** con selector flotante Lista · Mapa · **Calendario**. El calendario es mensual, colorea cada día según cuántos torneos hay, y al tocar un día salen sus torneos.
- [x] Los filtros se quedan como pastillas con menú, que ya funcionaban bien.
- [ ] Comprobar en el iPhone el retraso de los toques que se ve en el simulador.

## Fase 4: App Store

- Cuenta de Apple Developer de pago (99 €/año): avisos push desde el servidor, TestFlight y publicación.
- Seguir `APP-STORE.md`: ficha, capturas, privacidad, edad 16+ y cuenta de prueba para la revisión.
