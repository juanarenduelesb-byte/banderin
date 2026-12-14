# 07 · Métricas

**Métrica norte:** suscriptores activos a los avisos (tabla `suscriptores`, `estado='activo'`, D1).

| Métrica | Dónde se mide | Línea base | Fecha |
|---|---|---|---|
| Suscriptores activos | D1 `suscriptores` | 15 (12 reales + 3 pruebas de Juan) | 14/12/2026 |
| Altas pendientes de confirmar | D1 | 0 (caducan a los 7 días; 6 perdidas en dos semanas) | 14/12/2026 |
| Suscriptores con perfil | D1 `perfil IS NOT NULL` | 4 (1 real) | 14/12/2026 |
| Cuentas de usuario (app) | Supabase `auth.users` (solo recuento; conector de Supabase) | 58 (41 del 2 al 4/12; 5 en la semana; pruebas de Juan [POR CONFIRMAR]) | 14/12/2026 |
| Perfiles de Social · partidas | Supabase `social_perfiles` · `social_partidas` | 38 · 12 (4 en la semana) | 14/12/2026 |
| Torneos próximos | `site/data.js` | 1.299 (Golf Directo 1.004, 77 %) | 14/12/2026 |
| Torneos sin provincia | `site/data.js` (`prov` vacío) | 18 | 14/12/2026 |
| Correos de aviso enviados al día | D1 `enviados` (suscriptor × día) | 8–13 (70 en la semana) | 7/12–13/12/2026 |
| Visitas a la web | Cloudflare Web Analytics | [POR CONFIRMAR] (falta token de lectura) | — |
| Seguidores Instagram, alcance por reel | Metricool | [POR CONFIRMAR] (Metricool sin redes conectadas, 14/12) | — |

**Ojo:** `last_sign_in_at` de Supabase no mide uso (solo cambia al iniciar sesión). La métrica norte no incluye las cuentas de la app: propuesta de cambio en W51.

**Cómo se calcula cada semana:** lo hace el agente analista (`agentes/equipo/analista.md`) y lo deja en `agentes/historico/semanas/`.
