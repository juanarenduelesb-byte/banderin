# 03 · Producto (lo que puede hacer un usuario hoy)

- **Lista de torneos** con buscador y filtros: fecha (hoy, este finde, este mes), comunidad, provincia, cerca de mí, categoría.
- **Estado de inscripción** en cada torneo: abierta, cierra pronto, cerrada, con la fecha de cierre.
- **Ficha del torneo** con enlace a la fuente («Inscribirme en golfdirecto.com», NextCaddy…) y fuente visible. En los torneos por parejas (no juveniles ni profesionales, con inscripción no cerrada) sale «¿Te falta pareja?», que abre Banderín Social con el torneo ya elegido (P-002, 31/12/2026).
- **Mapa** de torneos.
- **Perfil de jugador** (en el navegador o en la cuenta): sexo, año de nacimiento, hándicap, federación, clubes →
  cada torneo dice si **encaja contigo** (socios, edad, sexo, hándicap máximo publicado, federados). El atajo «Encajan conmigo» sale siempre: sin sexo ni año en el perfil abre dos preguntas (sexo y año), guarda el perfil y dice cuántos quedan y qué se ha quitado (P-001, 24/12/2026).
- **Seguir** provincias, clubes y torneos → **avisos por correo** (como mucho uno al día).
- **Calendarios** .ics por provincia, comunidad y club para Apple, Google u Outlook.
- **Páginas para buscadores** por comunidad y provincia (`/torneos-golf/`) y versión en inglés (`/en/`).
- **Banderín Social**: perfil, amistades, partidas («busco pareja/partida»), mensajes, con avisos por correo.
- Sello de la portada: «Comprobado {día} · {n} torneos».

**Lo que no hay** (y está prohibido por el acuerdo con Golf Directo): resultados, jugadores, precios de Golf Directo.

**Ideas guardadas** → `agentes/propuestas/` (las crea el agente estratega). Publicada: P-001 «Encajan conmigo» con dos preguntas (issue #9, construida el 24/12/2026). Publicada: P-002 «¿Te falta pareja?» en la ficha de torneos por parejas (issue #12, construida el 31/12/2026; sin el recuento de quién busca pareja, que necesita una función pública nueva en Supabase).
