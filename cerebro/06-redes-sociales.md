# 06 · Redes sociales

**Canal:** Instagram (reels y carruseles). TikTok [POR CONFIRMAR]. Conexión con Claude mediante Metricool: [PENDIENTE, ver agentes/PENDIENTES.md].

**Voz de los reels:** ElevenLabs v4 en Picsart, voz `nPczCjzI2devNBz1zQrb`, español, stability 0,5, similarityBoost 0,8, a 1,1× de velocidad.

**Formatos ya hechos (noviembre de 2026)** — no repetir el mismo formato en menos de 10 días:
| Formato | Mensaje | Archivo de configuración |
|---|---|---|
| Expediente / documental | Torneo perdido | `doc.py` |
| Golf Wrapped | Resumen del año | `wrap.py` |
| Expectativa vs realidad («No es para ti») | Encaja contigo | `fit.py` |
| Videojuego («Misión: sábado de torneo») | Encontrar torneo, truco banderin.es | `mision.py` |
| App de ligar («Es un match») | Encaja contigo + avisos | `match.py` |
| El tiempo del golf | Torneos del finde por comunidad | `tiempo.py` (repetible cada viernes) |
| Mercado de fichajes | Elegir torneo, comentar | `fichajes.py` |
| ¿Sabías que…? | Absurdo → banderin.es | `sabias.py` |
| Meteorito animado | Absurdo → la web por dentro | `meteoro.py` |
| Cuenta atrás «Que no se te escape» (motor `reloj`) | Cierres de inscripción + avisos | `escape.py` (1/12, datos caducan al día) |
| Carrusel «Tipos de golfista en un torneo» | Etiquetar | `carr/` |
| Embudo de filtros «¿Cuántos puedes jugar tú?» (motor `embudo`) | Encaja contigo: del total del finde a los tuyos, comentar cuántos salen | `cuantos.py` (8/12, datos caducan el domingo) |
| El tiempo del golf sin voz («Alerta naranja por cena de empresa») | Torneos del finde 12-13/12 por comunidad: 170; Murcia, 2.ª | `finde12.py` (10/12, `NOVO = True`, sin créditos de Picsart) |
| Carrusel «¿Stableford o Fourball?» (diccionario) | Modalidades de juego, etiquetar pareja | `marketing/carrusel/piezas/2026-12-05-modalidades.json` |
| Carrusel «923 torneos de 2027 ya tienen fecha» (agenda / datos) | Calendario 2027 publicado, guardar y etiquetar | `marketing/carrusel/piezas/2026-12-12-calendario-2027.json` (12/12; las cifras de 2027 suben cada semana) |
| Sorteo de Navidad «El Gordo del golf» (motor `loteria`: bolas de premio que entran rodando) | Torneos del 19 al 24/12: 169; 82 el sábado, 50 el domingo, 58 con Navidad en el nombre; El Pavo y La Gallina; comentar qué día juegas | `gordo.py` (15/12, datos caducan el 24/12) |

**Lo que hemos aprendido (HIPÓTESIS hasta tener métricas)**
- Los primeros 2 segundos deciden: gancho visual o frase rara, nunca el logo.
- Lo que no parece un anuncio retiene más («¿Sabías que…?», meteorito).
- Pedir comentario («¿a qué torneo fichas?») puede dar más alcance que pedir etiquetar.
- Datos con fecha caducan: «El tiempo» solo vale hasta el domingo.

**Plan** (decisión de Juan, 27/11): una pieza al día (reel o carrusel), publicada sola a la mejor hora, sin revisión previa.
Controles automáticos antes de publicar (ver `agentes/habilidades/reel.md`).
