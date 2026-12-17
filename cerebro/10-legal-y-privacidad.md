# 10 · Legal y privacidad

- **RGPD:** los avisos usan doble confirmación; bajas de 1 clic; limpieza de altas sin confirmar e inactivas (`avisos.py`). Quien no confirma recibe un único recordatorio entre las 24 y las 44 h, con el mismo enlace (caduca a las 48 h); nunca un segundo (D-021).
  Datos mínimos: correo, idioma, lo que sigue y perfil opcional. Titular y aviso legal en `site/legal.js`.
- **Nunca** se guardan ni publican nombres de jugadores ni resultados. No se inventan datos de identidad legal.
- **Scraping:** robots.txt siempre; agente identificado; nada de suplantar navegadores; condiciones de cada fuente (ficha 01).
- **Imágenes:** sin fotos de personas reales identificables sin permiso; nada de logos ni personajes de terceros; las
  imágenes generadas con IA que parezcan reales se tratan como genéricas.
- **Mensajes en nombre de Juan:** ningún agente envía correos ni mensajes a terceros. Deja borradores (Gmail o `agentes/bandeja/`).
- **Borrados:** ningún agente borra datos de usuarios por su cuenta (ni siquiera bajas): se propone y lo aprueba Juan, o lo hace el propio usuario con su enlace de baja.
