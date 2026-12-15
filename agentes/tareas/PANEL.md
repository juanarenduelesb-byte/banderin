# El Centro de control (panel de Juan)

Juan mira todo en un solo sitio: el artefacto «Banderín · Centro de control», slug `28f41315-54cc-4837-af21-2d2dc82d2329`. Su portada (`index.html`) es el panel; la oficina de siempre sigue en `oficina.html`. El código está en `oficina/panel.html` (se publica como `index.html`) y `oficina/oficina.html`.

El panel lee una base de datos del propio artefacto. Los agentes escriben en ella con las herramientas `db_get`, `db_query` y `db_write` (slug de arriba) y suben vídeos e imágenes con `upload_asset`. Reglas:

- Antes de cambiar un documento que ya existe, léelo (`db_get`) y pasa su versión en `ifVersion`. Usa `merge` para tocar solo tus campos.
- Una llamada a `db_write` cada vez y, si son muchas operaciones, 2 s entre llamadas.
- Nada de correos, teléfonos ni nombres de usuarios en el panel: cuenta y resume.
- Textos en español de España, cortos, sin exclamaciones ni emojis.
- Si la base de datos no responde, sigue con la tarea y registra «aviso»: el panel no es la tarea.

## Colecciones

### `equipo/<agente>` (todos los agentes)
Al empezar: `merge` con `{"trabajando": true}`. Al terminar: `merge` con
`{"trabajando": false, "ultima": "<ISO UTC>", "resultado": "ok|aviso|fallo", "resumen": "<el mismo resumen del registro, máx. 400 caracteres>"}`.

### `piezas/<AAAA-MM-DD>-<tema>` (planificador y redes)
Una pieza por publicación. Campos:
- `fecha` (AAAA-MM-DD), `hora` (HH:MM, Madrid), `red` («Instagram»), `formato` («Reel · 30 s», «Carrusel»…)
- `estado`: `planificada` → `produccion` → `lista` → `programada` (Metricool) → `publicada` · o `descartada`
- `titulo`, `idea` (1–2 frases), `texto` (el pie listo para pegar), `hashtags`
- `video` y `portada`: la `url` (`/_blob/…`) que devuelve `upload_asset`. Sube el MP4 completo (hasta 32 MB) y una portada JPG de ~540 px de ancho.
- `carpeta` (enlace https de Drive, si lo hay), `nota` (lo que Juan debe saber), `agente`
Juan cambia `estado` a `publicada` o `descartada` desde el panel: no lo pises. Si una pieza está `descartada`, no la produzcas.

### `esperan/<tema>` (cualquiera)
Lo que solo puede hacer Juan. `{"titulo", "detalle", "prioridad": "alta|media|baja", "de": "<departamento>", "agente": "<id>", "enlace": "https://…", "fecha": "AAAA-MM-DD", "estado": "pendiente"}`.
Juan lo marca `hecha`. Si ves que ya está resuelto (p. ej. Metricool ya tiene Instagram), ponlo tú en `hecha`. No dupliques: busca antes por tema.
Lo que pongas aquí va también en `agentes/PREGUNTAS.md` si es una decisión.

### `opiniones/<AAAA-MM-DD>-<fuente>-<n>` (atención)
`{"fecha", "fuente": "App Store|Google Play|Correo|Social", "estrellas": 1-5 (si hay), "texto": "<resumen o cita corta, sin datos personales>", "accion": "<qué hacemos con ello>"}`.

### `mejoras/<P-NNN>` (estratega)
`{"codigo", "titulo", "resumen", "estado": "propuesta|aprobada|construccion|publicada", "enlace": "<issue>", "fecha"}`. Sincroniza `estado` con las etiquetas del issue cada jueves.

### `kpis/actual` (analista)
`{"torneos", "torneos_fecha", "suscriptores", "suscriptores_nota", "cuentas", "cuentas_nota", "actualizado", "fuente"}`. Las notas dicen con qué se compara («+5 en la semana»).

## Avisos a Juan
Juan quiere tres canales: el panel, el móvil (la notificación de la tarea) y su Gmail.
- Correo: solo el planificador (domingo) y redes (el día que toca subir una pieza). `send_message` del conector de Gmail a la propia cuenta conectada (la de Juan; saca la dirección del remitente de un mensaje de `in:sent`). Asunto corto, cuerpo de 3–6 líneas con el enlace al panel: https://claude.ai/artifact/64K6NMwg1bfVxdaNkM617e. Nunca a nadie más.
- El resto de agentes avisa solo por la notificación y el panel.
