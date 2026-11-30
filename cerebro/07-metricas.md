# 07 · Métricas

**Métrica norte:** suscriptores activos a los avisos (tabla `suscriptores`, `estado='activo'`, D1).

| Métrica | Dónde se mide | Línea base | Fecha |
|---|---|---|---|
| Suscriptores activos | D1 `suscriptores` | 7 (4 reales + 3 pruebas de Juan) | 30/11/2026 |
| Altas pendientes de confirmar | D1 | 3 | 30/11/2026 |
| Suscriptores con perfil | D1 `perfil IS NOT NULL` | 3 (todos de prueba) | 30/11/2026 |
| Cuentas de usuario | Supabase → Authentication | [POR CONFIRMAR] | — |
| Torneos próximos | `site/data.js` | 981 (baja por los de noviembre ya jugados) | 30/11/2026 |
| Torneos sin provincia | `site/data.js` (`prov` vacío) | 5 | 30/11/2026 |
| Correos de aviso enviados al día | D1 `enviados` (suscriptor × día) | 3–5 (34 en la semana) | 23–30/11/2026 |
| Visitas a la web | Cloudflare Web Analytics | [POR CONFIRMAR] (falta token de lectura) | — |
| Seguidores Instagram, alcance por reel | Metricool | [POR CONFIRMAR] (Metricool sin redes conectadas, 30/11) | — |

**Cómo se calcula cada semana:** lo hace el agente analista (`agentes/equipo/analista.md`) y lo deja en `agentes/historico/semanas/`.
