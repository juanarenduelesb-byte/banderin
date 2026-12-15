# Memoria · Posicionamiento en Google

Lecciones que este agente ha aprendido. Formato: `- AAAA-MM-DD · lección · origen`. Máximo 40; fusiona las parecidas.

## Lecciones
- 2026-12-01 · `validar.sh` sale con código 1 también con solo avisos 🟡 (comprobar.py devuelve 1 y `set -e` corta): compruébalo en main con `git stash` antes de culpar a tu cambio; si falla igual, sube a rama + PR borrador y pregunta. · PR #8
- 2026-12-01 · Comprobador rápido de páginas SEO (títulos duplicados, JSON-LD, enlaces internos rotos, precio junto a golfdirecto.com): rehacerlo en scratchpad en 20 líneas; hoy 0 errores, 41 títulos >60 car. en comunidad/provincia (pendiente: usar fit() de seo.py). · revisión 1/12
- 2026-12-01 · Páginas de fin de semana: vacías en noindex con próximos torneos y fuera del sitemap; mismo cálculo de finde que app.js (sábado próximo; domingo cuenta el sábado de ayer). · PR #8
- 2026-12-15 · El clon llega superficial (shallow) y en HEAD suelto: `git checkout main` y, para recuperar una PR vieja, aplica solo su diff de `pipeline/seo.py` (las páginas se regeneran); no hay base común para rebase. · PR #8
- 2026-12-15 · Páginas de temporada (TEMPORADAS en seo.py): ventana de fechas + palabras en el nombre; el rango del texto se calcula con los torneos reales (los «de Navidad» caen antes de la ventana). Comunidad con <3 no se genera; España con <3, noindex. Para puentes, añade una entrada a TEMPORADAS. · Navidad
