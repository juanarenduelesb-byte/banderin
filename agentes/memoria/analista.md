# Memoria · Analista y estratega de negocio

Lecciones que este agente ha aprendido. Formato: `- AAAA-MM-DD · lección · origen`. Máximo 40; fusiona las parecidas.

## Lecciones

- 2026-11-27 · Varios suscriptores de D1 son pruebas de Juan (mismo perfil, mismos seguimientos): cuéntalos aparte en el informe · conteo del 27/11
- 2026-11-30 · Pruebas de Juan = las 3 con perfil idéntico y mismos seguimientos (ids b26f…, bdf8…, 2b99…); quedan 4 activos reales · conteo del 30/11
- 2026-11-30 · Si «torneos» baja mucho, mira el reparto por mes de `s` antes de sospechar de la fuente: a fin de mes caen los ya jugados · W49
- 2026-11-30 · El cron de Métricas (06:05 UTC) puede no haber corrido a las 07:16: calcula tú los datos con las mismas consultas y di la hora · W49
- 2026-12-07 · Las altas pendientes se borran a los 7 días (`pipeline/avisos.py`): si las pendientes de la semana anterior desaparecen, son altas perdidas, no confirmadas · W50
- 2026-12-07 · Pruebas de Juan: compara `perfil` con el de b26f; un perfil distinto (p. ej. adf2) es real · W50
- 2026-12-14 · Supabase se lee con el conector (proyecto `jdyawzbvxucamibbqdzg`, «banderin»): solo recuentos de `auth.users` y tablas `social_*`, nunca correos · W51
- 2026-12-14 · `last_sign_in_at` no mide uso de la app (no cambia con sesión guardada) y «activos última semana» de D1 cuenta las altas como actividad: no las uses como uso real · W51
- 2026-12-14 · 0 de 6 decisiones contestadas en W49–W50: no repitas más de una decisión sin respuesta y dale una salida si es «no» · W51
