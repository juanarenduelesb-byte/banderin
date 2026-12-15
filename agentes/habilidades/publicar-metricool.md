<!-- Generado por agentes/tools/generar.py desde agentes/org.json. No editar a mano: cambia org.json y regenera. -->

# Programar en Metricool

`publicar-metricool` · **Cuándo:** Con la pieza aprobada por los controles.

## Pasos

1. Si el conector de Metricool no está disponible o la marca banderin.es (blogId 8917931) no tiene Instagram: deja la pieza «lista» en el panel con su vídeo, registra «aviso: Metricool sin Instagram» y termina.
2. Haz públicos el MP4 y la portada con `python3 agentes/tools/publicar_media.py <id> <archivos>`, commit y push, y espera con `--esperar <URL>` (Metricool pide URL pública y copia el archivo; los lunes se limpia con `--limpiar`).
3. Crea la publicación programada (REEL o carrusel) a la hora del plan, con texto, hashtags, media y videoThumbnailUrl.
4. Pon la pieza en «programada» en el panel con el enlace del planificador y registra el id.

## Resultado

Publicación programada.

## Lista de control

- ¿La hora es futura y respeta D-018 (una al día, 12 h de margen)?

## Quién la usa

- [Redes sociales](../equipo/redes.md)
