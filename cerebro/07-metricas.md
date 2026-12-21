# 07 · Métricas

**Métrica norte: cuentas de la app** (Supabase `auth.users`, solo recuento; conector de Supabase). Decidida por el analista el 21/12/2026 (D-020, D-021; ver D-016). Meta: **130 el 15/3/2027** (techo 150); controles 68 el 31/12, 90 el 31/1 y 115 el 28/2.

Secundaria: «golfistas con Banderín» = cuentas + suscriptores activos (D-021). Se suma sin cruzar: cruzar por correo exigiría sacar los correos, así que puede haber solapamiento.

| Métrica | Dónde se mide | Valor | Fecha |
|---|---|---|---|
| **Cuentas de la app** (norte) | Supabase `auth.users` | 66 (+8 en la semana; pruebas de Juan [POR CONFIRMAR]) | 21/12/2026 |
| Golfistas con Banderín (suma, con solapamiento) | cuentas + suscriptores | 83 | 21/12/2026 |
| Suscriptores activos | D1 `suscriptores` | 17 (14 reales + 3 pruebas de Juan) | 21/12/2026 |
| Altas pendientes de confirmar | D1 | 0 (recordatorio a las 24 h desde el 17/12) | 21/12/2026 |
| Suscriptores con perfil | D1 `perfil IS NOT NULL` | 4 (1 real) | 21/12/2026 |
| Perfiles de Social · partidas | Supabase `social_perfiles` · `social_partidas` | 44 · 14 (2 en la semana) | 21/12/2026 |
| Seguidores de Instagram | Metricool IGEV01 (marca 8917931) | 66 (+8 desde el 14/12); metas 90 · 160 · 240 · 300 | 19/12/2026 |
| Alcance de Instagram (suma diaria) | Metricool IGEV06 | 636 del 14 al 19/12 (45 la semana anterior) | 19/12/2026 |
| Clics de Google (28 días) | Search Console (`agentes/historico/gsc.json`) | 234 (16/11–13/12); metas 330 el 31/1 y 450 el 15/3 | 15/12/2026 |
| Torneos próximos | `site/data.js` | 1.318 (Golf Directo 1.046, 79 %) | 20/12/2026 |
| Torneos sin provincia | `site/data.js` (`prov` vacío) | 20 | 20/12/2026 |
| Correos de aviso (suscriptor × día) | D1 `enviados` | 79 en la semana (70 la anterior) | 14/12–20/12/2026 |
| Visitas a la web | Cloudflare Web Analytics | sin dato (falta token de lectura: Juan) | — |
| Descargas de la app | App Store Connect | sin dato (falta clave en Expo: Juan) | — |

**Ojo:**
- `last_sign_in_at` de Supabase no mide uso (solo cambia al iniciar sesión). Para «cuentas activas» hace falta un registro de actividad propio.
- Search Console no se lee solo: el flujo sale en verde sin credenciales (desde el 21/12 lo avisa). El dato de clics es del 15/12, leído a mano.
- Metricool ya no da clics de la bio (métrica retirada por Instagram).

**Cómo se calcula cada semana:** lo hace el agente analista (`agentes/equipo/analista.md`) y lo deja en `agentes/historico/semanas/`.
