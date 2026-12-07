# Memoria · Operaciones (vigilante)

Lecciones que este agente ha aprendido. Formato: `- AAAA-MM-DD · lección · origen`. Máximo 40; fusiona las parecidas.

## Lecciones

- 2026-11-27 · Si los avisos salen «0 correos enviados» con muchas novedades, mira primero cuántos torneos tienen provincia: sin provincia no coinciden con lo que sigue la gente · fallo del 27/11
- 2026-11-27 · El robots.txt de la RFEG no deja leer su directorio de clubes; la ubicación sale de pipeline/datos/club_ubicacion.json · D-011
- 2026-11-27 · En estas sesiones `gh` no puede usar GraphQL: usa la API REST (`gh api repos/juanarenduelesb-byte/banderin/...`) para lanzar workflows y leer ejecuciones · sesión del 27/11
- 2026-11-27 · El permiso escrito de Golf Directo en pipeline/red.py caduca el 3/12/2026: antes, comprueba que su robots.txt permite a BanderinBot /api/v2/public/tournament/last y /api/v2/public/club · D-010
- 2026-11-30 · En las ejecuciones programadas WebFetch puede no estar autorizado (PROVENANCE_REQUIRED) y no hay alternativa legal (nada de curl): si toca comprobar robots.txt de Golf Directo, pregúntalo en PREGUNTAS.md con días de margen · ejecución del 30/11
- 2026-11-30 · El % sin coordenadas sube cuando salen torneos pasados aunque el número no cambie: mira el número absoluto antes de buscar una regresión · ejecución del 30/11
- 2026-12-03 · salud.yml solo cierra el issue «incidencia» con código 0: si quedan 🟡 tras arreglar el 🔴, ciérralo tú con la causa · issue #4
- 2026-12-07 · Sin WebFetch, el robots.txt de Golf Directo se comprueba por los hechos: red.py lo aplica en cada actualización; si el log de «actualizar» no trae «AVISO: Golf Directo no se ha leído» y hay 0 congelados, nos deja · issue #10
