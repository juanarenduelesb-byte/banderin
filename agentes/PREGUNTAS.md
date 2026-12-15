# Preguntas para Juan

Los agentes apuntan aquí lo que necesitan que decidas. Contesta debajo de cada una (o en el chat con Claude) y el agente la cierra.

## Abiertas

- **2026-11-27 · Equipo · ¿Confirmas la meta de 300 suscriptores activos a los avisos antes del 1/03/2027?** (D-016). Si prefieres otra cifra o fecha, escríbela aquí.
- **2026-11-27 · Atención · Hay una persona apuntada a los avisos que dice que no juega al golf (correo del 23/11).** ¿La damos de baja a mano? (Ningún agente borra datos sin tu ok.)

- **2026-11-27 · Operaciones · ⚠️ Sigue activa la tarea programada antigua «Banderín · Actualización diaria de torneos» (cada día 06:43).** Publica data.js y pasados.js en el artefacto antiguo de Claude (TgbwqcaWny4B6eFzii2jRi) con los scripts viejos, que leen fichas de Golf Directo y pueden mostrar precios y resultados: eso choca con el acuerdo con Golf Directo, y ya no hace falta porque la web real se actualiza sola. **Recomendación: desactivarla** (claude.ai → Tareas programadas) y despublicar o dejar de compartir ese artefacto. Dímelo y lo apago yo.

## Cerradas

- **2026-12-01 · Posicionamiento · ¿Fusionas la PR #8 (páginas «Torneos de golf este fin de semana» por provincia)?** `validar.sh` sale con código 1 solo por avisos 🟡 que ya están en main (permiso Golf Directo 3/12, coordenadas), 0 🔴; como la regla es no subir si falla, la dejo en rama. Y una decisión de fondo: ¿los 🟡 deben bloquear la subida o solo los 🔴? Hoy el `set -e` hace que cualquier aviso pare a todos los agentes.
  - **15/12 · Cerrada por Posicionamiento (resuelta por D-020 y la tarea):** los 🟡 que ya estaban en main no bloquean; hoy `validar.sh` sale en verde. Las páginas de finde de la PR #8 van fusionadas en main junto a las de Navidad; la PR #8 queda cerrada.

- **2026-11-30 · Operaciones · ⚠️ El permiso escrito de Golf Directo caduca el 3/12 y no he podido leer su robots.txt** (la lectura de https://www.golfdirecto.com/robots.txt no se autorizó en esta sesión). ¿Lo has confirmado con ellos o miras tú si permite a BanderinBot `/api/v2/public/tournament/last` y `/api/v2/public/club`? Si no lo permite, desde el 4/12 Golf Directo se congela (766 torneos). No amplío la fecha del permiso sin tu ok.
  - **03/12 · Hoy es el último día del permiso** y la lectura de robots.txt tampoco se ha autorizado hoy. Mañana 4/12, si su robots.txt no lo permite, Golf Directo (796 torneos, ~79 % de la web) se congela: no se borra, pero deja de actualizarse. Necesito que mires https://www.golfdirecto.com/robots.txt o me digas si prorrogan el permiso por escrito.
  - **07/12 · Cerrada por Operaciones (sin respuesta, resuelta por los hechos):** el permiso caducó el 3/12 y desde el 4/12 `red.py` solo descarga lo que permite el robots.txt de Golf Directo. La lista se sigue leyendo sin bloqueo (855 torneos, 0 congelados, ejecución 47729353743): su robots.txt nos deja. Si un día lo cierran, `comprobar.py` avisará y Golf Directo se congelará solo.
