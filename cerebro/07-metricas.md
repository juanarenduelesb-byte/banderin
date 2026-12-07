# 07 · Métricas

**Métrica norte:** suscriptores activos a los avisos (tabla `suscriptores`, `estado='activo'`, D1).

| Métrica | Dónde se mide | Línea base | Fecha |
|---|---|---|---|
| Suscriptores activos | D1 `suscriptores` | 14 (11 reales + 3 pruebas de Juan) | 7/12/2026 |
| Altas pendientes de confirmar | D1 | 3 (caducan a los 7 días) | 7/12/2026 |
| Suscriptores con perfil | D1 `perfil IS NOT NULL` | 4 (1 real) | 7/12/2026 |
| Cuentas de usuario | Supabase → Authentication | [POR CONFIRMAR] | — |
| Torneos próximos | `site/data.js` | 1.195 (Federación Valenciana pasa de 7 a 127) | 7/12/2026 |
| Torneos sin provincia | `site/data.js` (`prov` vacío) | 18 | 7/12/2026 |
| Correos de aviso enviados al día | D1 `enviados` (suscriptor × día) | 5–11 (54 en la semana) | 30/11–6/12/2026 |
| Visitas a la web | Cloudflare Web Analytics | [POR CONFIRMAR] (falta token de lectura) | — |
| Seguidores Instagram, alcance por reel | Metricool | [POR CONFIRMAR] (Metricool sin redes conectadas, 30/11) | — |

**Cómo se calcula cada semana:** lo hace el agente analista (`agentes/equipo/analista.md`) y lo deja en `agentes/historico/semanas/`.
