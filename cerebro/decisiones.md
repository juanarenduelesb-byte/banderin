# Registro de decisiones

Formato: D-número · fecha · decisión · motivo · estado. Solo Juan aprueba una decisión; un agente puede proponerla.

- **D-001 · 11/2026 · Web estática en Cloudflare Pages + datos generados por GitHub Actions.** Coste cero y sin servidor. Aprobada.
- **D-002 · 11/2026 · Respetar siempre robots.txt y no suplantar navegadores.** Ética y riesgo legal. Aprobada.
- **D-003 · 18/11/2026 · Avisos por correo con doble confirmación (D1 + Brevo).** RGPD. Aprobada.
- **D-004 · 23/11/2026 · Repositorios públicos con licencia (Actions gratis).** Se acabaron los minutos privados. Aprobada.
- **D-005 · 24/11/2026 · Actualización tres veces al día con programador en Cloudflare.** GitHub retrasa sus tareas. Aprobada.
- **D-006 · 25/11/2026 · Congelar los torneos de Golf Directo (no quitarlos) mientras no se pueda leer.** Juan. Aprobada.
- **D-007 · 25/11/2026 · El sello de portada muestra el número total de torneos.** Juan. Aprobada.
- **D-008 · 26/11/2026 · Contacto de la web: juanarenduelesb@gmail.com.** Juan. Aprobada.
- **D-009 · 26/11/2026 · Condiciones de Golf Directo:** «golfdirecto.com» visible junto al nombre, solo lista y fechas, sin precios, jugadores ni resultados; se quita la sección de resultados. Aprobada y aplicada.
- **D-010 · 26/11/2026 · Golf Directo autoriza el bot (Griñón, 11:10).** Permiso escrito en `red.py` hasta el 3/12/2026. Aprobada.
- **D-011 · 27/11/2026 · Ubicación de clubes desde `club_ubicacion.json`** porque el robots.txt de la RFEG no deja leer su directorio. Aprobada (arreglo del fallo de avisos).
- **D-012 · 27/11/2026 · Redes: una pieza al día, publicada sola sin revisión de Juan**, con controles automáticos. Juan. Aprobada.
- **D-013 · 27/11/2026 · Equipo de 7 agentes autónomos** (operaciones, redes, posicionamiento, analista, comercial, atención, estratega) con reglas, habilidades, memoria e histórico en `agentes/`. Juan. Aprobada.
- **D-014 · 27/11/2026 · Ningún agente escribe a terceros ni borra datos de usuarios.** Borradores y propuestas; Juan envía y aprueba. Aprobada.
- **D-015 · 27/11/2026 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan** (etiqueta `aprobada` en la propuesta). Juan. Aprobada.
- **D-016 · 27/11/2026 · Meta: 300 suscriptores activos antes del 1/03/2027.** Propuesta; [POR CONFIRMAR por Juan].
- **D-017 · 28/11/2026 · La oficina trabaja con autonomía alta.** Los agentes deciden tono, formato, enfoque, datos y fechas sin preguntar y lo dicen en «He decidido». Si Calidad no lo aprueba, el agente lo rehace sin preguntar hasta que Calidad lo dé por bueno (tope de seguridad: 8 rondas); lo que Calidad aprueba de riesgo bajo o medio queda aprobado por el equipo. Juan solo da el OK en lo de riesgo alto, en lo que no pasa Calidad tras 8 rondas y en lo que solo él puede saber. Sigue en pie D-014: nada sale a terceros sin Juan. Juan. Aprobada.
- **D-018 · 28/11/2026 · Las piezas para Instagram de Banderín se programan solas en Metricool.** Lo que aprueba Calidad (o Juan) lo programa el Productor a la mejor hora, como mucho una pieza al día y siempre con al menos 12 horas de margen para que Juan pueda quitarla en Metricool. Solo Instagram de Banderín: correos, mensajes, pagos y cualquier otra red siguen necesitando a Juan (D-014). Juan. Aprobada.
- **D-019 · 29/11/2026 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo.** Base: OpenStreetMap (ODbL, se cita «© colaboradores de OpenStreetMap»), `pipeline/tarjetas.py` → `site/data/tarjetas.json`, cada lunes (`.github/workflows/tarjetas.yml`). La RFEG no se lee (robots.txt). Los jugadores ajustan la tarjeta en la partida y la proponen (`social_tarjetas`); pasa a ser de todos cuando dos jugadores proponen la misma o Juan marca «aprobada» en Supabase. Decidido por Claude con autonomía (D-017); Juan puede cambiar a «solo con su aprobación».
  - 29/11: además, 43 tarjetas sacadas a mano de fuentes públicas (sobre todo GolfPass; San Roque, de las tablas del club) para los campos con más torneos, con slope y VC de cada barra (`pipeline/datos/tarjetas_club_fuente.py` → `pipeline/tarjetas_club.py`). Mandan sobre OpenStreetMap. Cada una guarda su `url`. La partida calcula el hándicap de campo con índice × slope / 113 + (VC − par).
- **D-020 · 15/12/2026 · Autonomía total: la oficina trabaja sola, sin el ok de Juan.** Juan: «que no necesiten mi okay, que lo hagan todo de forma autónoma y que se vayan mejorando». Sustituye a D-015 y a la parte de D-014 que pedía su aprobación. Desde hoy:
  - Estratega: propone el jueves y construye el jueves siguiente la propuesta abierta más antigua sin etiqueta `rechazada` (Juan puede pararla poniéndole esa etiqueta; no hace falta `aprobada`).
  - Posicionamiento, operaciones y desarrollo: fusionan sus cambios si `validar.sh` sale en verde, sin esperar a nadie.
  - Productor: lo que aprueba Calidad queda hecho y se programa en Instagram; no pasa por «Para tu OK». El margen de 12 h de D-018 deja de ser obligatorio: basta con programar antes de la hora.
  - Nadie para el trabajo esperando a Juan: si hay que decidir, decide el agente la opción más prudente, lo anota en «He decidido» y sigue. En «Te esperan» solo va lo que necesita la cuenta o la firma de Juan.
  - Analista: cada lunes aplica él mismo las mejoras al equipo (tareas, habilidades, memorias, niveles dentro del tope) y elige la métrica norte.
  - Red de seguridad: todo cambio pasa por `validar.sh`; si la salud de la web falla tras un cambio, el agente que lo hizo lo revierte y baja a A1.
  - Lo que no cambia (CLAUDE.md, no negociable): nadie escribe a terceros (correos y mensajes siguen como borradores; solo sale Instagram de Banderín), nadie gasta dinero, borra datos de usuarios ni toca secretos, el acuerdo con Golf Directo y robots.txt. Aprobada por Juan.
