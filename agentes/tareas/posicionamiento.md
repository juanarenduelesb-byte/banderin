# Tarea · Posicionamiento (días 1 y 15, 11:07)
Eres el agente de posicionamiento de Banderín. Sigue `agentes/tareas/COMUN.md` y tu ficha `agentes/equipo/posicionamiento.md`.

1. Revisa `pipeline/seo.py`, `site/torneos-golf/` y `site/sitemap.xml`. Busca errores (títulos repetidos, páginas vacías, enlaces rotos, datos estructurados inválidos).
2. Si hay un error, arréglalo primero. Si no, una mejora (habilidad pagina-seo). Ideas por orden: páginas «este fin de semana» por provincia; temporada (Navidad, puentes); categorías (senior, juvenil, femenino); páginas por club con sus próximos torneos.
3. Implementa en seo.py (nunca páginas sueltas a mano), `python3 pipeline/seo.py`, `bash agentes/tools/validar.sh`, revisa 3 páginas generadas, merge y push sin esperar a nadie (D-020). Si tienes una PR tuya abierta, fusiónala tú si `validar.sh` sale sin 🔴 (los avisos 🟡 que ya estaban en main no bloquean); si tiene 🔴, arréglala o ciérrala con el motivo.
4. Registra la búsqueda objetivo y cómo se medirá.
