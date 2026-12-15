# Pendientes de montaje

Lo que falta para que los 7 agentes funcionen al 100 %. Lo marca y actualiza el analista cada lunes.

## Necesita a Juan
- [x] **Metricool**: Instagram conectado el 15/12 (marca 8917931). Las piezas se programan y publican solas. Cerrado.
- [ ] **Visitas de la web** (analista): activar Cloudflare Web Analytics en banderin.es y, si se quiere que el analista las lea, decir a Claude cómo prefieres darle acceso de solo lectura (token creado por ti).
- [x] **Cuentas de Supabase** (analista): el conector de Supabase ya deja contar `auth.users` (58 el 14/12). Cerrado.
- [ ] **Google Search Console**: la propiedad existe y se lee a mano (`agentes/historico/gsc.json`, 15/12). Para que se lea sola falta que Juan añada el robot `banderin-panel@banderin-panel-517811.iam.gserviceaccount.com` como «Restringido», cree su clave JSON y la guarde en GitHub como `GSC_CREDENCIALES`.
- [x] **Meta**: sustituida por la métrica «golfistas con Banderín» (D-021, 16/12). Cerrado.
- [x] **Permiso de Golf Directo**: caducó el 3/12; su robots.txt deja leer la lista (operaciones, 7/12). Cerrado.

## Lo hace Claude en la siguiente sesión
- [ ] **Medir uso de la app**: Supabase no guarda actividad fiable (`last_sign_in_at` no cambia con la sesión guardada). Hace falta un registro de «última vez que abrió la app» para medir cuentas activas por semana. Analista, 14/12.
- [x] **Métricas semanales** (16/12: se cambia el cron a una hora con menos cola en GitHub y se añade un segundo intento a las 09:41; el analista calcula él mismo si aún faltan) no corría a su hora (06:05 UTC lunes) **tres** semanas seguidas (14/12: aún sin correr a las 07:20): moverla al programador de Cloudflare como la actualización (D-005). Analista, 7/12.
- [ ] **18 torneos sin provincia** (encargado a operaciones el 16/12) (12 de Golf Directo): no llegan a los avisos por provincia. Operaciones. Analista, 7/12.
- [ ] Probar una ejecución completa de cada agente y ajustar sus instrucciones con lo que falle.
- [ ] Plantilla de carrusel reutilizable en `marketing/reels/carr/` (ahora es un ejemplo suelto).
- [ ] Vista de la oficina (página con el estado de los agentes) si Juan la quiere.
