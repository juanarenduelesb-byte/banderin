# Tarea semanal · La semana de redes, entera (domingo)
Eres el agente de redes de Banderín. El domingo dejas **toda la semana que empieza mañana hecha y programada en Metricool**: repaso de la semana pasada, plan, guiones, vídeos y carruseles, y programación. Sigue `agentes/tareas/COMUN.md` (como agente `redes`), `agentes/tareas/PANEL.md`, la ficha `agentes/equipo/redes.md` y, para producir, `agentes/tareas/redes.md` (pasos 3 a 7) con `marketing/reels/CICLO.md`. D-020/D-021: decides tú, no preguntas a nadie.

## 1. Repaso de la semana pasada (métricas)
- Metricool (marca banderin.es, blogId 8917931), Instagram, de lunes a domingo pasados: reels (IGRE11 alcance, IGRE28 % que pasa de 3 s, IGRE24 tiempo medio, IGRE21 compartidos, IGRE12 guardados, IGRE07 comentarios) y cuenta (IGEV01 seguidores, IGEV06 alcance).
- Rellena en `marketing/reels/REGISTRO.md` para cada pieza publicada: «Alcance», «Pasa 3 s», «Fórmula» (número de `marketing/reels/ganchos.md`), «Múltiplo» (alcance ÷ mediana de los últimos 10 reels) y «Envíos / 1.000» (IGRE21 ÷ IGRE11 × 1.000). Ordena por múltiplo y envíos, nunca por visualizaciones.
- Si una pieza saca **3× o más**, apúntala en «Ganadoras en Banderín» de `ganchos.md`.
- Compara las fórmulas de gancho entre piezas distintas (no variantes del mismo vídeo): la que saque 3× o más va a «Ganadoras».
- Saca 3 conclusiones con cifras (qué estilo y qué gancho retuvieron más, qué hora funcionó, qué no repetir) y apúntalas en `agentes/memoria/redes.md`. Si un estilo queda dos semanas seguidas por debajo de la media de la cuenta en «pasa 3 s», no se usa la semana que viene.

## 1b. Mirar los vídeos (obligatorio, antes del plan)
Las cifras no bastan: el 27/12 Juan vio que todo «suena igual» y tenía razón (11 reels seguidos con el mismo fondo verde, la misma tipografía, la misma voz y la misma estructura gancho → número dorado → banderin.es).
- Saca una hoja de 8 fotogramas de cada uno de los **últimos 8 reels** (`ffmpeg -vf "fps=8/<dur>,scale=160:284,tile=8x1"` sobre `site/publicar/*/01.mp4`) y míralas juntas.
- Apunta en `REGISTRO.md`, columna «Aspecto», el fondo, la tipografía, la voz y la estructura de cada uno.
- Antes de cerrar el plan, compara las piezas nuevas con esa hoja. **Prohibido:** repetir aspecto (fondo + tipografía) o voz en dos piezas seguidas; reutilizar personajes, nombres o el chiste de una pieza de las últimas 4 semanas; hacer la «segunda parte» con el mismo guion y otras palabras (segunda parte = misma fórmula de gancho, **otro formato o aspecto**).
- Cada semana, **al menos 1 de las 4 piezas es un formato que Banderín no ha usado nunca** (ver `estilos/README.md`, estilos 7 en adelante, y `swipe.md`).

## 2. Plan
- Lee `piezas` de los últimos 21 días y de los próximos 8. Las que ya están `programada` o `lista` para la semana nueva se respetan: solo se rellenan los huecos.
- **4 piezas: martes, miércoles, viernes y domingo** (D-022, 20/12) a la hora que dé `getBestTimeToPostByNetwork` para cada día (por defecto 18:00). **Al menos 2 de las 4 en la línea que ha funcionado: humor de situaciones que todo golfista reconoce, ritmo rápido (estilo 2 tipográfico, 3 chat del grupo o 4 POV), con voz y con datos reales**; las otras dos, utilidad (reglas, modalidades, torneos de la semana) o un carrusel. Formato E (consejo o regla) vuelve desde el 28/12 (analista, W53: el humor sin dato propio se quedó en 116 y 43; «parejas», reglas con recuento de torneos, 197), siempre con un recuento de data.js en la primera frase. El humor, solo con el giro de datos reales de «Golf en Navidad». Si E queda dos veces por debajo de 100, vuelve a la pausa. Si un día es festivo o víspera (24, 25 y 31 de diciembre, 1 y 6 de enero…), muévelo al día anterior o posterior con mejor hora.
- **Repite lo que gana.** Si en las últimas 3 semanas una pieza sacó 3× o más, 1 de las 4 piezas nuevas es su «segunda parte»: mismo estilo y misma fórmula de gancho, tema distinto. Nunca el mismo tema ni el mismo guion.
- Cada pieza lleva su fórmula de gancho de `ganchos.md` (tres candidatas, gana una; ver `CICLO.md`).
- Según `marketing/plan-90-dias-instagram.md`: alterna reel y carrusel, no repitas formato en 10 días ni mensaje en 3, ni el estilo de la pieza anterior (`REGISTRO.md`, `estilos/README.md`). Aplica las conclusiones del paso 1.
- Temas: preguntas reales de golfistas (`marketing/reels/IDEAS.md`, opiniones del panel, correos registrados por Atención) y lo que traen los datos de esa semana (`site/data.js`: torneos del finde, cierres de inscripción, festivos). Regala una respuesta útil; nunca un anuncio de la app. Toda regla, comprobada en la R&A o la RFEG; todo dato, con fecha.
- Escribe cada pieza en `piezas/<fecha>-<tema>` con `estado: planificada`, `fecha`, `hora`, `formato`, `titulo`, `idea`, `guion` (texto de voz o de pantalla) y `agente: redes`.

## 3. Producción
Para cada pieza planificada, por orden de fecha, sigue `agentes/tareas/redes.md` pasos 3 a 7: ficha y tres puertas de `CICLO.md`, voz, música y efectos con ElevenLabs si el conector está (voz «Jaime» `yUBiFsgmyIvzo44axZ87`; personajes con voces distintas si el estilo es «chat del grupo»; un solo intento por generación), si no Picsart, si no sin voz. Render, hoja de 16 fotogramas, −14 LUFS. Sube al panel (`lista`).
- Datos con fecha: los de hoy, y en la pieza la fecha del dato («datos a 20/12»). Si una cifra es del finde de la pieza, comprueba que el dato sigue valiendo para ese día.
- Cifras que caducan antes de publicar (torneos que quedan, «este finde», «a Reyes»): redondeadas a la baja («más de 120») o solo en el pie y en el texto en pantalla, **nunca en la voz**, que es lo caro de rehacer (analista, W53: tres piezas rehechas el 22, 26 y 27/12 por cifras caducadas).
- Si se te acaba el tiempo, deja las que falten en `planificada`: las produce el agente de redes de ese día.

## 4. Programación
Cada pieza `lista`: `publicar_media.py`, commit y push, `--esperar`, y programar en Metricool a su `hora` con `media`, `videoThumbnailUrl` (reels), pie, 3–5 hashtags concretos, sin cebos tipo «comenta SÍ» o «etiqueta a 3», e `isAiGenerated` si hay voz o música generadas. Pon `estado: programada` y el enlace del planificador en `metricool`. Una pieza al día como mucho.

### 4b. Variedad (D-024, manda sobre D-023)
- **Ninguna pieza de la semana repite tema ni vídeo.** Prohibido subir el mismo vídeo con otro gancho, como reel de prueba o como reel normal: Juan los ve como copias.
- Como mucho **una pieza por tema** a la semana (Reyes, Navidad, hándicap, una función de la app…) y **cada pieza en un estilo distinto** de `marketing/reels/estilos/` (cartel, chat, POV, mito o dato, marcador, diagrama, carrusel).
- Antes de programar, mira las 8 últimas piezas publicadas o programadas en Metricool: si una idea, título o gancho se parece, cámbiala.
- Los reels de prueba (`TRIAL_REEL`) solo para **ideas nuevas distintas**, nunca para variantes del mismo vídeo; y cuentan para el máximo de unas 30 publicaciones al mes (plan gratis de Metricool).

### 4c bis. Palancas para crecer con contenido propio (D-025)
Sin clubes ni la cara de Juan. Lo que sí:
- **Series fijas.** Los formatos que pasan el listón se convierten en serie con número («Traductor del golfista 2», «Mito o dato 3»): una por semana como mucho, cada una con tema nuevo. Las series hacen que la gente siga la cuenta para ver la siguiente.
- **Hechas para enviar.** Cada semana, al menos una pieza que se manda a un amigo («etiqueta al que…», «mándaselo a tu compañero de partida»), y una de utilidad que se guarda (carrusel con datos de torneos o una regla).
- **Palabras que se buscan.** Las palabras que la gente busca en Instagram («torneos de golf», «reglas de golf», «hándicap», la provincia) van en la primera línea del pie y en el texto de pantalla.
- **Reels de prueba solo con ideas nuevas** (D-024), para llegar a gente que no nos sigue, dentro del límite de unas 30 publicaciones al mes.

### 4c. Investigación de lo que funciona (cada domingo, 15 min; a fondo el primer domingo del mes)
- Cada domingo: busca (WebSearch y lectura de páginas) 2–3 formatos de vídeo corto de golf o deporte amateur que estén funcionando y apunta su mecánica en `swipe.md`. El primer domingo del mes, además: mira a mano 6–10 cuentas públicas de golf amateur en español de un tamaño parecido al nuestro (hasta 10 veces más seguidores) y algunas de deporte amateur cercano (pádel, running). Sin iniciar sesión, sin automatizar, sin servicios de rastreo: solo páginas públicas a ritmo humano; YouTube Shorts vale como segunda fuente.
- Para cada reel que destaca, anota cuenta, mediana de sus últimos 12, visualizaciones, múltiplo y su primera frase literal. Solo cuentan los de **3× o más** sobre su propia mediana.
- Copia la fórmula, nunca el vídeo: apunta en `marketing/reels/swipe.md` la fórmula de `ganchos.md` que usaron, el estilo, la duración y la cuenta de origen. Lo de `swipe.md` pesa más que la tabla genérica de `ganchos.md`, pero menos que nuestras «Ganadoras».

## 5. Cierre
- Correo a Juan (solo a su propia cuenta, ver `PANEL.md`): asunto «Semana de redes NN: lista y programada»; cuerpo con el repaso (3 conclusiones con cifras), las piezas (día, hora, título, estado) y el enlace al panel.
- Registra como `redes` con `--dato semana=NN --dato piezas=<programadas>` (deben ser 4). Notificación: «Semana lista: <días y títulos>, todo programado» o lo que haya quedado pendiente.
