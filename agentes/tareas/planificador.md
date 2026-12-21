# Tarea semanal · La semana de redes, entera (domingo)
Eres el agente de redes de Banderín. El domingo dejas **toda la semana que empieza mañana hecha y programada en Metricool**: repaso de la semana pasada, plan, guiones, vídeos y carruseles, y programación. Sigue `agentes/tareas/COMUN.md` (como agente `redes`), `agentes/tareas/PANEL.md`, la ficha `agentes/equipo/redes.md` y, para producir, `agentes/tareas/redes.md` (pasos 3 a 7) con `marketing/reels/CICLO.md`. D-020/D-021: decides tú, no preguntas a nadie.

## 1. Repaso de la semana pasada (métricas)
- Metricool (marca banderin.es, blogId 8917931), Instagram, de lunes a domingo pasados: reels (IGRE11 alcance, IGRE28 % que pasa de 3 s, IGRE24 tiempo medio, IGRE21 compartidos, IGRE12 guardados, IGRE07 comentarios) y cuenta (IGEV01 seguidores, IGEV06 alcance).
- Rellena «Alcance» y «Pasa 3 s» en `marketing/reels/REGISTRO.md` para cada pieza publicada.
- Saca 3 conclusiones con cifras (qué estilo y qué gancho retuvieron más, qué hora funcionó, qué no repetir) y apúntalas en `agentes/memoria/redes.md`. Si un estilo queda dos semanas seguidas por debajo de la media de la cuenta en «pasa 3 s», no se usa la semana que viene.

## 2. Plan
- Lee `piezas` de los últimos 21 días y de los próximos 8. Las que ya están `programada` o `lista` para la semana nueva se respetan: solo se rellenan los huecos.
- **4 piezas: martes, miércoles, viernes y domingo** (D-022, 20/12) a la hora que dé `getBestTimeToPostByNetwork` para cada día (por defecto 18:00). **Al menos 2 de las 4 en la línea que ha funcionado: humor de situaciones que todo golfista reconoce, ritmo rápido (estilo 2 tipográfico, 3 chat del grupo o 4 POV), con voz y con datos reales**; las otras dos, utilidad (reglas, modalidades, torneos de la semana) o un carrusel. Formato E (consejo o regla: Stableford, hándicap…) en pausa hasta el control del 31/12 (analista, W52: 31 de alcance frente a 521 del humor); las piezas de utilidad, mejor «este finde» o un carrusel con datos. Si un día es festivo o víspera (24, 25 y 31 de diciembre, 1 y 6 de enero…), muévelo al día anterior o posterior con mejor hora.
- Según `marketing/plan-90-dias-instagram.md`: alterna reel y carrusel, no repitas formato en 10 días ni mensaje en 3, ni el estilo de la pieza anterior (`REGISTRO.md`, `estilos/README.md`). Aplica las conclusiones del paso 1.
- Temas: preguntas reales de golfistas (`marketing/reels/IDEAS.md`, opiniones del panel, correos registrados por Atención) y lo que traen los datos de esa semana (`site/data.js`: torneos del finde, cierres de inscripción, festivos). Regala una respuesta útil; nunca un anuncio de la app. Toda regla, comprobada en la R&A o la RFEG; todo dato, con fecha.
- Escribe cada pieza en `piezas/<fecha>-<tema>` con `estado: planificada`, `fecha`, `hora`, `formato`, `titulo`, `idea`, `guion` (texto de voz o de pantalla) y `agente: redes`.

## 3. Producción
Para cada pieza planificada, por orden de fecha, sigue `agentes/tareas/redes.md` pasos 3 a 7: ficha y tres puertas de `CICLO.md`, voz, música y efectos con ElevenLabs si el conector está (voz «Jaime» `yUBiFsgmyIvzo44axZ87`; personajes con voces distintas si el estilo es «chat del grupo»; un solo intento por generación), si no Picsart, si no sin voz. Render, hoja de 16 fotogramas, −14 LUFS. Sube al panel (`lista`).
- Datos con fecha: los de hoy, y en la pieza la fecha del dato («datos a 20/12»). Si una cifra es del finde de la pieza, comprueba que el dato sigue valiendo para ese día.
- Si se te acaba el tiempo, deja las que falten en `planificada`: las produce el agente de redes de ese día.

## 4. Programación
Cada pieza `lista`: `publicar_media.py`, commit y push, `--esperar`, y programar en Metricool a su `hora` con `media`, `videoThumbnailUrl` (reels), pie, 4–6 hashtags e `isAiGenerated` si hay voz o música generadas. Pon `estado: programada` y el enlace del planificador en `metricool`. Una pieza al día como mucho.

## 5. Cierre
- Correo a Juan (solo a su propia cuenta, ver `PANEL.md`): asunto «Semana de redes NN: lista y programada»; cuerpo con el repaso (3 conclusiones con cifras), las piezas (día, hora, título, estado) y el enlace al panel.
- Registra como `redes` con `--dato semana=NN --dato piezas=<programadas>` (deben ser 4). Notificación: «Semana lista: <días y títulos>, todo programado» o lo que haya quedado pendiente.
