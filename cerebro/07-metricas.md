# 07 · Métricas

**Métrica norte: cuentas de la app** (Supabase `auth.users`, solo recuento; conector de Supabase). Decidida por el analista el 21/12/2026 (D-020, D-021; ver D-016). Meta: **130 el 15/3/2027** (techo 150); controles 68 el 31/12, 90 el 31/1 y 115 el 28/2.

Secundaria: «golfistas con Banderín» = cuentas + suscriptores activos (D-021). Se suma sin cruzar: cruzar por correo exigiría sacar los correos, así que puede haber solapamiento.

| Métrica | Dónde se mide | Valor | Fecha |
|---|---|---|---|
| **Cuentas de la app** (norte) | Supabase `auth.users` | 69 (+3 en la semana, todas el 24/12; control del 31/12 cumplido; pruebas de Juan [POR CONFIRMAR]) | 28/12/2026 |
| Golfistas con Banderín (suma, con solapamiento) | cuentas + suscriptores | 88 | 28/12/2026 |
| Suscriptores activos | D1 `suscriptores` | 19 (16 reales + 3 pruebas de Juan) | 28/12/2026 |
| Altas pendientes de confirmar | D1 | 1 (24/12) | 28/12/2026 |
| Suscriptores con perfil | D1 `perfil IS NOT NULL` | 4 (1 real; P-001 publicada el 24/12) | 28/12/2026 |
| Perfiles de Social · partidas | Supabase `social_perfiles` · `social_partidas` | 46 · 14 (0 en la semana) | 28/12/2026 |
| Seguidores de Instagram | Metricool IGEV01 (marca 8917931) | 75 (+9 desde el 19/12); metas 90 · 160 · 240 · 300 | 26/12/2026 |
| Alcance de Instagram (suma diaria) | Metricool IGEV06 | 723 del 21 al 26/12 (1.245 del 14 al 20/12) | 26/12/2026 |
| Clics de Google (28 días) | Search Console (`agentes/historico/gsc.json`) | 234 (16/11–13/12); metas 330 el 31/1 y 450 el 15/3 | 15/12/2026 |
| Torneos próximos | `site/data.js` | 1.359 (Golf Directo 1.109, 82 %) | 27/12/2026 |
| Torneos sin provincia | `site/data.js` (`prov` vacío) | 30 (operaciones parado desde el 10/12) | 27/12/2026 |
| Correos de aviso (suscriptor × día) | D1 `enviados` | 91 en la semana (79 la anterior) | 21/12–27/12/2026 |
| Visitas a la web | Cloudflare Web Analytics | sin dato (falta token de lectura: Juan) | — |
| Descargas de la app | App Store Connect | sin dato (falta clave en Expo: Juan) | — |

**Ojo:**
- `last_sign_in_at` de Supabase no mide uso (solo cambia al iniciar sesión). Para «cuentas activas» hace falta un registro de actividad propio.
- Search Console no se lee solo: el flujo sale en verde sin credenciales (desde el 21/12 lo avisa). El dato de clics es del 15/12, leído a mano (sigue igual el 28/12).
- Metricool ya no da clics de la bio (métrica retirada por Instagram).

**Cómo se calcula cada semana:** lo hace el agente analista (`agentes/equipo/analista.md`) y lo deja en `agentes/historico/semanas/`.
