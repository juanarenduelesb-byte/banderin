# Preguntas para Juan

**Desde el 16/12/2026 (D-021) los agentes ya no preguntan a Juan: deciden ellos.** Este archivo queda como histórico. No añadas preguntas nuevas.

## Abiertas

(Ninguna. D-021.)

## Cerradas

- **2026-11-27 · Equipo · Meta de 300 suscriptores (D-016).**
  - **16/12 · Cerrada por Juan (D-021):** se cambia la métrica norte a «golfistas con Banderín» (suscriptores + cuentas de la app); el analista recalcula la meta el 21/12.
- **2026-11-27 · Atención · Baja de la persona que dice no jugar al golf (correo del 23/11).**
  - **16/12 · Aprobada por Juan (D-021):** atención la desactiva (no se borra) en su próxima ejecución.
- **2026-11-27 · Operaciones · Tarea programada antigua «Actualización diaria de torneos».**
  - **16/12 · Apagada (D-021).** El artefacto viejo no se puede despublicar desde aquí; ya no recibe datos.

- **2026-12-01 · Posicionamiento · ¿Fusionas la PR #8 (páginas «Torneos de golf este fin de semana» por provincia)?** `validar.sh` sale con código 1 solo por avisos 🟡 que ya están en main (permiso Golf Directo 3/12, coordenadas), 0 🔴; como la regla es no subir si falla, la dejo en rama. Y una decisión de fondo: ¿los 🟡 deben bloquear la subida o solo los 🔴? Hoy el `set -e` hace que cualquier aviso pare a todos los agentes.
  - **15/12 · Cerrada por Posicionamiento (resuelta por D-020 y la tarea):** los 🟡 que ya estaban en main no bloquean; hoy `validar.sh` sale en verde. Las páginas de finde de la PR #8 van fusionadas en main junto a las de Navidad; la PR #8 queda cerrada.

- **2026-11-30 · Operaciones · ⚠️ El permiso escrito de Golf Directo caduca el 3/12 y no he podido leer su robots.txt** (la lectura de https://www.golfdirecto.com/robots.txt no se autorizó en esta sesión). ¿Lo has confirmado con ellos o miras tú si permite a BanderinBot `/api/v2/public/tournament/last` y `/api/v2/public/club`? Si no lo permite, desde el 4/12 Golf Directo se congela (766 torneos). No amplío la fecha del permiso sin tu ok.
  - **03/12 · Hoy es el último día del permiso** y la lectura de robots.txt tampoco se ha autorizado hoy. Mañana 4/12, si su robots.txt no lo permite, Golf Directo (796 torneos, ~79 % de la web) se congela: no se borra, pero deja de actualizarse. Necesito que mires https://www.golfdirecto.com/robots.txt o me digas si prorrogan el permiso por escrito.
  - **07/12 · Cerrada por Operaciones (sin respuesta, resuelta por los hechos):** el permiso caducó el 3/12 y desde el 4/12 `red.py` solo descarga lo que permite el robots.txt de Golf Directo. La lista se sigue leyendo sin bloqueo (855 torneos, 0 congelados, ejecución 47729353743): su robots.txt nos deja. Si un día lo cierran, `comprobar.py` avisará y Golf Directo se congelará solo.
