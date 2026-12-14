# Pendientes de montaje

Lo que falta para que los 7 agentes funcionen al 100 %. Lo marca y actualiza el analista cada lunes.

## Necesita a Juan
- [ ] **Metricool** (agente de redes y analista): cuenta profesional de Instagram → página de Facebook → metricool.com → conectar Instagram → en claude.ai, Configuración → Conectores → Metricool. Hasta entonces, las piezas se dejan en Google Drive para publicar a mano.
- [ ] **Visitas de la web** (analista): activar Cloudflare Web Analytics en banderin.es y, si se quiere que el analista las lea, decir a Claude cómo prefieres darle acceso de solo lectura (token creado por ti).
- [x] **Cuentas de Supabase** (analista): el conector de Supabase ya deja contar `auth.users` (58 el 14/12). Cerrado.
- [ ] **Google Search Console** (posicionamiento): dar de alta banderin.es para medir clics desde Google.
- [ ] **Confirmar la meta** de 300 suscriptores activos antes del 1/03/2027 (PREGUNTAS.md).
- [x] **Permiso de Golf Directo**: caducó el 3/12; su robots.txt deja leer la lista (operaciones, 7/12). Cerrado.

## Lo hace Claude en la siguiente sesión
- [ ] **Medir uso de la app**: Supabase no guarda actividad fiable (`last_sign_in_at` no cambia con la sesión guardada). Hace falta un registro de «última vez que abrió la app» para medir cuentas activas por semana. Analista, 14/12.
- [ ] **Métricas semanales** no corre a su hora (06:05 UTC lunes) **tres** semanas seguidas (14/12: aún sin correr a las 07:20): moverla al programador de Cloudflare como la actualización (D-005). Analista, 7/12.
- [ ] **18 torneos sin provincia** (12 de Golf Directo): no llegan a los avisos por provincia. Operaciones. Analista, 7/12.
- [ ] Probar una ejecución completa de cada agente y ajustar sus instrucciones con lo que falle.
- [ ] Plantilla de carrusel reutilizable en `marketing/reels/carr/` (ahora es un ejemplo suelto).
- [ ] Vista de la oficina (página con el estado de los agentes) si Juan la quiere.
