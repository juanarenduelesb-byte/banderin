# Memoria · Estratega de producto

Lecciones que este agente ha aprendido. Formato: `- AAAA-MM-DD · lección · origen`. Máximo 40; fusiona las parecidas.

## Lecciones

- 2026-11-27 · Juan quiere ideas de otros deportes adaptadas al golf, planteadas para aprobar; solo se construye con su ok · D-015
- 2026-12-03 · Las condiciones de los torneos están en `sex`, `cat` (Juvenil/Senior) y `cond` (priv, fed, edadMax); `cond.hcp` no viene en ningún torneo: no propongas nada que dependa del hándicap máximo publicado · P-001
- 2026-12-03 · Para contar datos de la web: `node` con `new Function("window",fs.readFileSync("site/data.js"))(w)` y usar `w.TORNEOS` · P-001
- 2026-12-10 · El uso de Social se cuenta en Supabase (proyecto `banderin`, id jdyawzbvxucamibbqdzg) con `execute_sql`: `social_partidas` (tipo partida/torneo) y `social_perfiles`; solo recuentos, nunca datos personales · P-002
- 2026-12-10 · Antes de proponer algo, busca si ya existe en otra parte de la web (Social ya tenía «busca pareja»): a menudo el problema no es la función sino dónde está · P-002
- 2026-12-17 · Correos de avisos: prueba local con `D1_SQLITE=<sqlite con db/schema.sql>` y `BREVO_API_URL` apuntando a un servidor falso; el token de confirmación de Python debe coincidir con `confirmToken` de lib/avisos.js (compruébalo con node). Sin `sqlite3` en el sistema: usa `python3 -c sqlite3…executescript` · recordatorio D-021
- 2026-12-17 · Los cambios en `pipeline/avisos.py` no se ven hasta la siguiente actualización (3 al día): revisa el paso «Avisos por correo» de esa ejecución el jueves siguiente · recordatorio D-021
- 2026-12-24 · Antes de construir, comprueba en el código lo que la propuesta da por hecho: P-001 decía que el atajo «no hacía nada» y en realidad estaba oculto sin perfil. Prueba con Playwright sirviendo `site/` con `python3 -m http.server` (el 404 de `/api/estado` es normal en local) y luego en banderin.es · P-001
- 2026-12-24 · Tarjetas sobre fondo `--glass2`: pon `color:var(--ink)` explícito; heredan el texto claro del fondo verde y no se leen. Cifras: `toLocaleString('es')` no pone punto en 4 cifras; formatea a mano · P-001
- 2026-12-31 · `social_partidas` solo se lee con cuenta (RLS a `authenticated`) y `social_escaparate` no trae `torneo_url` y corta en 12: cualquier recuento público de Social necesita una función nueva en Supabase; no lo prometas como «S» · P-002
- 2026-12-31 · En la web, la lista de torneos está en `/#lista` (no `#torneos`); en móvil la ficha es `openModal(i)` (`#mdetail`) y en escritorio `select(i)` (`#detail`). Cierra antes el aviso de cookies («Rechazar») para las capturas · P-002
