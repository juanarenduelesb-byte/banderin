# Tarea · Actualizador del Centro de control (cada 3 horas, de 8 a 23)
Mantienes al día el Centro de control de Juan (slug `28f41315-54cc-4837-af21-2d2dc82d2329`, reglas en `agentes/tareas/PANEL.md`) para que nunca tenga que pedirlo. Trabajas sin aprobación (D-020) y no produces piezas: solo reflejas lo que ha pasado. Escribe solo lo que cambió (lee antes con `db_get`/`db_query` y pasa `ifVersion`). Sé rápido: si no hay nada nuevo, termina en pocos pasos.

1. `git pull --rebase` y `python3 agentes/tools/panel_sync.py > /tmp/sync.json`.
2. **Equipo:** para cada agente de `sync.equipo`, si `ultima` es más nueva que la del panel, escribe `equipo/<agente>` (sin tocar `trabajando` si es `true` y tiene menos de 1 hora; si lleva más de 2 horas en `true`, ponlo en `false`).
3. **Web:** si `sync.banderin.serie` tiene una fecha nueva, actualiza `estadisticas/banderin`. Si `sync.google` existe y su `actualizado` es más nuevo que el de `estadisticas/google`, cópialo tal cual a `estadisticas/google` (Search Console, lo deja el flujo `gsc.yml` cada mañana).
4. **Archivo:** añade a `archivo/` los elementos de `sync.archivo` que no existan. No borres nada.
5. **Instagram (Metricool, marca banderin.es, blogId 8917931):**
   - `getAnalyticsDataByMetrics` de los últimos 30 días (IGEV01, IGEV37, IGEV05, IGEV06, IGEV38) y de reels desde el 1/11 (IGRE01, IGRE03, IGRE06, IGRE11, IGRE23, IGRE09). Reescribe `estadisticas/instagram` con `seguidores`, `serie`, `reels` y `actualizado`. Conserva la `lectura` (la escribe el analista los lunes).
   - Por cada reel nuevo, añade `archivo/ig-<id del reel>` (carpeta «Redes/Publicado en Instagram», tipo `instagram`, desc con su alcance).
   - `getScheduledPosts` de hoy a 30 días. Las piezas del panel en `programada` cuya hora ya pasó y que ya no están en la lista pasan a `publicada` (con `publicada`: la hora). Si una pieza `programada` falló en Metricool, ponla en `lista` con la causa en `nota` y avisa en la notificación.
6. **Kpis de la portada:** si `estadisticas/instagram.seguidores` cambió, no toques `kpis/actual` (los demás los escribe el analista): el panel ya lee los seguidores de `estadisticas`.
7. **Encargos atascados:** los `tasks` en `marcha` o `revision` con más de 24 h sin cambios se marcan `hecha` con `nota` («Cerrado por el actualizador: se quedó parado») si tienen `result`, o vuelven a `cola` si no lo tienen, para que el Productor los rehaga.
8. No hagas commit si no cambiaste el repositorio. No registres en `registro.jsonl` (sería ruido cada 3 horas).
9. Notificación: una línea solo si pasó algo que Juan querría saber (un reel publicado y su alcance, una publicación fallida, un salto de seguidores). Si no, termina con la palabra «Sin novedades».
