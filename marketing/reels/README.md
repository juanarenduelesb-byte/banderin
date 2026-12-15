# Motor de reels de Banderín

Hace reels verticales de 1080×1920 a partir de una página HTML animada (el «motor») y un archivo de configuración
con las frases de la voz y las escenas. Lo usa el agente de redes (`agentes/equipo/redes.md`).

## Cómo se usa

```bash
# 1. El motor espera vivir en /home/claude/reels y la web en /home/claude/banderin/site
ln -sfn "$PWD/marketing/reels" /home/claude/reels
# 2. Servidor local que sirve la web (fuentes, iconos, capturas) y las configuraciones
(cd /home/claude/reels && setsid nohup python3 srv.py >/tmp/srv.log 2>&1 &)
# 3. Voz: generar con Picsart (modelo eleven-v4, voz nPczCjzI2devNBz1zQrb, es, stability 0.5, similarityBoost 0.8)
#    y guardarla como <id>_vo.mp3 en esta carpeta.
# 4. Comprobar que las frases casan con los tramos de la voz (mismo número):
python3 build.py <id> cfg
# 5. Fotogramas de prueba y revisión:
PAGE=<motor> python3 cap.py <id> stills 1.5 6 12
# 6. Render final (≈5–9 min):
PAGE=<motor> python3 build.py <id>
# 7. Limitar picos de audio antes de publicar:
ffmpeg -i <salida>.mp4 -c:v copy -af alimiter=limit=0.89 -c:a aac -b:a 192k final.mp4
```

## Motores disponibles (PAGE=…)
| Motor | Estilo | Ejemplo de configuración |
|---|---|---|
| `top5` | Cuenta atrás con el móvil real: número grande, zoom de cámara, entrada en 3D, barra de progreso | `top5.py` |
| `aa` | «Antes y ahora»: navegador que abre pestañas sin parar, contador, luego la búsqueda real | `aa.py` |
| `tips` | Reels de consejo sin vender: líneas que entran una a una, tarjeta de puntuación, cierre sin pie | `t1.py`, `t2.py`, `t3.py` |
| `split` | Expectativa / realidad, pantalla partida | `fit.py` |
| `mision` | Videojuego de mundo abierto (HUD, minimapa, «AL AGUA») | `mision.py` |
| `match` | App de ligar con torneos (deslizar, «¡Es un match!») | `match.py` |
| `tiempo` | Parte del tiempo de la tele con datos del finde | `tiempo.py` |
| `fichajes` | Mercado de fichajes de fútbol | `fichajes.py` |
| `sabias` | «¿Sabías que…?» con fotos y pegatinas | `sabias.py` |
| `meteoro` | Animación: crema solar y meteorito → la web por dentro | `meteoro.py` |
| `reloj` | Cuenta atrás (reloj HH:MM:SS) + escenas del motor genérico; `src` pone la fuente al pie | `escape.py` |
| `embudo` | Embudo de filtros: píldoras que se suman y la cifra que baja (escena `filter`) + escenas del motor genérico | `cuantos.py` |
| `loteria` | Sorteo de Navidad: bola dorada que entra rodando con la cifra, sello de premio (escena `ball`: num, label, prize, sub, at, labelAt) + escenas del motor genérico; `cards` admite `zoom` | `gordo.py` |
| `doc`, `wrap` | Expediente y «Wrapped» | `doc.py`, `wrap.py` |

Reglas de un buen reel: gancho en el primer segundo, un solo mensaje, datos reales de `site/data.js`,
final que pida etiquetar o comentar, 25–35 s. Más en `agentes/habilidades/reel.md`.

## Reels sin voz
`NOVO = True` y `DUR = <segundos>` en la configuración: los tiempos de las escenas se ponen a mano y la música
lleva el ritmo (palmas, hi-hats y bajo). Sirve cuando no hay créditos de voz o para reels de texto.

## Método para reels que traen gente (/reel)
1. No hagas reels de la app: haz reels del problema que resuelve.
2. Una pregunta real de golfistas = un reel (`IDEAS.md`, correos, preguntas frecuentes de las páginas de torneos).
3. Regala la respuesta: una cosa útil por reel, sin vender; el cierre es «Guárdalo para…» con banderin.es, sin más.
4. Cada dato se comprueba en una fuente oficial (RFEG, Reglas de Golf) antes de ponerlo en pantalla.
